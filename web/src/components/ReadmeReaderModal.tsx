import { useEffect, useMemo, useRef, useState } from 'react';
import DOMPurify from 'dompurify';
import hljs from 'highlight.js/lib/core';
import javascript from 'highlight.js/lib/languages/javascript';
import typescript from 'highlight.js/lib/languages/typescript';
import python from 'highlight.js/lib/languages/python';
import bash from 'highlight.js/lib/languages/bash';
import json from 'highlight.js/lib/languages/json';
import rust from 'highlight.js/lib/languages/rust';
import go from 'highlight.js/lib/languages/go';
import dart from 'highlight.js/lib/languages/dart';
import yaml from 'highlight.js/lib/languages/yaml';
import xml from 'highlight.js/lib/languages/xml';
import css from 'highlight.js/lib/languages/css';
import { Marked } from 'marked';
import {
  ArrowLeft,
  ChevronDown,
  ChevronUp,
  ExternalLink,
  Languages,
  ListTree,
  Minus,
  Moon,
  Plus,
  Sparkles,
  Sun,
  BookOpenText,
} from 'lucide-react';
import type { ThemeKind } from '../types/gitwan';
import { fetchReadmeWithChineseProbe, type ReadmeFetchBundle } from '../lib/githubApi';
import { processReadme, slugifyHeading } from '../lib/readmePreprocessor';
import { useApp } from '../context/AppContext';
import { AiCompanionDrawer } from './AiCompanionDrawer';

hljs.registerLanguage('javascript', javascript);
hljs.registerLanguage('js', javascript);
hljs.registerLanguage('typescript', typescript);
hljs.registerLanguage('ts', typescript);
hljs.registerLanguage('python', python);
hljs.registerLanguage('py', python);
hljs.registerLanguage('bash', bash);
hljs.registerLanguage('sh', bash);
hljs.registerLanguage('shell', bash);
hljs.registerLanguage('json', json);
hljs.registerLanguage('rust', rust);
hljs.registerLanguage('rs', rust);
hljs.registerLanguage('go', go);
hljs.registerLanguage('dart', dart);
hljs.registerLanguage('yaml', yaml);
hljs.registerLanguage('yml', yaml);
hljs.registerLanguage('html', xml);
hljs.registerLanguage('xml', xml);
hljs.registerLanguage('css', css);

function renderHighlightedMarkdown(
  markdown: string,
  repoCtx: { owner: string; repo: string; defaultBranch: string },
): string {
  let headingCounter = 0;
  const markedInstance = new Marked({
    gfm: true,
    breaks: false,
    renderer: {
      heading({ tokens, depth }) {
        const text = this.parser.parseInline(tokens);
        const plain = text.replace(/<[^>]+>/g, '');
        const id = `${slugifyHeading(plain)}-${headingCounter++}`;
        return `<h${depth} id="${id}">${text}</h${depth}>\n`;
      },
      code({ text, lang }) {
        const language = (lang ?? '').trim().toLowerCase();
        let highlighted = '';
        if (language && hljs.getLanguage(language)) {
          highlighted = hljs.highlight(text, { language }).value;
        } else {
          highlighted = text
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;');
        }
        return `<pre><button type="button" class="gw-code-copy-btn" data-copy-code="1">复制</button><code class="hljs language-${language}">${highlighted}</code></pre>\n`;
      },
      link({ href, title, tokens }) {
        const text = this.parser.parseInline(tokens);
        let safeHref = (href ?? '#').trim();
        const isAnchor = safeHref.startsWith('#');
        const isMailOrExternal = /^(?:https?:\/\/|mailto:)/i.test(safeHref);
        if (!isAnchor && !isMailOrExternal && safeHref.length > 0) {
          const cleanRel = safeHref.replace(/^\.?\//, '');
          safeHref = `https://github.com/${repoCtx.owner}/${repoCtx.repo}/blob/${repoCtx.defaultBranch}/${cleanRel}`;
        }
        const isExternal = /^https?:\/\//i.test(safeHref);
        const titleAttr = title ? ` title="${title}"` : '';
        const targetAttr = isExternal ? ' target="_blank" rel="noreferrer"' : '';
        return `<a href="${safeHref}"${titleAttr}${targetAttr}>${text}</a>`;
      },
    },
  });

  const rawHtml = markedInstance.parse(markdown) as string;
  return DOMPurify.sanitize(rawHtml, {
    ADD_ATTR: ['target', 'rel', 'data-copy-code', 'id', 'align', 'loading'],
  });
}

export function ReadmeReaderModal() {
  const {
    activeReaderRepo,
    closeReadmeReader,
    settings,
    setTheme,
    updateSettings,
    githubToken,
    offlineReadmes,
    saveOfflineReadme,
    showToast,
  } = useApp();

  const [bundle, setBundle] = useState<ReadmeFetchBundle | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [useChinese, setUseChinese] = useState(false);
  const [badgesExpanded, setBadgesExpanded] = useState(false);
  const [showTocMobile, setShowTocMobile] = useState(false);
  const [showAiDrawer, setShowAiDrawer] = useState(false);
  const contentRef = useRef<HTMLDivElement | null>(null);

  const repo = activeReaderRepo;

  useEffect(() => {
    if (!repo) return;
    let cancelled = false;
    setError(null);
    setShowAiDrawer(false);
    setShowTocMobile(false);

    const cached = offlineReadmes[repo.id.toLowerCase()];
    if (cached) {
      setBundle({
        originalMarkdown: cached.originalMarkdown,
        chineseMarkdown: cached.chineseMarkdown,
        chineseFilePath: cached.chineseFilePath,
      });
      setUseChinese(Boolean(cached.chineseMarkdown));
      setLoading(false);
      return;
    }

    setBundle(null);
    setLoading(true);
    fetchReadmeWithChineseProbe({
      owner: repo.owner,
      repo: repo.name,
      defaultBranch: repo.defaultBranch || 'main',
      token: githubToken,
    })
      .then((res) => {
        if (cancelled) return;
        setBundle(res);
        setUseChinese(Boolean(res.chineseMarkdown));
        saveOfflineReadme({
          repoId: repo.id,
          originalMarkdown: res.originalMarkdown,
          chineseMarkdown: res.chineseMarkdown,
          chineseFilePath: res.chineseFilePath,
          cachedAt: Date.now(),
        });
      })
      .catch((err) => {
        if (cancelled) return;
        setError(err instanceof Error ? err.message : 'README 加载失败');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [repo?.id]);

  // Wire up one-click copy on code blocks
  useEffect(() => {
    const el = contentRef.current;
    if (!el) return;
    const onClick = async (e: MouseEvent) => {
      const target = e.target as HTMLElement | null;
      if (!target || target.dataset.copyCode !== '1') return;
      const code = target.parentElement?.querySelector('code')?.textContent ?? '';
      try {
        await navigator.clipboard.writeText(code);
        target.textContent = '已复制 ✓';
        window.setTimeout(() => {
          target.textContent = '复制';
        }, 1600);
      } catch {
        showToast('复制失败', 'error');
      }
    };
    el.addEventListener('click', onClick);
    return () => el.removeEventListener('click', onClick);
  }, [bundle, useChinese, settings.theme, showToast]);

  const activeMarkdown = useMemo(() => {
    if (!bundle) return '';
    return useChinese && bundle.chineseMarkdown ? bundle.chineseMarkdown : bundle.originalMarkdown;
  }, [bundle, useChinese]);

  const processed = useMemo(() => {
    if (!repo || !activeMarkdown) return null;
    return processReadme({
      rawMarkdown: activeMarkdown,
      owner: repo.owner,
      repo: repo.name,
      defaultBranch: repo.defaultBranch || 'main',
      isDark: settings.theme === 'dark',
      imageProxyTemplate: settings.imageProxyTemplate,
    });
  }, [repo, activeMarkdown, settings.theme, settings.imageProxyTemplate]);

  const renderedHtml = useMemo(() => {
    if (!processed || !repo) return '';
    return renderHighlightedMarkdown(processed.cleanedMarkdown, {
      owner: repo.owner,
      repo: repo.name,
      defaultBranch: repo.defaultBranch || 'main',
    });
  }, [processed, repo]);

  if (!repo) return null;

  const scrollToHeading = (title: string) => {
    const container = contentRef.current;
    if (!container) return;
    const headings = Array.from(container.querySelectorAll('h1, h2, h3'));
    const match = headings.find((h) => h.textContent?.trim() === title.trim());
    if (match) {
      match.scrollIntoView({ behavior: 'smooth', block: 'start' });
      setShowTocMobile(false);
    }
  };

  const themes: Array<{ id: ThemeKind; label: string; icon: typeof Sun }> = [
    { id: 'light', label: '浅色', icon: Sun },
    { id: 'dark', label: '深色', icon: Moon },
    { id: 'sepia', label: '羊皮纸', icon: BookOpenText },
  ];

  return (
    <div
      className="fixed inset-0 z-[55] flex flex-col"
      style={{ backgroundColor: 'var(--gw-canvas)', color: 'var(--gw-ink-primary)' }}
    >
      {/* Top reader toolbar */}
      <header
        className="flex flex-wrap items-center justify-between gap-2 border-b px-3 py-2.5 sm:px-5"
        style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
      >
        <div className="flex min-w-0 items-center gap-2.5">
          <button
            type="button"
            onClick={closeReadmeReader}
            className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1.5 text-xs font-bold transition-colors hover:opacity-80"
            style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-primary)' }}
          >
            <ArrowLeft className="h-4 w-4" />
            返回
          </button>
          <div className="min-w-0">
            <div className="truncate font-mono text-xs font-bold sm:text-sm">{repo.id}</div>
            <div className="hidden text-[11px] sm:block" style={{ color: 'var(--gw-ink-muted)' }}>
              {bundle?.chineseMarkdown
                ? `已探测官方中文文档 (${bundle.chineseFilePath ?? 'README_zh.md'})`
                : '沉浸式原生 README 阅读器'}
            </div>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {/* Official Chinese README toggle */}
          {bundle?.chineseMarkdown && (
            <button
              type="button"
              onClick={() => setUseChinese((v) => !v)}
              className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-bold"
              style={{
                borderColor: useChinese ? 'var(--gw-accent)' : 'var(--gw-border)',
                backgroundColor: useChinese ? 'var(--gw-accent-soft)' : 'var(--gw-canvas)',
                color: useChinese ? 'var(--gw-accent)' : 'var(--gw-ink-secondary)',
              }}
            >
              <Languages className="h-3.5 w-3.5" />
              {useChinese ? '官方中文' : '切回中文'}
            </button>
          )}

          {/* Theme quick buttons */}
          <div
            className="hidden items-center rounded-lg border p-0.5 sm:flex"
            style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
          >
            {themes.map((t) => {
              const Icon = t.icon;
              const active = settings.theme === t.id;
              return (
                <button
                  key={t.id}
                  type="button"
                  onClick={() => setTheme(t.id)}
                  title={t.label}
                  className="rounded-md px-2 py-1 text-xs font-semibold transition-colors"
                  style={{
                    backgroundColor: active ? 'var(--gw-accent-soft)' : 'transparent',
                    color: active ? 'var(--gw-accent)' : 'var(--gw-ink-muted)',
                  }}
                >
                  <Icon className="h-3.5 w-3.5" />
                </button>
              );
            })}
          </div>

          {/* Font size controls */}
          <div
            className="hidden items-center gap-1 rounded-lg border px-1.5 py-1 md:flex"
            style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
          >
            <button
              type="button"
              onClick={() =>
                updateSettings({ readerFontSize: Math.max(13.5, settings.readerFontSize - 1) })
              }
              className="p-0.5"
              title="缩小字号"
            >
              <Minus className="h-3.5 w-3.5" />
            </button>
            <span className="w-7 text-center text-[11px] font-bold">
              {Math.round(settings.readerFontSize)}
            </span>
            <button
              type="button"
              onClick={() =>
                updateSettings({ readerFontSize: Math.min(20, settings.readerFontSize + 1) })
              }
              className="p-0.5"
              title="放大字号"
            >
              <Plus className="h-3.5 w-3.5" />
            </button>
          </div>

          {/* Mobile TOC toggle */}
          {processed && processed.toc.length > 0 && (
            <button
              type="button"
              onClick={() => setShowTocMobile((v) => !v)}
              className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-semibold lg:hidden"
              style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
            >
              <ListTree className="h-3.5 w-3.5" />
              目录
            </button>
          )}

          {/* AI Companion Drawer */}
          <button
            type="button"
            onClick={() => setShowAiDrawer((v) => !v)}
            className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1.5 text-xs font-bold text-white"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            <Sparkles className="h-3.5 w-3.5" />
            AI 伴读
          </button>

          <a
            href={repo.htmlUrl}
            target="_blank"
            rel="noreferrer"
            className="hidden items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-semibold sm:inline-flex"
            style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
          >
            <ExternalLink className="h-3.5 w-3.5" />
            原文
          </a>
        </div>
      </header>

      {/* Main reader layout */}
      <div className="relative flex min-h-0 flex-1">
        {/* Desktop TOC Sidebar */}
        {processed && processed.toc.length > 0 && (
          <aside
            className="hidden w-64 shrink-0 overflow-y-auto border-r p-4 lg:block"
            style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-card)' }}
          >
            <div
              className="mb-3 flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider"
              style={{ color: 'var(--gw-ink-muted)' }}
            >
              <ListTree className="h-3.5 w-3.5" />
              文档目录
            </div>
            <nav className="space-y-1">
              {processed.toc.map((h) => (
                <button
                  key={h.anchor}
                  type="button"
                  onClick={() => scrollToHeading(h.title)}
                  className="block w-full truncate rounded-md py-1 text-left text-xs transition-colors hover:opacity-80"
                  style={{
                    paddingLeft: `${(h.level - 1) * 12 + 8}px`,
                    color: h.level === 1 ? 'var(--gw-ink-primary)' : 'var(--gw-ink-secondary)',
                    fontWeight: h.level === 1 ? 700 : 500,
                  }}
                >
                  {h.title}
                </button>
              ))}
            </nav>
          </aside>
        )}

        {/* Mobile TOC overlay */}
        {showTocMobile && processed && (
          <div
            className="absolute inset-x-0 top-0 z-20 max-h-72 overflow-y-auto border-b p-3 shadow-lg lg:hidden"
            style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
          >
            <div className="mb-2 text-xs font-bold" style={{ color: 'var(--gw-ink-muted)' }}>
              跳转到章节
            </div>
            <div className="space-y-1">
              {processed.toc.map((h) => (
                <button
                  key={h.anchor}
                  type="button"
                  onClick={() => scrollToHeading(h.title)}
                  className="block w-full truncate rounded-md py-1.5 text-left text-xs"
                  style={{
                    paddingLeft: `${(h.level - 1) * 12 + 8}px`,
                    color: 'var(--gw-ink-primary)',
                  }}
                >
                  {h.title}
                </button>
              ))}
            </div>
          </div>
        )}

        {/* Markdown Article */}
        <main className="flex-1 overflow-y-auto overscroll-contain px-4 py-6 sm:px-8">
          <div className="mx-auto max-w-3xl">
            {loading && (
              <div className="space-y-3 py-12 text-center">
                <div
                  className="mx-auto h-7 w-7 animate-spin rounded-full border-2 border-t-transparent"
                  style={{ borderColor: 'var(--gw-accent)', borderTopColor: 'transparent' }}
                />
                <div className="text-xs" style={{ color: 'var(--gw-ink-muted)' }}>
                  正在拉取 README 并自动探测官方中文文档…
                </div>
              </div>
            )}

            {error && (
              <div
                className="rounded-xl border p-5 text-center text-sm"
                style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-card)' }}
              >
                <p style={{ color: 'var(--gw-danger)' }}>{error}</p>
                <a
                  href={repo.htmlUrl}
                  target="_blank"
                  rel="noreferrer"
                  className="mt-3 inline-flex items-center gap-1 rounded-lg px-4 py-2 text-xs font-bold text-white"
                  style={{ backgroundColor: 'var(--gw-accent)' }}
                >
                  前往 GitHub 原页面阅读
                  <ExternalLink className="h-3.5 w-3.5" />
                </a>
              </div>
            )}

            {processed && (
              <>
                {/* Folded Shields Badges Pill */}
                {processed.foldedBadges.length > 0 && (
                  <div
                    className="mb-5 rounded-xl border px-3.5 py-2.5"
                    style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
                  >
                    <button
                      type="button"
                      onClick={() => setBadgesExpanded((v) => !v)}
                      className="flex w-full items-center justify-between text-xs font-semibold"
                      style={{ color: 'var(--gw-ink-secondary)' }}
                    >
                      <span>已自动折叠 {processed.foldedBadges.length} 个状态徽章（保持阅读清爽）</span>
                      {badgesExpanded ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
                    </button>
                    {badgesExpanded && (
                      <div className="mt-2 flex flex-wrap gap-1.5">
                        {processed.foldedBadges.map((b, i) => (
                          <span
                            key={i}
                            className="rounded-md px-2 py-0.5 text-[11px]"
                            style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-muted)' }}
                          >
                            {b}
                          </span>
                        ))}
                      </div>
                    )}
                  </div>
                )}

                <article
                  ref={contentRef}
                  className="gw-markdown rounded-2xl border p-5 sm:p-8"
                  style={{
                    fontSize: `${settings.readerFontSize}px`,
                    backgroundColor: 'var(--gw-card)',
                    borderColor: 'var(--gw-border)',
                  }}
                  dangerouslySetInnerHTML={{ __html: renderedHtml }}
                />
              </>
            )}
          </div>
        </main>

        {/* AI Companion Side Drawer */}
        {showAiDrawer && processed && (
          <div className="fixed inset-y-0 right-0 z-30 flex w-full max-w-[390px] shadow-2xl sm:static sm:w-auto sm:shadow-none">
            <AiCompanionDrawer
              key={repo.id}
              repo={repo}
              markdown={activeMarkdown}
              sections={processed.sections}
              onClose={() => setShowAiDrawer(false)}
            />
          </div>
        )}
      </div>
    </div>
  );
}
