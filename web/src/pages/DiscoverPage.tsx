import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  Languages,
  RefreshCw,
  Search,
  Shuffle,
  Sparkles,
  X,
} from 'lucide-react';
import type { RepoItem } from '../types/gitwan';
import { BUILT_IN_STACKS } from '../lib/constants';
import { aiBatchTranslateRepos, aiCurateExploreResults, aiExtractExploreQueries } from '../lib/aiClient';
import { buildCustomChannelQuery, searchRepositories } from '../lib/githubApi';
import { rerankCandidates } from '../lib/interestEngine';
import { fetchChannelItems, fetchRollingCuratedPool } from '../lib/staticFeedApi';
import { useApp } from '../context/AppContext';
import { MasonryGrid } from '../components/MasonryGrid';

export function DiscoverPage() {
  const {
    settings,
    githubToken,
    customChannels,
    interestEvidences,
    followedLogins,
    cacheRepos,
    openRepoDetail,
    getAiRuntimeConfig,
    pendingTopicSearch,
    consumePendingTopicSearch,
    showToast,
  } = useApp();

  const [selectedChannel, setSelectedChannel] = useState<string>('recommend');
  const [searchInput, setSearchInput] = useState('');
  const [activeSearchQuery, setActiveSearchQuery] = useState<string | null>(null);
  const [aiExploreMode, setAiExploreMode] = useState(false);

  const [loading, setLoading] = useState(true);
  const [translating, setTranslating] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [statusNotice, setStatusNotice] = useState<string | null>(null);

  const [topBatch, setTopBatch] = useState<RepoItem[]>([]);
  const [previousBatch, setPreviousBatch] = useState<RepoItem[]>([]);
  const curatedPoolRef = useRef<RepoItem[]>([]);
  const seenRef = useRef<Set<string>>(new Set());
  const roundRef = useRef(0);

  const loadChannel = useCallback(
    async (channel: string, opts: { shuffle?: boolean; forceRefresh?: boolean } = {}) => {
      const { shuffle = false, forceRefresh = false } = opts;
      setLoading(true);
      setError(null);
      setStatusNotice(null);

      try {
        let items: RepoItem[] = [];

        if (channel.startsWith('custom:')) {
          const chId = channel.slice(7);
          const rule = customChannels.find((c) => c.id === chId);
          if (rule) {
            items = await searchRepositories(buildCustomChannelQuery(rule), {
              token: githubToken,
              sort: 'stars',
              perPage: 24,
            });
            setStatusNotice(`自定义频道「${rule.name}」实时检索结果`);
          }
        } else if (channel === 'recommend' || channel === 'trending') {
          try {
            if (curatedPoolRef.current.length === 0 || forceRefresh) {
              curatedPoolRef.current = await fetchRollingCuratedPool(
                settings.customDataBaseUrl,
                forceRefresh,
              );
            }
            items = [...curatedPoolRef.current];
            if (channel === 'trending') {
              items.sort((a, b) => b.starsDelta24h * 20 + b.stars - (a.starsDelta24h * 20 + a.stars));
            } else {
              items = rerankCandidates({
                candidates: items,
                evidences: interestEvidences,
                followedOwners: followedLogins,
                seenRepoIds: shuffle ? seenRef.current : undefined,
                round: roundRef.current,
              });
            }
          } catch {
            const since = new Date(Date.now() - 14 * 86400_000).toISOString().slice(0, 10);
            items = await searchRepositories(`created:>${since} stars:>50`, {
              token: githubToken,
              sort: 'stars',
              perPage: 24,
            });
            setStatusNotice('静态数据池暂不可用，已自动回退到 GitHub 实时热门仓库');
          }
        } else {
          try {
            items = await fetchChannelItems(channel, settings.customDataBaseUrl, forceRefresh);
            items = rerankCandidates({
              candidates: items,
              evidences: interestEvidences,
              followedOwners: followedLogins,
              seenRepoIds: shuffle ? seenRef.current : undefined,
              round: roundRef.current,
            });
          } catch {
            items = await searchRepositories(`topic:${channel} stars:>50`, {
              token: githubToken,
              sort: 'stars',
              perPage: 24,
            });
            setStatusNotice('以下结果来自 GitHub 实时搜索');
          }
        }

        cacheRepos(items);
        const batchSize = 24;

        if (shuffle && topBatch.length > 0) {
          const topIds = new Set(topBatch.map((r) => r.id));
          const fresh = items.filter((r) => !topIds.has(r.id)).slice(0, batchSize);
          const nextTop = fresh.length > 0 ? fresh : items.slice(0, batchSize);
          setPreviousBatch((prev) => [...topBatch, ...prev].slice(0, 48));
          setTopBatch(nextTop);
          nextTop.forEach((r) => seenRef.current.add(r.id));
        } else {
          const first = items.slice(0, batchSize);
          setTopBatch(first);
          setPreviousBatch([]);
          seenRef.current = new Set(first.map((r) => r.id));
        }
      } catch (err) {
        setError(err instanceof Error ? err.message : '加载内容池失败');
      } finally {
        setLoading(false);
      }
    },
    [
      customChannels,
      githubToken,
      settings.customDataBaseUrl,
      interestEvidences,
      followedLogins,
      cacheRepos,
      topBatch,
    ],
  );

  const runSearch = useCallback(
    async (rawQuery: string, forceAi?: boolean) => {
      const q = rawQuery.trim();
      if (!q) {
        setActiveSearchQuery(null);
        await loadChannel(selectedChannel);
        return;
      }

      const useAi = forceAi ?? aiExploreMode;
      setActiveSearchQuery(q);
      setLoading(true);
      setError(null);
      setStatusNotice(null);

      try {
        if (useAi) {
          const cfg = getAiRuntimeConfig();
          const queries = await aiExtractExploreQueries(cfg, q);
          const mergedMap = new Map<string, RepoItem>();
          for (const gq of queries) {
            const list = await searchRepositories(gq, { token: githubToken, sort: 'stars', perPage: 16 });
            for (const item of list) mergedMap.set(item.id.toLowerCase(), item);
          }
          const candidates = Array.from(mergedMap.values());
          const curated = await aiCurateExploreResults(cfg, q, candidates);
          cacheRepos(curated);
          setTopBatch(curated);
          setPreviousBatch([]);
          setStatusNotice(`AI 自然语言探索已为你精选 ${curated.length} 个项目（检索式：${queries.join(' | ')}）`);
        } else {
          const items = await searchRepositories(q, {
            token: githubToken,
            sort: 'stars',
            perPage: 24,
          });
          cacheRepos(items);
          setTopBatch(items);
          setPreviousBatch([]);
          setStatusNotice(`GitHub 实时检索「${q}」共返回 ${items.length} 个原仓结果`);
        }
      } catch (err) {
        setError(err instanceof Error ? err.message : '检索失败');
      } finally {
        setLoading(false);
      }
    },
    [aiExploreMode, selectedChannel, loadChannel, getAiRuntimeConfig, githubToken, cacheRepos],
  );

  // Initial load & channel change
  useEffect(() => {
    if (activeSearchQuery) return;
    void loadChannel(selectedChannel);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selectedChannel, settings.customDataBaseUrl]);

  // Handle cross-page topic click
  useEffect(() => {
    if (!pendingTopicSearch) return;
    const topic = consumePendingTopicSearch();
    if (!topic) return;
    const query = `topic:${topic}`;
    setSearchInput(query);
    setAiExploreMode(false);
    void runSearch(query, false);
  }, [pendingTopicSearch, consumePendingTopicSearch, runSearch]);

  const hasUntranslatedRealtime = useMemo(
    () => topBatch.some((r) => r.isRealtimeSearch && !r.aiEnriched),
    [topBatch],
  );

  const handleBatchTranslate = async () => {
    if (translating) return;
    setTranslating(true);
    try {
      const cfg = getAiRuntimeConfig();
      const map = await aiBatchTranslateRepos(cfg, topBatch);
      setTopBatch((prev) =>
        prev.map((r) => {
          const hit = map[r.id.toLowerCase()];
          if (!hit) return r;
          return { ...r, zhTitle: hit.zhTitle, painPoint: hit.painPoint, aiEnriched: true };
        }),
      );
      showToast(`已为 ${Object.keys(map).length} 个项目生成中文极客卡片`, 'success');
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'AI 批量翻译失败', 'error');
    } finally {
      setTranslating(false);
    }
  };

  const handleShuffle = () => {
    roundRef.current += 1;
    if (activeSearchQuery) {
      void runSearch(activeSearchQuery);
      return;
    }
    void loadChannel(selectedChannel, { shuffle: true });
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="mx-auto max-w-[1440px] px-3 pt-4 pb-24 sm:px-5 sm:pb-12">
      {/* Search + AI Explore bar */}
      <div className="flex flex-col gap-2.5 sm:flex-row sm:items-center">
        <form
          onSubmit={(e) => {
            e.preventDefault();
            void runSearch(searchInput);
          }}
          className="relative flex flex-1 items-center"
        >
          <Search
            className="pointer-events-none absolute left-3.5 h-4 w-4"
            style={{ color: aiExploreMode ? 'var(--gw-accent)' : 'var(--gw-ink-muted)' }}
          />
          <input
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            placeholder={
              aiExploreMode
                ? '用自然语言描述需求（如：轻量级本地离线 PDF 知识库工具）…'
                : '搜索 GitHub 开源仓库、topic:rust 或语言关键字…'
            }
            className="w-full rounded-xl border py-2.5 pr-24 pl-10 text-sm outline-none transition-colors"
            style={{
              backgroundColor: 'var(--gw-card)',
              borderColor: aiExploreMode ? 'var(--gw-accent)' : 'var(--gw-border)',
              color: 'var(--gw-ink-primary)',
            }}
          />
          {searchInput && (
            <button
              type="button"
              onClick={() => {
                setSearchInput('');
                if (activeSearchQuery) {
                  setActiveSearchQuery(null);
                  void loadChannel(selectedChannel);
                }
              }}
              className="absolute right-16 rounded-full p-1 hover:opacity-80"
              style={{ color: 'var(--gw-ink-muted)' }}
              aria-label="清空搜索"
            >
              <X className="h-4 w-4" />
            </button>
          )}
          <button
            type="submit"
            className="absolute right-1.5 rounded-lg px-3 py-1.5 text-xs font-bold text-white"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            {aiExploreMode ? '探索' : '搜索'}
          </button>
        </form>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => setAiExploreMode((v) => !v)}
            className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl border px-3.5 py-2.5 text-xs font-bold transition-colors sm:flex-none"
            style={{
              borderColor: aiExploreMode ? 'var(--gw-accent)' : 'var(--gw-border)',
              backgroundColor: aiExploreMode ? 'var(--gw-accent-soft)' : 'var(--gw-card)',
              color: aiExploreMode ? 'var(--gw-accent)' : 'var(--gw-ink-secondary)',
            }}
          >
            <Sparkles className="h-3.5 w-3.5" />
            AI 自然语言探索
          </button>

          <button
            type="button"
            onClick={handleShuffle}
            disabled={loading}
            className="inline-flex items-center gap-1.5 rounded-xl border px-3.5 py-2.5 text-xs font-bold transition-colors hover:opacity-90 disabled:opacity-50"
            style={{
              borderColor: 'var(--gw-border)',
              backgroundColor: 'var(--gw-card)',
              color: 'var(--gw-ink-primary)',
            }}
          >
            <Shuffle className="h-3.5 w-3.5" style={{ color: 'var(--gw-accent)' }} />
            换一批
          </button>
        </div>
      </div>

      {/* Channel pills */}
      <div className="no-scrollbar mt-3.5 flex items-center gap-2 overflow-x-auto pb-1">
        {[
          { id: 'recommend', label: '✨ 推荐' },
          { id: 'trending', label: '🔥 热榜' },
          ...BUILT_IN_STACKS.map((s) => ({ id: s.id, label: `${s.emoji} ${s.shortName}` })),
          ...customChannels.map((c) => ({ id: `custom:${c.id}`, label: `📌 ${c.name}` })),
        ].map((ch) => {
          const active = !activeSearchQuery && selectedChannel === ch.id;
          return (
            <button
              key={ch.id}
              type="button"
              onClick={() => {
                setActiveSearchQuery(null);
                setSearchInput('');
                setSelectedChannel(ch.id);
              }}
              className="shrink-0 rounded-xl border px-3 py-1.5 text-xs font-bold transition-all"
              style={{
                borderColor: active ? 'var(--gw-accent)' : 'var(--gw-border)',
                backgroundColor: active ? 'var(--gw-accent-soft)' : 'var(--gw-card)',
                color: active ? 'var(--gw-accent)' : 'var(--gw-ink-secondary)',
              }}
            >
              {ch.label}
            </button>
          );
        })}
      </div>

      {/* Status / Manual AI Batch Translate Banner */}
      {(statusNotice || hasUntranslatedRealtime) && (
        <div
          className="mt-3 flex flex-wrap items-center justify-between gap-2 rounded-xl border px-3.5 py-2.5 text-xs"
          style={{
            backgroundColor: 'var(--gw-card)',
            borderColor: 'var(--gw-border)',
            color: 'var(--gw-ink-secondary)',
          }}
        >
          <span>{statusNotice || '当前为实时英文搜索原仓卡片，按需手动触发 AI 翻译，绝不后台偷跑 Token'}</span>
          {hasUntranslatedRealtime && (
            <button
              type="button"
              onClick={() => void handleBatchTranslate()}
              disabled={translating}
              className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-bold text-white disabled:opacity-60"
              style={{ backgroundColor: 'var(--gw-accent)' }}
            >
              <Languages className="h-3.5 w-3.5" />
              {translating ? 'AI 翻译中…' : 'AI 批量翻中文'}
            </button>
          )}
        </div>
      )}

      {/* Error State */}
      {error && (
        <div
          className="mt-6 rounded-2xl border p-6 text-center"
          style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
        >
          <p className="text-sm font-medium" style={{ color: 'var(--gw-danger)' }}>
            {error}
          </p>
          <button
            type="button"
            onClick={() =>
              activeSearchQuery
                ? void runSearch(activeSearchQuery)
                : void loadChannel(selectedChannel, { forceRefresh: true })
            }
            className="mt-3 inline-flex items-center gap-1.5 rounded-xl px-4 py-2 text-xs font-bold text-white"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            <RefreshCw className="h-3.5 w-3.5" />
            重新加载
          </button>
        </div>
      )}

      {/* Loading Skeletons */}
      {loading && topBatch.length === 0 && (
        <div className="mt-4 grid grid-cols-2 gap-3.5 sm:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5">
          {Array.from({ length: 10 }).map((_, idx) => (
            <div
              key={idx}
              className="animate-pulse overflow-hidden rounded-[14px] border"
              style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
            >
              <div
                className="w-full"
                style={{
                  aspectRatio: idx % 2 === 0 ? '1.05' : '0.88',
                  backgroundColor: 'var(--gw-chip-bg)',
                }}
              />
              <div className="space-y-2 p-3">
                <div className="h-3.5 w-5/6 rounded" style={{ backgroundColor: 'var(--gw-chip-bg)' }} />
                <div className="h-3 w-2/3 rounded" style={{ backgroundColor: 'var(--gw-chip-bg)' }} />
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Top Batch Masonry */}
      {topBatch.length > 0 && (
        <div className="mt-4">
          <MasonryGrid
            items={topBatch}
            onOpen={openRepoDetail}
            onTopicClick={(tag) => {
              const q = `topic:${tag}`;
              setSearchInput(q);
              setAiExploreMode(false);
              void runSearch(q, false);
            }}
          />
        </div>
      )}

      {/* 「上次看到这里」 divider + previous batch */}
      {previousBatch.length > 0 && (
        <div className="mt-8">
          <div className="mb-5 flex items-center gap-3">
            <div className="h-px flex-1" style={{ backgroundColor: 'var(--gw-border)' }} />
            <span
              className="rounded-full border px-3.5 py-1 text-xs font-bold"
              style={{
                borderColor: 'var(--gw-border)',
                backgroundColor: 'var(--gw-card)',
                color: 'var(--gw-ink-muted)',
              }}
            >
              上次看到这里 · 以下为上一批次
            </span>
            <div className="h-px flex-1" style={{ backgroundColor: 'var(--gw-border)' }} />
          </div>
          <MasonryGrid
            items={previousBatch}
            onOpen={openRepoDetail}
            onTopicClick={(tag) => {
              const q = `topic:${tag}`;
              setSearchInput(q);
              setAiExploreMode(false);
              void runSearch(q, false);
            }}
          />
        </div>
      )}
    </div>
  );
}
