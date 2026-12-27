import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  BellOff,
  Check,
  ExternalLink,
  Pin,
  Plus,
  Radar,
  RefreshCw,
  Sparkles,
  Trash2,
} from 'lucide-react';
import type { ReleaseRadarItem, RepoItem } from '../types/gitwan';
import { BUILT_IN_STACKS, GUEST_RADAR_SEEDS, formatRelativeDate } from '../lib/constants';
import { aiGenerateCustomChannel, aiSummarizeRelease } from '../lib/aiClient';
import { fetchBatchReleases } from '../lib/githubApi';
import { fetchChannelItems } from '../lib/staticFeedApi';
import { useApp } from '../context/AppContext';
import { MasonryGrid } from '../components/MasonryGrid';

export function SubscribePage() {
  const {
    settings,
    githubToken,
    starredIds,
    customChannels,
    addCustomChannel,
    removeCustomChannel,
    toggleStackSubscription,
    pinnedRadarRepos,
    mutedRadarRepos,
    togglePinRadarRepo,
    toggleMuteRadarRepo,
    cachedReleases,
    setCachedReleases,
    cacheRepos,
    openRepoDetail,
    getAiRuntimeConfig,
    showToast,
  } = useApp();

  const [segment, setSegment] = useState<'stacks' | 'radar'>('stacks');

  // Track 1: Stack Discovery
  const [stackFeed, setStackFeed] = useState<RepoItem[]>([]);
  const [loadingStacks, setLoadingStacks] = useState(true);
  const [showChannelBuilder, setShowChannelBuilder] = useState(false);
  const [aiChannelPrompt, setAiChannelPrompt] = useState('');
  const [generatingChannel, setGeneratingChannel] = useState(false);
  const [manualName, setManualName] = useState('');
  const [manualQuery, setManualQuery] = useState('');
  const [manualLang, setManualLang] = useState('');

  // Track 2: Release Radar
  const [loadingRadar, setLoadingRadar] = useState(false);
  const [includePrerelease, setIncludePrerelease] = useState(false);
  const [showMuted, setShowMuted] = useState(false);
  const [pinInput, setPinInput] = useState('');
  const [summarizingMap, setSummarizingMap] = useState<Record<string, boolean>>({});

  const loadStackFeed = useCallback(async () => {
    setLoadingStacks(true);
    try {
      const seen = new Set<string>();
      const merged: RepoItem[] = [];
      const settled = await Promise.allSettled(
        settings.subscribedStacks.map((id) => fetchChannelItems(id, settings.customDataBaseUrl)),
      );
      for (const s of settled) {
        if (s.status !== 'fulfilled') continue;
        for (const r of s.value.slice(0, 10)) {
          const key = r.id.toLowerCase();
          if (!seen.has(key)) {
            seen.add(key);
            merged.push(r);
          }
        }
      }
      merged.sort((a, b) => b.starsDelta24h * 20 + b.stars - (a.starsDelta24h * 20 + a.stars));
      cacheRepos(merged);
      setStackFeed(merged);
    } finally {
      setLoadingStacks(false);
    }
  }, [settings.subscribedStacks, settings.customDataBaseUrl, cacheRepos]);

  useEffect(() => {
    void loadStackFeed();
  }, [loadStackFeed]);

  const refreshRadar = useCallback(async () => {
    setLoadingRadar(true);
    try {
      const mutedSet = new Set(mutedRadarRepos.map((m) => m.toLowerCase()));
      const pool = Array.from(
        new Set([
          ...pinnedRadarRepos,
          ...Array.from(starredIds).slice(0, 60),
        ]),
      ).filter((id) => !mutedSet.has(id.toLowerCase()));

      const targets = pool.length > 0 ? pool : GUEST_RADAR_SEEDS;
      const fetched = await fetchBatchReleases(targets, {
        token: githubToken,
        includePrerelease,
      });

      const prevSummaryByKey = new Map(
        cachedReleases
          .filter((r) => r.aiSummary)
          .map((r) => [`${r.repoId.toLowerCase()}@${r.tagName}`, r.aiSummary]),
      );

      const enriched: ReleaseRadarItem[] = fetched.map((r) => ({
        ...r,
        isPinned: pinnedRadarRepos.some((p) => p.toLowerCase() === r.repoId.toLowerCase()),
        isMuted: mutedSet.has(r.repoId.toLowerCase()),
        aiSummary: prevSummaryByKey.get(`${r.repoId.toLowerCase()}@${r.tagName}`),
      }));

      setCachedReleases(enriched);
      showToast(
        githubToken
          ? `GraphQL 批量扫描完成，发现 ${enriched.length} 个正式版发布`
          : `游客模式已扫描 ${enriched.length} 个示例/标星仓库发布（配置 PAT 可支持 60 仓 GraphQL 批量追踪）`,
        'success',
      );
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'Release 雷达刷新失败', 'error');
    } finally {
      setLoadingRadar(false);
    }
  }, [
    pinnedRadarRepos,
    mutedRadarRepos,
    starredIds,
    githubToken,
    includePrerelease,
    cachedReleases,
    setCachedReleases,
    showToast,
  ]);

  useEffect(() => {
    if (segment === 'radar' && cachedReleases.length === 0 && !loadingRadar) {
      void refreshRadar();
    }
  }, [segment, cachedReleases.length, loadingRadar, refreshRadar]);

  const handleAiGenerateChannel = async () => {
    if (!aiChannelPrompt.trim() || generatingChannel) return;
    setGeneratingChannel(true);
    try {
      const cfg = getAiRuntimeConfig();
      const rule = await aiGenerateCustomChannel(cfg, aiChannelPrompt.trim());
      addCustomChannel(rule);
      setAiChannelPrompt('');
      setShowChannelBuilder(false);
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'AI 生成频道规则失败', 'error');
    } finally {
      setGeneratingChannel(false);
    }
  };

  const handleManualCreateChannel = (e: React.FormEvent) => {
    e.preventDefault();
    if (!manualName.trim() || !manualQuery.trim()) return;
    addCustomChannel({
      name: manualName.trim(),
      query: manualQuery.trim(),
      lang: manualLang.trim() || undefined,
      days: 30,
      minStars: 50,
      popularityWeight: 0.5,
      boostWords: [],
    });
    setManualName('');
    setManualQuery('');
    setManualLang('');
    setShowChannelBuilder(false);
  };

  const handleSummarizeRelease = async (rel: ReleaseRadarItem) => {
    const key = `${rel.repoId}@${rel.tagName}`;
    setSummarizingMap((p) => ({ ...p, [key]: true }));
    try {
      const cfg = getAiRuntimeConfig();
      const summary = await aiSummarizeRelease(cfg, {
        repoId: rel.repoId,
        tagName: rel.tagName,
        changelog: rel.body || rel.releaseName,
      });
      setCachedReleases(
        cachedReleases.map((item) =>
          item.repoId === rel.repoId && item.tagName === rel.tagName
            ? { ...item, aiSummary: summary }
            : item,
        ),
      );
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'AI 提炼升级亮点失败', 'error');
    } finally {
      setSummarizingMap((p) => ({ ...p, [key]: false }));
    }
  };

  const visibleReleases = useMemo(() => {
    const mutedSet = new Set(mutedRadarRepos.map((m) => m.toLowerCase()));
    return cachedReleases.filter((r) => showMuted || !mutedSet.has(r.repoId.toLowerCase()));
  }, [cachedReleases, mutedRadarRepos, showMuted]);

  return (
    <div className="mx-auto max-w-[1440px] px-3 pt-4 pb-24 sm:px-5 sm:pb-12">
      {/* Segment Switch */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div
          className="inline-flex rounded-xl border p-1"
          style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
        >
          <button
            type="button"
            onClick={() => setSegment('stacks')}
            className="rounded-lg px-4 py-1.5 text-xs font-bold transition-colors"
            style={{
              backgroundColor: segment === 'stacks' ? 'var(--gw-accent)' : 'transparent',
              color: segment === 'stacks' ? '#fff' : 'var(--gw-ink-secondary)',
            }}
          >
            技术栈订阅 ({settings.subscribedStacks.length})
          </button>
          <button
            type="button"
            onClick={() => setSegment('radar')}
            className="inline-flex items-center gap-1.5 rounded-lg px-4 py-1.5 text-xs font-bold transition-colors"
            style={{
              backgroundColor: segment === 'radar' ? 'var(--gw-accent)' : 'transparent',
              color: segment === 'radar' ? '#fff' : 'var(--gw-ink-secondary)',
            }}
          >
            <Radar className="h-3.5 w-3.5" />
            Release 雷达
          </button>
        </div>

        {segment === 'stacks' ? (
          <button
            type="button"
            onClick={() => setShowChannelBuilder((v) => !v)}
            className="inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2 text-xs font-bold text-white"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            <Plus className="h-3.5 w-3.5" />
            新建自定义 / AI 频道
          </button>
        ) : (
          <button
            type="button"
            onClick={() => void refreshRadar()}
            disabled={loadingRadar}
            className="inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2 text-xs font-bold text-white disabled:opacity-60"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            <RefreshCw className={`h-3.5 w-3.5 ${loadingRadar ? 'animate-spin' : ''}`} />
            {loadingRadar ? '正在扫描新版本…' : '立即扫描新版本'}
          </button>
        )}
      </div>

      {segment === 'stacks' ? (
        <div className="mt-4 space-y-5">
          {/* Custom / AI Channel Builder */}
          {showChannelBuilder && (
            <div
              className="grid gap-4 rounded-2xl border p-4 sm:grid-cols-2 sm:p-5"
              style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
            >
              <div>
                <div className="flex items-center gap-1.5 text-sm font-bold" style={{ color: 'var(--gw-accent)' }}>
                  <Sparkles className="h-4 w-4" /> AI 一键生成频道规则
                </div>
                <p className="mt-1 text-xs" style={{ color: 'var(--gw-ink-muted)' }}>
                  用自然语言描述你想追踪的细分赛道，AI 自动生成永久本地生效的 GitHub 检索频道。
                </p>
                <div className="mt-3 flex gap-2">
                  <input
                    value={aiChannelPrompt}
                    onChange={(e) => setAiChannelPrompt(e.target.value)}
                    placeholder="例：Rust 写的轻量级终端工具或数据库"
                    className="flex-1 rounded-xl border px-3 py-2 text-xs outline-none"
                    style={{
                      borderColor: 'var(--gw-border)',
                      backgroundColor: 'var(--gw-canvas)',
                      color: 'var(--gw-ink-primary)',
                    }}
                  />
                  <button
                    type="button"
                    onClick={() => void handleAiGenerateChannel()}
                    disabled={generatingChannel}
                    className="rounded-xl px-3.5 py-2 text-xs font-bold text-white disabled:opacity-60"
                    style={{ backgroundColor: 'var(--gw-accent)' }}
                  >
                    {generatingChannel ? '生成中…' : 'AI 生成'}
                  </button>
                </div>
              </div>

              <form onSubmit={handleManualCreateChannel} className="space-y-2 border-t pt-3 sm:border-t-0 sm:border-l sm:pt-0 sm:pl-4" style={{ borderColor: 'var(--gw-border)' }}>
                <div className="text-sm font-bold">手动创建频道</div>
                <div className="grid grid-cols-2 gap-2">
                  <input
                    value={manualName}
                    onChange={(e) => setManualName(e.target.value)}
                    placeholder="频道名（如：MCP 工具）"
                    className="rounded-xl border px-3 py-2 text-xs outline-none"
                    style={{
                      borderColor: 'var(--gw-border)',
                      backgroundColor: 'var(--gw-canvas)',
                      color: 'var(--gw-ink-primary)',
                    }}
                  />
                  <input
                    value={manualLang}
                    onChange={(e) => setManualLang(e.target.value)}
                    placeholder="限定语言（可选，如 Rust）"
                    className="rounded-xl border px-3 py-2 text-xs outline-none"
                    style={{
                      borderColor: 'var(--gw-border)',
                      backgroundColor: 'var(--gw-canvas)',
                      color: 'var(--gw-ink-primary)',
                    }}
                  />
                </div>
                <div className="flex gap-2">
                  <input
                    value={manualQuery}
                    onChange={(e) => setManualQuery(e.target.value)}
                    placeholder="GitHub 检索词（如 topic:mcp）"
                    className="flex-1 rounded-xl border px-3 py-2 text-xs outline-none"
                    style={{
                      borderColor: 'var(--gw-border)',
                      backgroundColor: 'var(--gw-canvas)',
                      color: 'var(--gw-ink-primary)',
                    }}
                  />
                  <button
                    type="submit"
                    className="rounded-xl border px-3.5 py-2 text-xs font-bold"
                    style={{ borderColor: 'var(--gw-accent)', color: 'var(--gw-accent)' }}
                  >
                    保存
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* 8 Built-in Stacks subscription selector */}
          <div
            className="rounded-2xl border p-4"
            style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
          >
            <div className="mb-3 text-xs font-bold" style={{ color: 'var(--gw-ink-muted)' }}>
              点击开关订阅内置 8 大高活跃技术栈（自动聚合下方动态流）：
            </div>
            <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
              {BUILT_IN_STACKS.map((stack) => {
                const active = settings.subscribedStacks.includes(stack.id);
                return (
                  <button
                    key={stack.id}
                    type="button"
                    onClick={() => toggleStackSubscription(stack.id)}
                    className="flex items-start justify-between gap-2 rounded-xl border p-3 text-left transition-all"
                    style={{
                      borderColor: active ? 'var(--gw-accent)' : 'var(--gw-border)',
                      backgroundColor: active ? 'var(--gw-accent-soft)' : 'var(--gw-canvas)',
                    }}
                  >
                    <div className="min-w-0">
                      <div className="text-xs font-bold" style={{ color: 'var(--gw-ink-primary)' }}>
                        {stack.emoji} {stack.name}
                      </div>
                      <div className="mt-0.5 line-clamp-1 text-[11px]" style={{ color: 'var(--gw-ink-muted)' }}>
                        {stack.description}
                      </div>
                    </div>
                    {active && <Check className="h-4 w-4 shrink-0" style={{ color: 'var(--gw-accent)' }} />}
                  </button>
                );
              })}
            </div>

            {customChannels.length > 0 && (
              <div className="mt-4 border-t pt-3" style={{ borderColor: 'var(--gw-border)' }}>
                <div className="mb-2 text-xs font-bold" style={{ color: 'var(--gw-ink-muted)' }}>
                  我的自定义频道（在「发现」顶栏也可一键切换）
                </div>
                <div className="flex flex-wrap gap-2">
                  {customChannels.map((c) => (
                    <span
                      key={c.id}
                      className="inline-flex items-center gap-1.5 rounded-lg border px-2.5 py-1 text-xs font-semibold"
                      style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
                    >
                      📌 {c.name}
                      <span className="font-mono text-[10px]" style={{ color: 'var(--gw-ink-muted)' }}>
                        ({c.query})
                      </span>
                      <button
                        type="button"
                        onClick={() => removeCustomChannel(c.id)}
                        className="ml-1 opacity-60 hover:opacity-100"
                        title="删除频道"
                      >
                        <Trash2 className="h-3 w-3" />
                      </button>
                    </span>
                  ))}
                </div>
              </div>
            )}
          </div>

          {/* Merged Stack Feed */}
          {loadingStacks ? (
            <div className="py-10 text-center text-xs" style={{ color: 'var(--gw-ink-muted)' }}>
              正在聚合已订阅技术栈热门仓库…
            </div>
          ) : stackFeed.length > 0 ? (
            <MasonryGrid items={stackFeed} onOpen={openRepoDetail} />
          ) : (
            <div
              className="rounded-2xl border p-8 text-center text-sm"
              style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)', color: 'var(--gw-ink-muted)' }}
            >
              请至少勾选 1 个技术栈来聚合你的专属开源动态流。
            </div>
          )}
        </div>
      ) : (
        <div className="mt-4 space-y-4">
          {/* Radar Controls */}
          <div
            className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border p-4"
            style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
          >
            <form
              className="flex flex-1 min-w-[240px] gap-2"
              onSubmit={(e) => {
                e.preventDefault();
                const val = pinInput.trim();
                if (!val.includes('/')) {
                  showToast('请输入 owner/repo 格式，如 oven-sh/bun', 'error');
                  return;
                }
                togglePinRadarRepo(val);
                setPinInput('');
                showToast(`已置顶监控 ${val}，点击「立即扫描新版本」生效`, 'success');
              }}
            >
              <input
                value={pinInput}
                onChange={(e) => setPinInput(e.target.value)}
                placeholder="置顶核心监控仓库（如 oven-sh/bun）"
                className="flex-1 rounded-xl border px-3 py-2 text-xs outline-none"
                style={{
                  borderColor: 'var(--gw-border)',
                  backgroundColor: 'var(--gw-canvas)',
                  color: 'var(--gw-ink-primary)',
                }}
              />
              <button
                type="submit"
                className="inline-flex items-center gap-1 rounded-xl border px-3 py-2 text-xs font-bold"
                style={{ borderColor: 'var(--gw-accent)', color: 'var(--gw-accent)' }}
              >
                <Pin className="h-3.5 w-3.5" />
                置顶追踪
              </button>
            </form>

            <div className="flex flex-wrap items-center gap-3 text-xs">
              <label className="inline-flex cursor-pointer items-center gap-1.5">
                <input
                  type="checkbox"
                  checked={includePrerelease}
                  onChange={(e) => setIncludePrerelease(e.target.checked)}
                />
                包含预发布 (Prerelease)
              </label>
              <label className="inline-flex cursor-pointer items-center gap-1.5">
                <input
                  type="checkbox"
                  checked={showMuted}
                  onChange={(e) => setShowMuted(e.target.checked)}
                />
                显示已静默 ({mutedRadarRepos.length})
              </label>
            </div>
          </div>

          {pinnedRadarRepos.length > 0 && (
            <div className="flex flex-wrap items-center gap-1.5 text-xs">
              <span style={{ color: 'var(--gw-ink-muted)' }}>置顶监控：</span>
              {pinnedRadarRepos.map((id) => (
                <button
                  key={id}
                  type="button"
                  onClick={() => togglePinRadarRepo(id)}
                  className="inline-flex items-center gap-1 rounded-lg px-2 py-0.5 font-mono text-[11px] font-semibold"
                  style={{ backgroundColor: 'var(--gw-accent-soft)', color: 'var(--gw-accent)' }}
                  title="点击取消置顶"
                >
                  📌 {id} ×
                </button>
              ))}
            </div>
          )}

          {/* Release Timeline */}
          <div className="space-y-3">
            {visibleReleases.map((rel) => {
              const key = `${rel.repoId}@${rel.tagName}`;
              const summarizing = Boolean(summarizingMap[key]);
              const isMuted = mutedRadarRepos.includes(rel.repoId.toLowerCase());
              const isPinned = pinnedRadarRepos.some((p) => p.toLowerCase() === rel.repoId.toLowerCase());

              return (
                <article
                  key={key}
                  className="rounded-2xl border p-4 sm:p-5"
                  style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
                >
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-mono text-sm font-extrabold">{rel.repoId}</span>
                        <span
                          className="rounded-lg px-2 py-0.5 font-mono text-xs font-bold"
                          style={{ backgroundColor: 'var(--gw-accent-soft)', color: 'var(--gw-accent)' }}
                        >
                          {rel.tagName}
                        </span>
                        {rel.isPrerelease && (
                          <span
                            className="rounded-md px-1.5 py-0.5 text-[10px] font-bold"
                            style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-warning)' }}
                          >
                            Pre-release
                          </span>
                        )}
                      </div>
                      <div className="mt-1 text-xs" style={{ color: 'var(--gw-ink-muted)' }}>
                        {rel.releaseName} · 发布于 {formatRelativeDate(rel.publishedAt)}
                      </div>
                    </div>

                    <div className="flex items-center gap-1.5">
                      <button
                        type="button"
                        onClick={() => togglePinRadarRepo(rel.repoId)}
                        className="rounded-lg border p-1.5"
                        style={{
                          borderColor: isPinned ? 'var(--gw-accent)' : 'var(--gw-border)',
                          color: isPinned ? 'var(--gw-accent)' : 'var(--gw-ink-muted)',
                        }}
                        title={isPinned ? '取消置顶' : '置顶监控'}
                      >
                        <Pin className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => toggleMuteRadarRepo(rel.repoId)}
                        className="rounded-lg border p-1.5"
                        style={{
                          borderColor: isMuted ? 'var(--gw-danger)' : 'var(--gw-border)',
                          color: isMuted ? 'var(--gw-danger)' : 'var(--gw-ink-muted)',
                        }}
                        title={isMuted ? '取消静默' : '静默该仓库'}
                      >
                        <BellOff className="h-3.5 w-3.5" />
                      </button>
                      <a
                        href={rel.htmlUrl}
                        target="_blank"
                        rel="noreferrer"
                        className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-semibold"
                        style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
                      >
                        <ExternalLink className="h-3.5 w-3.5" />
                        Release
                      </a>
                    </div>
                  </div>

                  {/* AI Release Summary */}
                  {rel.aiSummary ? (
                    <div
                      className="mt-3 grid gap-2.5 rounded-xl border p-3.5 text-xs sm:grid-cols-3"
                      style={{ backgroundColor: 'var(--gw-canvas)', borderColor: 'var(--gw-accent)' }}
                    >
                      <div>
                        <div className="mb-1 font-bold" style={{ color: 'var(--gw-success)' }}>
                          ✨ 新增特性
                        </div>
                        <ul className="space-y-1">
                          {(rel.aiSummary.newFeatures.length > 0 ? rel.aiSummary.newFeatures : ['常规优化']).map(
                            (f, idx) => (
                              <li key={idx}>• {f}</li>
                            ),
                          )}
                        </ul>
                      </div>
                      <div>
                        <div className="mb-1 font-bold" style={{ color: 'var(--gw-danger)' }}>
                          ⚠️ 破坏性变更
                        </div>
                        <ul className="space-y-1">
                          {(rel.aiSummary.breakingChanges.length > 0
                            ? rel.aiSummary.breakingChanges
                            : ['未发现明显破坏性变更']
                          ).map((b, idx) => (
                            <li key={idx}>• {b}</li>
                          ))}
                        </ul>
                      </div>
                      <div>
                        <div className="mb-1 font-bold" style={{ color: 'var(--gw-accent)' }}>
                          💡 升级建议
                        </div>
                        <p className="leading-relaxed">{rel.aiSummary.upgradeAdvice}</p>
                      </div>
                    </div>
                  ) : (
                    <>
                      {rel.body && (
                        <p
                          className="mt-3 line-clamp-3 whitespace-pre-wrap text-xs leading-relaxed"
                          style={{ color: 'var(--gw-ink-secondary)' }}
                        >
                          {rel.body}
                        </p>
                      )}
                      <div className="mt-3">
                        <button
                          type="button"
                          onClick={() => void handleSummarizeRelease(rel)}
                          disabled={summarizing}
                          className="inline-flex items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-bold disabled:opacity-60"
                          style={{
                            borderColor: 'var(--gw-accent)',
                            backgroundColor: 'var(--gw-accent-soft)',
                            color: 'var(--gw-accent)',
                          }}
                        >
                          <Sparkles className="h-3.5 w-3.5" />
                          {summarizing ? 'AI 提炼升级亮点中…' : 'AI 提炼升级亮点'}
                        </button>
                      </div>
                    </>
                  )}
                </article>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}
