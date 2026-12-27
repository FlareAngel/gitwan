import { useCallback, useEffect, useState } from 'react';
import {
  Bookmark,
  BookOpen,
  Calendar,
  ChevronLeft,
  ChevronRight,
  DownloadCloud,
  Flame,
  RefreshCw,
  Star,
} from 'lucide-react';
import type { DailyBriefing, FeedManifest, RepoItem } from '../types/gitwan';
import { formatCompactNumber, languageColor, rewriteImageUrl } from '../lib/constants';
import { fetchReadmeWithChineseProbe } from '../lib/githubApi';
import { fetchDailyBriefing, fetchManifest } from '../lib/staticFeedApi';
import { useApp } from '../context/AppContext';
import { GeekPoster } from '../components/GeekPoster';

export function DailyPage() {
  const {
    settings,
    githubToken,
    starredIds,
    toggleStar,
    readLaterIds,
    toggleReadLater,
    cacheRepos,
    saveOfflineReadme,
    openRepoDetail,
    openReadmeReader,
    showToast,
  } = useApp();

  const [manifest, setManifest] = useState<FeedManifest | null>(null);
  const [selectedDate, setSelectedDate] = useState<string>('');
  const [briefing, setBriefing] = useState<DailyBriefing | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [cachingOffline, setCachingOffline] = useState(false);
  const [cachedProgress, setCachedProgress] = useState({ done: 0, total: 0 });
  const [failedImages, setFailedImages] = useState<Record<string, boolean>>({});

  const loadDaily = useCallback(
    async (date?: string, forceRefresh = false) => {
      setLoading(true);
      setError(null);
      try {
        const mf = await fetchManifest(settings.customDataBaseUrl, forceRefresh);
        const target = date ?? mf.latestDaily;
        const daily = await fetchDailyBriefing(target, settings.customDataBaseUrl, forceRefresh);
        setManifest(mf);
        setSelectedDate(target);
        setBriefing(daily);
        cacheRepos(daily.items ?? []);
      } catch (err) {
        setError(err instanceof Error ? err.message : '加载每日早报失败');
      } finally {
        setLoading(false);
      }
    },
    [settings.customDataBaseUrl, cacheRepos],
  );

  useEffect(() => {
    void loadDaily();
  }, [loadDaily]);

  const availableDates = manifest?.availableDailies ?? [];
  const currentIndex = availableDates.indexOf(selectedDate);
  const hasNewer = currentIndex > 0;
  const hasOlder = currentIndex !== -1 && currentIndex < availableDates.length - 1;

  const handleOfflineCacheAll = async () => {
    const items = briefing?.items ?? [];
    if (items.length === 0 || cachingOffline) return;
    setCachingOffline(true);
    setCachedProgress({ done: 0, total: items.length });
    let okCount = 0;

    for (let i = 0; i < items.length; i++) {
      const repo = items[i];
      try {
        const res = await fetchReadmeWithChineseProbe({
          owner: repo.owner,
          repo: repo.name,
          defaultBranch: repo.defaultBranch || 'main',
          token: githubToken,
        });
        saveOfflineReadme({
          repoId: repo.id,
          originalMarkdown: res.originalMarkdown,
          chineseMarkdown: res.chineseMarkdown,
          chineseFilePath: res.chineseFilePath,
          cachedAt: Date.now(),
        });
        okCount++;
      } catch {
        // continue
      }
      setCachedProgress({ done: i + 1, total: items.length });
    }
    setCachingOffline(false);
    showToast(`已缓存本期 ${okCount} / ${items.length} 篇 README 到浏览器本地`, 'success');
  };

  return (
    <div className="mx-auto max-w-5xl px-3 pt-4 pb-24 sm:px-5 sm:pb-12">
      {/* Editorial Hero Header */}
      <section
        className="overflow-hidden rounded-2xl border p-5 sm:p-7"
        style={{
          backgroundColor: 'var(--gw-card)',
          borderColor: 'var(--gw-border)',
          boxShadow: 'var(--gw-shadow)',
        }}
      >
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="inline-flex items-center gap-2">
            <span
              className="rounded-lg px-2.5 py-1 text-xs font-extrabold uppercase tracking-wider"
              style={{ backgroundColor: 'var(--gw-accent-soft)', color: 'var(--gw-accent)' }}
            >
              DAILY BRIEFING
            </span>
            <span className="text-xs font-medium" style={{ color: 'var(--gw-ink-muted)' }}>
              14 天冷却去重 · Star 翻倍豁免
            </span>
          </div>

          {/* Date switcher */}
          <div className="flex items-center gap-1.5">
            <button
              type="button"
              disabled={!hasOlder || loading}
              onClick={() => hasOlder && void loadDaily(availableDates[currentIndex + 1])}
              className="rounded-lg border p-1.5 transition-opacity disabled:opacity-35"
              style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
              title="前一期"
            >
              <ChevronLeft className="h-4 w-4" />
            </button>

            <div className="relative flex items-center">
              <Calendar
                className="pointer-events-none absolute left-2.5 h-3.5 w-3.5"
                style={{ color: 'var(--gw-accent)' }}
              />
              <select
                value={selectedDate}
                onChange={(e) => void loadDaily(e.target.value)}
                className="rounded-lg border py-1.5 pr-3 pl-8 text-xs font-bold outline-none"
                style={{
                  borderColor: 'var(--gw-border)',
                  backgroundColor: 'var(--gw-canvas)',
                  color: 'var(--gw-ink-primary)',
                }}
              >
                {availableDates.map((d, idx) => (
                  <option key={d} value={d}>
                    {d} {idx === 0 ? '(最新)' : ''}
                  </option>
                ))}
              </select>
            </div>

            <button
              type="button"
              disabled={!hasNewer || loading}
              onClick={() => hasNewer && void loadDaily(availableDates[currentIndex - 1])}
              className="rounded-lg border p-1.5 transition-opacity disabled:opacity-35"
              style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
              title="后一期"
            >
              <ChevronRight className="h-4 w-4" />
            </button>

            <button
              type="button"
              onClick={() => void loadDaily(selectedDate || undefined, true)}
              className="rounded-lg border p-1.5"
              style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
              title="强制刷新"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
            </button>
          </div>
        </div>

        {loading && !briefing ? (
          <div className="mt-5 space-y-3 animate-pulse">
            <div className="h-7 w-3/4 rounded-lg" style={{ backgroundColor: 'var(--gw-chip-bg)' }} />
            <div className="h-4 w-full rounded" style={{ backgroundColor: 'var(--gw-chip-bg)' }} />
            <div className="h-4 w-5/6 rounded" style={{ backgroundColor: 'var(--gw-chip-bg)' }} />
          </div>
        ) : briefing ? (
          <>
            <h1 className="mt-4 text-xl font-extrabold leading-snug sm:text-2xl">
              {briefing.headline}
            </h1>
            <p className="mt-2.5 text-sm leading-relaxed" style={{ color: 'var(--gw-ink-secondary)' }}>
              {briefing.summary}
            </p>
            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 pt-3 border-t" style={{ borderColor: 'var(--gw-border)' }}>
              <span className="text-xs font-semibold" style={{ color: 'var(--gw-ink-muted)' }}>
                本期精选 {briefing.items.length} 个高潜力开源项目
              </span>
              <button
                type="button"
                onClick={() => void handleOfflineCacheAll()}
                disabled={cachingOffline}
                className="inline-flex items-center gap-1.5 rounded-xl border px-3.5 py-2 text-xs font-bold transition-colors hover:opacity-85 disabled:opacity-60"
                style={{
                  borderColor: 'var(--gw-accent)',
                  backgroundColor: 'var(--gw-accent-soft)',
                  color: 'var(--gw-accent)',
                }}
              >
                <DownloadCloud className="h-4 w-4" />
                {cachingOffline
                  ? `正在缓存 README (${cachedProgress.done}/${cachedProgress.total})…`
                  : '一键缓存本期全部 README'}
              </button>
            </div>
          </>
        ) : null}
      </section>

      {/* Error */}
      {error && (
        <div
          className="mt-5 rounded-2xl border p-6 text-center text-sm"
          style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)', color: 'var(--gw-danger)' }}
        >
          {error}
        </div>
      )}

      {/* Daily Feature Cards */}
      {briefing && (
        <div className="mt-5 space-y-4">
          {briefing.items.map((repo: RepoItem, idx: number) => {
            const isStarred = starredIds.has(repo.id);
            const isReadLater = readLaterIds.includes(repo.id);
            const hasCover =
              !failedImages[repo.id] &&
              repo.coverType !== 'poster' &&
              repo.images &&
              repo.images.length > 0;
            const coverUrl = hasCover
              ? rewriteImageUrl(repo.images[0], settings.imageProxyTemplate)
              : null;

            return (
              <article
                key={repo.id}
                onClick={() => openRepoDetail(repo)}
                className="group grid cursor-pointer overflow-hidden rounded-2xl border transition-all hover:-translate-y-0.5 md:grid-cols-[290px_1fr]"
                style={{
                  backgroundColor: 'var(--gw-card)',
                  borderColor: 'var(--gw-border)',
                  boxShadow: 'var(--gw-shadow)',
                }}
              >
                {/* Left cover */}
                <div
                  className="relative aspect-[16/10] w-full overflow-hidden md:aspect-auto md:h-full"
                  style={{ backgroundColor: 'var(--gw-chip-bg)' }}
                >
                  {coverUrl ? (
                    <img
                      src={coverUrl}
                      alt={repo.name}
                      loading="lazy"
                      onError={() => setFailedImages((p) => ({ ...p, [repo.id]: true }))}
                      className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-[1.03]"
                    />
                  ) : (
                    <GeekPoster repo={repo} />
                  )}

                  <div className="absolute top-3 left-3 flex items-center gap-1.5">
                    <span className="rounded-lg bg-black/65 px-2 py-0.5 font-mono text-xs font-extrabold text-white backdrop-blur-md">
                      #{String(idx + 1).padStart(2, '0')}
                    </span>
                    {repo.reFeatured && (
                      <span className="inline-flex items-center gap-0.5 rounded-lg bg-amber-500/90 px-2 py-0.5 text-[11px] font-bold text-white">
                        <Flame className="h-3 w-3" /> 热度再起
                      </span>
                    )}
                  </div>
                </div>

                {/* Right editorial body */}
                <div className="flex flex-col justify-between p-4 sm:p-5">
                  <div>
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <span className="font-mono text-xs font-semibold" style={{ color: 'var(--gw-ink-muted)' }}>
                        {repo.id}
                      </span>
                      <div className="flex items-center gap-2 text-xs font-bold">
                        <span className="inline-flex items-center gap-1" style={{ color: 'var(--gw-ink-primary)' }}>
                          <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-400" />
                          {formatCompactNumber(repo.stars)}
                        </span>
                        {repo.starsDelta24h > 0 && (
                          <span style={{ color: 'var(--gw-success)' }}>
                            +{formatCompactNumber(repo.starsDelta24h)}/日
                          </span>
                        )}
                        {repo.language && (
                          <span className="inline-flex items-center gap-1" style={{ color: 'var(--gw-ink-secondary)' }}>
                            <span
                              className="h-2 w-2 rounded-full"
                              style={{ backgroundColor: languageColor(repo.language) }}
                            />
                            {repo.language}
                          </span>
                        )}
                      </div>
                    </div>

                    <h2 className="mt-2 text-lg font-extrabold leading-snug" style={{ color: 'var(--gw-ink-primary)' }}>
                      {repo.zhTitle || repo.name}
                    </h2>

                    {repo.painPoint && (
                      <p className="mt-1.5 text-sm leading-relaxed" style={{ color: 'var(--gw-ink-secondary)' }}>
                        {repo.painPoint}
                      </p>
                    )}

                    {repo.highlights && repo.highlights.length > 0 && (
                      <div className="mt-3 flex flex-wrap gap-1.5">
                        {repo.highlights.slice(0, 3).map((hl, hIdx) => (
                          <span
                            key={hIdx}
                            className="rounded-lg px-2.5 py-1 text-xs font-medium"
                            style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-primary)' }}
                          >
                            ✦ {hl}
                          </span>
                        ))}
                      </div>
                    )}
                  </div>

                  {/* Card Actions */}
                  <div
                    className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t pt-3"
                    style={{ borderColor: 'var(--gw-border)' }}
                  >
                    <div className="flex items-center gap-1.5">
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          void toggleStar(repo);
                        }}
                        className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-bold"
                        style={{
                          borderColor: isStarred ? '#F59E0B' : 'var(--gw-border)',
                          color: isStarred ? '#F59E0B' : 'var(--gw-ink-secondary)',
                        }}
                      >
                        <Star className={`h-3.5 w-3.5 ${isStarred ? 'fill-amber-500' : ''}`} />
                        {isStarred ? '已 Star' : 'Star'}
                      </button>
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          toggleReadLater(repo);
                        }}
                        className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-bold"
                        style={{
                          borderColor: isReadLater ? 'var(--gw-accent)' : 'var(--gw-border)',
                          color: isReadLater ? 'var(--gw-accent)' : 'var(--gw-ink-secondary)',
                        }}
                      >
                        <Bookmark className={`h-3.5 w-3.5 ${isReadLater ? 'fill-current' : ''}`} />
                        稍后读
                      </button>
                    </div>

                    <button
                      type="button"
                      onClick={(e) => {
                        e.stopPropagation();
                        openReadmeReader(repo);
                      }}
                      className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-bold text-white"
                      style={{ backgroundColor: 'var(--gw-accent)' }}
                    >
                      <BookOpen className="h-3.5 w-3.5" />
                      精读 README
                    </button>
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
