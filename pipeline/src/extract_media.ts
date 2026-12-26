import type { CoverType, RawRepoCandidate } from './types.js';

const BLOCKED_DOMAINS = [
  'shields.io',
  'img.shields.io',
  'badgen.net',
  'codecov.io',
  'travis-ci.org',
  'travis-ci.com',
  'circleci.com',
  'sonarcloud.io',
  'codacy.com',
  'snyk.io',
  'coveralls.io',
  'komarev.com',
  'visitor-badge',
  'hits.seeyoufarm.com',
  'star-history.com',
  'api.star-history.com',
  'trendshift.io',
  'contrib.rocks',
  'repobeats.axiom.co',
  'opencollective.com',
  'buymeacoffee.com',
  'ko-fi.com',
  'patreon.com',
  'avatars.githubusercontent.com',
  'gravatar.com',
  'opengraph.githubassets.com',
  'badge.fury.io',
  'david-dm.org',
  'github-readme-stats.vercel.app',
  'skillicons.dev',
  'forthebadge.com',
  'pepy.tech',
  'pypi.org',
  'crates.io',
  'pub.dev',
];

const BLOCKED_PATH_PATTERNS = [
  /\/workflows\/.*\/badge/i,
  /\/actions\/workflows\//i,
  /\.(svg|ico)(\?|#|$)/i,
  /(^|[\/_\-.])(badge|badges|logo|logos|icon|icons|favicon|avatar|avatars|sponsor|sponsors|donate|patreon|paypal|divider|spacer|pixel|1x1)([\/_\-.]|$)/i,
  /buy[-_]?me[-_]?a[-_]?coffee/i,
  /star[-_]?history/i,
  /contributors?[-_]?graph/i,
];

const BLOCKED_ALT_PATTERNS = [
  /\b(badge|build status|license|coverage|npm version|pypi|downloads|stars|forks|ci|workflow|sponsor|donate|logo|icon|avatar|discord|twitter|wechat)\b/i,
];

export function resolveGitHubAssetUrl(
  rawUrl: string,
  owner: string,
  repo: string,
  defaultBranch: string,
): string | null {
  let url = rawUrl.trim();
  if (!url) return null;

  // Strip surrounding < > from markdown angle-bracket URLs
  if (url.startsWith('<') && url.endsWith('>')) {
    url = url.slice(1, -1).trim();
  }

  // Strip optional markdown title: url "title"
  const spaceIdx = url.search(/\s+["'(]/);
  if (spaceIdx > 0) {
    url = url.slice(0, spaceIdx).trim();
  }

  if (url.startsWith('data:') || url.startsWith('mailto:') || url.startsWith('#')) {
    return null;
  }

  // Handle protocol-relative URLs
  if (url.startsWith('//')) {
    url = `https:${url}`;
  }

  if (/^https?:\/\//i.test(url)) {
    // Convert github.com/owner/repo/blob/branch/path -> raw.githubusercontent.com
    const blobMatch = url.match(
      /^https?:\/\/github\.com\/([^/]+)\/([^/]+)\/(?:blob|raw)\/([^/]+)\/(.+)$/i,
    );
    if (blobMatch) {
      const [, uOwner, uRepo, uBranch, uPath] = blobMatch;
      const cleanedPath = uPath.replace(/\?raw=true/i, '');
      return `https://raw.githubusercontent.com/${uOwner}/${uRepo}/${uBranch}/${cleanedPath}`;
    }
    return url;
  }

  // Relative path resolution
  const cleanRel = url
    .replace(/^\.?\//, '')
    .replace(/^(\.\.\/)+/, '');
  if (!cleanRel) return null;

  return `https://raw.githubusercontent.com/${owner}/${repo}/${defaultBranch}/${cleanRel}`;
}

export function isFilteredMediaUrl(url: string, altText = '', width?: number, height?: number): boolean {
  const lowerUrl = url.toLowerCase();

  for (const domain of BLOCKED_DOMAINS) {
    if (lowerUrl.includes(domain)) return true;
  }

  // Strip fragment for path checking
  const noHash = url.split('#')[0];
  for (const pattern of BLOCKED_PATH_PATTERNS) {
    if (pattern.test(noHash)) return true;
  }

  if (altText && BLOCKED_ALT_PATTERNS.some((p) => p.test(altText))) {
    return true;
  }

  if (typeof width === 'number' && !Number.isNaN(width) && width > 0 && width < 120) {
    return true;
  }
  if (typeof height === 'number' && !Number.isNaN(height) && height > 0 && height < 60) {
    return true;
  }
  if (
    typeof width === 'number' &&
    typeof height === 'number' &&
    width > 0 &&
    height > 0 &&
    width / height > 5
  ) {
    return true;
  }

  return false;
}

function parseDimensionAttr(tag: string, attr: 'width' | 'height'): number | undefined {
  const match = tag.match(new RegExp(`${attr}\\s*=\\s*["']?(\\d+)(?:px)?["']?`, 'i'));
  if (!match) return undefined;
  return Number.parseInt(match[1], 10);
}

function parseAttr(tag: string, attr: string): string {
  const match = tag.match(new RegExp(`${attr}\\s*=\\s*(?:"([^"]*)"|'([^']*)'|([^\\s>]+))`, 'i'));
  return (match?.[1] ?? match?.[2] ?? match?.[3] ?? '').trim();
}

export function extractReadmeImages(
  readme: string,
  owner: string,
  repo: string,
  defaultBranch: string,
  maxImages = 5,
): string[] {
  if (!readme) return [];

  const seen = new Set<string>();
  const results: string[] = [];

  const tryPush = (rawUrl: string, alt = '', width?: number, height?: number) => {
    if (results.length >= maxImages) return;
    // Skip dark-only duplicate if we're extracting default preview; keep neutral or light
    if (/#gh-dark-mode-only\b/i.test(rawUrl)) return;

    const resolved = resolveGitHubAssetUrl(rawUrl, owner, repo, defaultBranch);
    if (!resolved) return;

    const cleanUrl = resolved.replace(/#gh-(light|dark)-mode-only$/i, '');
    if (isFilteredMediaUrl(cleanUrl, alt, width, height)) return;

    const dedupKey = cleanUrl.split('?')[0].toLowerCase();
    if (seen.has(dedupKey)) return;
    seen.add(dedupKey);
    results.push(cleanUrl);
  };

  // 1. Markdown images: ![alt](url)
  const mdImgRegex = /!\[([^\]]*)\]\(([^)\n]+)\)/g;
  let match: RegExpExecArray | null;
  while ((match = mdImgRegex.exec(readme)) !== null) {
    tryPush(match[2], match[1]);
  }

  // 2. HTML <img> tags
  const htmlImgRegex = /<img\b[^>]*>/gi;
  while ((match = htmlImgRegex.exec(readme)) !== null) {
    const tag = match[0];
    const src = parseAttr(tag, 'src');
    if (!src) continue;
    const alt = parseAttr(tag, 'alt');
    const width = parseDimensionAttr(tag, 'width');
    const height = parseDimensionAttr(tag, 'height');
    tryPush(src, alt, width, height);
  }

  return results;
}

export function extractCustomSocialPreview(html: string): string | null {
  if (!html) return null;

  const metaRegex = /<meta\b[^>]*(?:property|name)\s*=\s*["'](?:og:image|twitter:image:src)["'][^>]*>/gi;
  let match: RegExpExecArray | null;
  while ((match = metaRegex.exec(html)) !== null) {
    const content = parseAttr(match[0], 'content');
    if (!content) continue;
    const lower = content.toLowerCase();
    // Explicitly reject auto-generated GitHub OpenGraph text cards
    if (lower.includes('opengraph.githubassets.com')) {
      continue;
    }
    // Strictly accept only author-uploaded custom Social Previews
    if (lower.includes('repository-images.githubusercontent.com')) {
      return content;
    }
  }
  return null;
}

export function computeAspectHint(id: string, coverType: CoverType): number {
  let hash = 0;
  for (let i = 0; i < id.length; i++) {
    hash = (hash * 31 + id.charCodeAt(i)) >>> 0;
  }
  const normalized = (hash % 100) / 100; // 0.00 .. 0.99
  if (coverType === 'poster') {
    return Number((0.86 + normalized * 0.24).toFixed(2)); // 0.86 ~ 1.10
  }
  if (coverType === 'social') {
    return 1.22; // Wide social preview clamped within [0.78, 1.25]
  }
  return Number((0.84 + normalized * 0.36).toFixed(2)); // 0.84 ~ 1.20
}

export async function fetchCustomSocialPreview(htmlUrl: string, timeoutMs = 5000): Promise<string | null> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(htmlUrl, {
      signal: controller.signal,
      headers: {
        'User-Agent': 'GitWan-Pipeline/1.0 (+https://github.com/buguoshixc/gitwan)',
        Accept: 'text/html',
      },
    });
    if (!res.ok) return null;
    const html = await res.text();
    return extractCustomSocialPreview(html);
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

export async function resolveCoverMedia(
  candidate: RawRepoCandidate,
  options: { skipSocialFetch?: boolean } = {},
): Promise<{ images: string[]; coverType: CoverType; aspectHint: number }> {
  // Tier 1: README demo screenshots / GIFs
  const readmeImages = extractReadmeImages(
    candidate.readmeRaw ?? '',
    candidate.owner,
    candidate.name,
    candidate.defaultBranch || 'main',
  );
  if (readmeImages.length > 0) {
    return {
      images: readmeImages,
      coverType: 'readme',
      aspectHint: computeAspectHint(candidate.id, 'readme'),
    };
  }

  // Tier 2: Author custom Social Preview (repository-images.githubusercontent.com ONLY)
  if (!options.skipSocialFetch && candidate.htmlUrl) {
    const socialUrl = await fetchCustomSocialPreview(candidate.htmlUrl);
    if (socialUrl) {
      return {
        images: [socialUrl],
        coverType: 'social',
        aspectHint: computeAspectHint(candidate.id, 'social'),
      };
    }
  }

  // Tier 3: Client dynamic geek poster fallback
  return {
    images: [],
    coverType: 'poster',
    aspectHint: computeAspectHint(candidate.id, 'poster'),
  };
}
