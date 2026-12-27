import { rewriteImageUrl } from './constants';

export interface TocHeading {
  level: number;
  title: string;
  anchor: string;
  sectionIndex: number;
}

export interface ReadmeSection {
  index: number;
  heading: string;
  level: number;
  markdown: string;
}

export interface ProcessedReadme {
  cleanedMarkdown: string;
  foldedBadges: string[];
  toc: TocHeading[];
  sections: ReadmeSection[];
}

const BADGE_HOST_PATTERN =
  /(shields\.io|badgen\.net|codecov\.io|travis-ci|circleci|sonarcloud|codacy|snyk\.io|coveralls\.io|badge\.fury\.io|komarev\.com|visitor-badge|hits\.seeyoufarm|github\.com\/[^/]+\/[^/]+\/actions\/workflows\/.+\/badge|github\.com\/[^/]+\/[^/]+\/workflows\/.+\/badge)/i;

function extractAttr(tag: string, attr: string): string {
  const m = tag.match(new RegExp(`${attr}\\s*=\\s*(?:"([^"]*)"|'([^']*)'|([^\\s>]+))`, 'i'));
  return (m?.[1] ?? m?.[2] ?? m?.[3] ?? '').trim();
}

function isBadgeUrl(url: string, alt: string): boolean {
  if (BADGE_HOST_PATTERN.test(url)) return true;
  const lower = url.toLowerCase();
  if (lower.endsWith('.svg') && (lower.includes('badge') || lower.includes('status'))) return true;
  const altLower = alt.toLowerCase();
  return (
    lower.includes('.svg') &&
    (altLower.includes('license') ||
      altLower.includes('build') ||
      altLower.includes('version') ||
      altLower.includes('downloads') ||
      altLower.includes('stars'))
  );
}

function badgeFallbackLabel(url: string): string {
  const lower = url.toLowerCase();
  if (lower.includes('license')) return 'License';
  if (lower.includes('workflow') || lower.includes('actions')) return 'CI';
  if (lower.includes('release') || lower.includes('version')) return 'Version';
  if (lower.includes('stars')) return 'Stars';
  return 'Badge';
}

export function detectChineseReadmePath(markdown: string): string | null {
  const mdLink = /\[([^\]]*(?:中文|简体|Chinese|zh[-_]?CN)[^\]]*)\]\(([^)\s]+)\)/gi;
  for (const m of markdown.matchAll(mdLink)) {
    const href = (m[2] ?? '').trim();
    if (href.toLowerCase().endsWith('.md') && !href.startsWith('#')) return href;
  }
  const htmlLink = /<a\b[^>]*href=["']([^"']+\.md)["'][^>]*>([^<]*(?:中文|简体|Chinese)[^<]*)<\/a>/i;
  const hm = markdown.match(htmlLink);
  return hm?.[1]?.trim() ?? null;
}

export function resolveAssetUrl(
  rawUrl: string,
  opts: { owner: string; repo: string; defaultBranch: string; imageProxyTemplate?: string },
): string {
  let url = rawUrl.trim();
  if (!url || url.startsWith('data:') || url.startsWith('#') || url.startsWith('mailto:')) {
    return url;
  }
  if (url.startsWith('//')) {
    url = `https:${url}`;
  } else if (/^https?:\/\//i.test(url)) {
    const blobMatch = url.match(/^https?:\/\/github\.com\/([^/]+)\/([^/]+)\/(?:blob|raw)\/([^/]+)\/(.+)$/i);
    if (blobMatch) {
      const cleanedPath = blobMatch[4].replace(/\?raw=true/i, '');
      url = `https://raw.githubusercontent.com/${blobMatch[1]}/${blobMatch[2]}/${blobMatch[3]}/${cleanedPath}`;
    }
  } else {
    const cleanRel = url.replace(/^\.?\//, '').replace(/^(\.\.\/)+/, '');
    url = `https://raw.githubusercontent.com/${opts.owner}/${opts.repo}/${opts.defaultBranch}/${cleanRel}`;
  }
  return rewriteImageUrl(url, opts.imageProxyTemplate ?? '');
}

function resolvePictureTags(markdown: string, isDark: boolean): string {
  return markdown.replace(/<picture\b[^>]*>([\s\S]*?)<\/picture>/gi, (_, inner: string) => {
    let chosenSrc = '';
    for (const match of inner.matchAll(/<source\b[^>]*>/gi)) {
      const tag = match[0];
      const media = extractAttr(tag, 'media').toLowerCase();
      const srcset = extractAttr(tag, 'srcset');
      if (!srcset) continue;
      if (isDark && media.includes('prefers-color-scheme: dark')) {
        chosenSrc = srcset.split(',')[0].trim().split(' ')[0];
        break;
      }
      if (!isDark && media.includes('prefers-color-scheme: light')) {
        chosenSrc = srcset.split(',')[0].trim().split(' ')[0];
        break;
      }
    }
    if (!chosenSrc) {
      const imgMatch = inner.match(/<img\b[^>]*>/i);
      if (imgMatch) chosenSrc = extractAttr(imgMatch[0], 'src');
    }
    return chosenSrc ? `\n![](${chosenSrc})\n` : '';
  });
}

function resolveDualModeHashImages(markdown: string, isDark: boolean): string {
  let out = markdown.replace(/!\[([^\]]*)\]\(([^)\n]+)\)/g, (whole, alt: string, rawUrl: string) => {
    const url = rawUrl.trim();
    const lower = url.toLowerCase();
    if (lower.includes('#gh-dark-mode-only')) {
      return isDark ? `![${alt}](${url.replace(/#gh-dark-mode-only/gi, '')})` : '';
    }
    if (lower.includes('#gh-light-mode-only')) {
      return !isDark ? `![${alt}](${url.replace(/#gh-light-mode-only/gi, '')})` : '';
    }
    return whole;
  });

  out = out.replace(/<img\b[^>]*>/gi, (tag) => {
    const src = extractAttr(tag, 'src');
    if (!src) return tag;
    const alt = extractAttr(tag, 'alt');
    const lower = src.toLowerCase();
    if (lower.includes('#gh-dark-mode-only')) {
      return isDark ? `![${alt}](${src.replace(/#gh-dark-mode-only/gi, '')})` : '';
    }
    if (lower.includes('#gh-light-mode-only')) {
      return !isDark ? `![${alt}](${src.replace(/#gh-light-mode-only/gi, '')})` : '';
    }
    return `![${alt}](${src})`;
  });

  return out;
}

export function slugifyHeading(text: string): string {
  return text
    .toLowerCase()
    .replace(/[^\w\u4e00-\u9fa5]+/g, '-')
    .replace(/^-+|-+$/g, '') || 'section';
}

export function splitReadmeSections(markdown: string): ReadmeSection[] {
  const lines = markdown.split('\n');
  const sections: ReadmeSection[] = [];
  let currentHeading = '简介';
  let currentLevel = 0;
  let buffer: string[] = [];
  let inFence = false;

  const flush = () => {
    const content = buffer.join('\n').trim();
    if (content || sections.length === 0) {
      sections.push({
        index: sections.length,
        heading: currentHeading,
        level: currentLevel,
        markdown: content,
      });
    }
    buffer = [];
  };

  for (const line of lines) {
    if (line.trimStart().startsWith('```')) inFence = !inFence;
    const hm = !inFence ? line.match(/^(#{1,3})\s+(.+)$/) : null;
    if (hm) {
      if (buffer.length > 0) flush();
      currentLevel = hm[1].length;
      currentHeading = hm[2]
        .replace(/<[^>]+>/g, '')
        .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
        .trim();
      buffer.push(line);
    } else {
      buffer.push(line);
    }
  }
  flush();
  return sections;
}

export function processReadme(params: {
  rawMarkdown: string;
  owner: string;
  repo: string;
  defaultBranch: string;
  isDark: boolean;
  imageProxyTemplate?: string;
}): ProcessedReadme {
  const { rawMarkdown, owner, repo, defaultBranch, isDark, imageProxyTemplate } = params;
  let text = resolvePictureTags(rawMarkdown, isDark);
  text = resolveDualModeHashImages(text, isDark);

  const foldedBadges: string[] = [];

  // Linked badge images
  text = text.replace(/\[!\[([^\]]*)\]\(([^)\n]+)\)\]\(([^)\n]+)\)/g, (_, alt: string, imgUrl: string, href: string) => {
    const cleanAlt = alt.trim();
    const cleanImg = imgUrl.trim();
    if (isBadgeUrl(cleanImg, cleanAlt)) {
      foldedBadges.push(cleanAlt || badgeFallbackLabel(cleanImg));
      return '';
    }
    const resolved = resolveAssetUrl(cleanImg, { owner, repo, defaultBranch, imageProxyTemplate });
    return `[![${cleanAlt}](${resolved})](${href})`;
  });

  // Standalone images
  text = text.replace(/!\[([^\]]*)\]\(([^)\n]+)\)/g, (_, alt: string, imgUrl: string) => {
    const cleanAlt = alt.trim();
    const cleanImg = imgUrl.trim();
    if (isBadgeUrl(cleanImg, cleanAlt)) {
      foldedBadges.push(cleanAlt || badgeFallbackLabel(cleanImg));
      return '';
    }
    const resolved = resolveAssetUrl(cleanImg, { owner, repo, defaultBranch, imageProxyTemplate });
    return `![${cleanAlt}](${resolved})`;
  });

  text = text.replace(/\n{3,}/g, '\n\n').trim();

  const sections = splitReadmeSections(text);
  const toc: TocHeading[] = sections
    .filter((s) => s.heading && s.level >= 1 && s.level <= 3)
    .map((s) => ({
      level: s.level,
      title: s.heading,
      anchor: `${slugifyHeading(s.heading)}-${s.index}`,
      sectionIndex: s.index,
    }));

  return { cleanedMarkdown: text, foldedBadges, toc, sections };
}

export function buildAiContextSlice(markdown: string, maxChars = 7200): string {
  if (markdown.length <= maxChars) return markdown;
  const sections = splitReadmeSections(markdown);
  const skipPattern = /(changelog|contributors|acknowledg|star history|sponsors|backers|license|release notes)/i;
  const priorityPattern =
    /(intro|overview|feature|install|quick ?start|usage|getting started|architecture|简介|特性|安装|快速开始|使用)/i;

  const prioritized: ReadmeSection[] = [];
  const regular: ReadmeSection[] = [];

  sections.forEach((s, i) => {
    if (i > 0 && skipPattern.test(s.heading)) return;
    if (i === 0 || priorityPattern.test(s.heading)) prioritized.push(s);
    else regular.push(s);
  });

  let out = '';
  for (const sec of [...prioritized, ...regular]) {
    if (out.length >= maxChars) break;
    const remaining = maxChars - out.length;
    out += (sec.markdown.length <= remaining ? sec.markdown : sec.markdown.slice(0, remaining)) + '\n\n';
  }
  return out.trim();
}
