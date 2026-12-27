import { useEffect, useState } from 'react';
import {
  Bookmark,
  BookOpen,
  Bot,
  Check,
  ChevronLeft,
  ChevronRight,
  Copy,
  ExternalLink,
  FolderPlus,
  GitFork,
  Scale,
  Sparkles,
  Star,
  StickyNote,
  UserCheck,
  UserPlus,
  X,
  ZoomIn,
} from 'lucide-react';
import type { RepoItem } from '../types/gitwan';
import {
  buildAgentInstallPrompt,
  formatCompactNumber,
  formatRelativeDate,
  languageColor,
  rewriteImageUrl,
} from '../lib/constants';
import { aiComplete } from '../lib/aiClient';
import {createEntry,findCached,listArchive,providerIdentity,saveArchive} from '../lib/aiArchive';
import { fetchOwnerRepos } from '../lib/githubApi';
import { useApp } from '../context/AppContext';
import { GeekPoster } from './GeekPoster';

const briefContext = (repo: RepoItem) => `Repo: ${repo.id}\nLanguage: ${repo.language ?? '未知'}\nTopics: ${repo.topics.join(', ')}\nDescription: ${repo.desc}`;

export function RepoDetailModal() {
  const {
    activeDetailRepo,
    closeRepoDetail,
    openRepoDetail,
    openReadmeReader,
    starredIds,
    toggleStar,
    followedLogins,
    toggleFollow,
    readLaterIds,
    toggleReadLater,
    collections,
    createCollection,
    toggleRepoInCollection,
    notes,
    saveNote,
    settings,
    githubToken,
    getAiRuntimeConfig,
    jumpToTopicSearch,
    showToast,
  } = useApp();

  const [imgIndex, setImgIndex] = useState(0);
  const [lightboxOpen, setLightboxOpen] = useState(false);
  const [copiedPrompt, setCopiedPrompt] = useState(false);
  const [aiBrief, setAiBrief] = useState<string | null>(null);
  const [loadingBrief, setLoadingBrief] = useState(false);
  const [showNoteEditor, setShowNoteEditor] = useState(false);
  const [noteDraft, setNoteDraft] = useState('');
  const [showCollectionPicker, setShowCollectionPicker] = useState(false);
  const [newColName, setNewColName] = useState('');
  const [ownerRepos, setOwnerRepos] = useState<RepoItem[] | null>(null);
  const [loadingOwnerRepos, setLoadingOwnerRepos] = useState(false);

  const repo = activeDetailRepo;

  useEffect(() => {
    if (!repo) return;
    setImgIndex(0);
    setLightboxOpen(false);
    setAiBrief(null);
    setShowNoteEditor(false);
    setShowCollectionPicker(false);
    setOwnerRepos(null);
    setNoteDraft(notes[repo.id]?.content ?? '');
  }, [repo?.id]);

  useEffect(() => {
    if (!repo) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        if (lightboxOpen) setLightboxOpen(false);
        else closeRepoDetail();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [repo, lightboxOpen, closeRepoDetail]);

  useEffect(() => {
    if (!repo) return;
    let live=true;
    const provider=providerIdentity(settings.aiBaseUrl), model=settings.aiModel.trim();
    setAiBrief(null);
    listArchive(repo.id).then(rows=>{
      const cached=findCached(rows,'brief',briefContext(repo),provider,model,'项目 AI 速览');
      if(live && cached)setAiBrief(cached.messages[1].content);
    }).catch(()=>{});
    return ()=>{live=false;};
  },[repo?.id,settings.aiBaseUrl,settings.aiModel]);

  if (!repo) return null;

  const isStarred = starredIds.has(repo.id);
  const isFollowed = followedLogins.has(repo.owner.toLowerCase());
  const isReadLater = readLaterIds.includes(repo.id);
  const existingNote = notes[repo.id]?.content ?? '';
  const images = (repo.images ?? []).map((u) => rewriteImageUrl(u, settings.imageProxyTemplate));
  const avatarUrl = repo.avatarUrl ? rewriteImageUrl(repo.avatarUrl, settings.imageProxyTemplate) : '';

  const handleCopyAgentPrompt = async () => {
    try {
      await navigator.clipboard.writeText(buildAgentInstallPrompt(repo));
      setCopiedPrompt(true);
      showToast('已复制 Agent 安装提示词，可直接粘贴给 AI 编程助手', 'success');
      window.setTimeout(() => setCopiedPrompt(false), 2000);
    } catch {
      showToast('复制失败，请检查浏览器剪贴板权限', 'error');
    }
  };

  const handleAiBrief = async () => {
    if (loadingBrief) return;
    setLoadingBrief(true);
    try {
      const cfg = getAiRuntimeConfig();
      const provider=providerIdentity(cfg.baseUrl), model=cfg.model.trim();
      const context=briefContext(repo);
      const cached=findCached(await listArchive(repo.id),'brief',context,provider,model,'项目 AI 速览');
      if(cached){setAiBrief(cached.messages[1].content);showToast('已恢复历史速览，未调用模型','success');return;}
      let entry=createEntry(repo.id,'brief',context,provider,model,'项目 AI 速览');
      await saveArchive(entry);
      try {
        const res=await aiComplete(cfg,{systemPrompt:'你是开源项目速览专家。用 3 条简洁中文要点介绍核心用途、适用场景与上手门槛，总字数不超过 140 字。',userPrompt:context});
        entry={...entry,updatedAt:Date.now(),status:res.content.trim()?'complete':'failed',tokens:res.tokens,messages:[entry.messages[0],{role:'assistant',content:res.content}]};
        await saveArchive(entry);setAiBrief(res.content);
      }catch(e){await saveArchive({...entry,status:'failed',updatedAt:Date.now()});throw e;}
    } catch {
      showToast('AI 速览生成或本地保存失败，请检查配置','error');
    } finally {setLoadingBrief(false);}
  };

  const handleLoadOwnerRepos = async () => {
    if (ownerRepos) {
      setOwnerRepos(null);
      return;
    }
    setLoadingOwnerRepos(true);
    try {
      const list = await fetchOwnerRepos(repo.owner, githubToken, 12);
      setOwnerRepos(list);
    } catch (err) {
      showToast(err instanceof Error ? err.message : '加载作者仓库失败', 'error');
    } finally {
      setLoadingOwnerRepos(false);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-0 backdrop-blur-sm sm:p-5"
      onClick={closeRepoDetail}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="relative flex h-full w-full max-w-3xl flex-col overflow-hidden sm:max-h-[90vh] sm:rounded-2xl sm:border"
        style={{ backgroundColor: 'var(--gw-card)', borderColor: 'var(--gw-border)' }}
      >
        {/* Top bar */}
        <div
          className="flex items-center justify-between gap-3 border-b px-4 py-3"
          style={{ borderColor: 'var(--gw-border)' }}
        >
          <div className="flex min-w-0 items-center gap-2.5">
            {avatarUrl && (
              <img src={avatarUrl} alt={repo.owner} className="h-7 w-7 rounded-full object-cover" />
            )}
            <div className="min-w-0">
              <div className="truncate font-mono text-xs font-semibold" style={{ color: 'var(--gw-ink-muted)' }}>
                {repo.id}
              </div>
            </div>
          </div>
          <div className="flex items-center gap-1.5">
            <a
              href={repo.htmlUrl}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1.5 text-xs font-semibold transition-colors hover:opacity-85"
              style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
            >
              <ExternalLink className="h-3.5 w-3.5" />
              GitHub
            </a>
            <button
              type="button"
              onClick={closeRepoDetail}
              className="rounded-lg p-1.5 transition-colors hover:opacity-80"
              style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-secondary)' }}
              aria-label="关闭"
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        </div>

        {/* Scrollable body */}
        <div className="flex-1 overflow-y-auto p-4 sm:p-6">
          {/* Multi-image carousel or Geek Poster */}
          <div
            className="relative overflow-hidden rounded-xl border"
            style={{
              aspectRatio: '16 / 9',
              borderColor: 'var(--gw-border)',
              backgroundColor: 'var(--gw-chip-bg)',
            }}
          >
            {images.length > 0 ? (
              <>
                <img
                  src={images[imgIndex]}
                  alt={`${repo.name} preview ${imgIndex + 1}`}
                  onClick={() => setLightboxOpen(true)}
                  className="h-full w-full cursor-zoom-in object-cover"
                />
                <button
                  type="button"
                  onClick={() => setLightboxOpen(true)}
                  className="absolute right-3 bottom-3 inline-flex items-center gap-1 rounded-full bg-black/60 px-2.5 py-1 text-xs font-semibold text-white backdrop-blur-md"
                >
                  <ZoomIn className="h-3.5 w-3.5" />
                  放大预览
                </button>
                {images.length > 1 && (
                  <>
                    <button
                      type="button"
                      onClick={() => setImgIndex((i) => (i - 1 + images.length) % images.length)}
                      className="absolute top-1/2 left-2.5 -translate-y-1/2 rounded-full bg-black/55 p-1.5 text-white backdrop-blur-md hover:bg-black/75"
                    >
                      <ChevronLeft className="h-4 w-4" />
                    </button>
                    <button
                      type="button"
                      onClick={() => setImgIndex((i) => (i + 1) % images.length)}
                      className="absolute top-1/2 right-2.5 -translate-y-1/2 rounded-full bg-black/55 p-1.5 text-white backdrop-blur-md hover:bg-black/75"
                    >
                      <ChevronRight className="h-4 w-4" />
                    </button>
                    <div className="absolute bottom-3 left-1/2 flex -translate-x-1/2 gap-1.5 rounded-full bg-black/50 px-2.5 py-1">
                      {images.map((_, idx) => (
                        <button
                          key={idx}
                          type="button"
                          onClick={() => setImgIndex(idx)}
                          className={`h-1.5 rounded-full transition-all ${
                            idx === imgIndex ? 'w-4 bg-white' : 'w-1.5 bg-white/45'
                          }`}
                        />
                      ))}
                    </div>
                  </>
                )}
              </>
            ) : (
              <GeekPoster repo={repo} />
            )}
          </div>

          {/* Title & Pain Point */}
          <div className="mt-4">
            <h2 className="text-xl font-extrabold leading-snug sm:text-2xl" style={{ color: 'var(--gw-ink-primary)' }}>
              {repo.zhTitle || repo.name}
            </h2>
            {repo.painPoint && repo.painPoint !== repo.zhTitle && (
              <p className="mt-2 text-sm leading-relaxed" style={{ color: 'var(--gw-ink-secondary)' }}>
                {repo.painPoint}
              </p>
            )}
            {repo.desc && repo.desc !== repo.painPoint && (
              <p className="mt-1.5 text-xs leading-relaxed" style={{ color: 'var(--gw-ink-muted)' }}>
                原仓简介：{repo.desc}
              </p>
            )}
          </div>

          {/* Stats pills */}
          <div className="mt-4 flex flex-wrap items-center gap-2 text-xs font-semibold">
            <span
              className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1"
              style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-primary)' }}
            >
              <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-400" />
              {formatCompactNumber(repo.stars)} Stars
              {repo.starsDelta24h > 0 && (
                <span style={{ color: 'var(--gw-success)' }}>+{formatCompactNumber(repo.starsDelta24h)}/日</span>
              )}
            </span>
            {typeof repo.forks === 'number' && repo.forks > 0 && (
              <span
                className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1"
                style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-secondary)' }}
              >
                <GitFork className="h-3.5 w-3.5" />
                {formatCompactNumber(repo.forks)} Forks
              </span>
            )}
            {repo.language && (
              <span
                className="inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1"
                style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-secondary)' }}
              >
                <span
                  className="h-2.5 w-2.5 rounded-full"
                  style={{ backgroundColor: languageColor(repo.language) }}
                />
                {repo.language}
              </span>
            )}
            {repo.license && (
              <span
                className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1"
                style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-secondary)' }}
              >
                <Scale className="h-3.5 w-3.5" />
                {repo.license}
              </span>
            )}
            {repo.pushedAt && (
              <span
                className="rounded-lg px-2.5 py-1"
                style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-ink-muted)' }}
              >
                更新于 {formatRelativeDate(repo.pushedAt)}
              </span>
            )}
          </div>

          {/* Highlights */}
          {repo.highlights && repo.highlights.length > 0 && (
            <div
              className="mt-4 rounded-xl border p-3.5"
              style={{ backgroundColor: 'var(--gw-canvas)', borderColor: 'var(--gw-border)' }}
            >
              <div className="mb-2 text-xs font-bold" style={{ color: 'var(--gw-ink-muted)' }}>
                核心亮点
              </div>
              <ul className="space-y-1.5 text-sm" style={{ color: 'var(--gw-ink-primary)' }}>
                {repo.highlights.map((h, i) => (
                  <li key={i} className="flex items-start gap-2">
                    <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full" style={{ backgroundColor: 'var(--gw-accent)' }} />
                    <span>{h}</span>
                  </li>
                ))}
              </ul>
            </div>
          )}

          {/* Topics */}
          {repo.topics && repo.topics.length > 0 && (
            <div className="mt-4 flex flex-wrap gap-1.5">
              {repo.topics.slice(0, 8).map((t) => (
                <button
                  key={t}
                  type="button"
                  onClick={() => jumpToTopicSearch(t)}
                  className="rounded-lg px-2.5 py-1 text-xs font-semibold transition-opacity hover:opacity-80"
                  style={{ backgroundColor: 'var(--gw-chip-bg)', color: 'var(--gw-accent)' }}
                >
                  #{t}
                </button>
              ))}
            </div>
          )}

          {/* Action Toolbar */}
          <div className="mt-5 grid grid-cols-2 gap-2 sm:grid-cols-4">
            <button
              type="button"
              onClick={() => void toggleStar(repo)}
              className="flex items-center justify-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition-colors"
              style={{
                borderColor: isStarred ? '#F59E0B' : 'var(--gw-border)',
                backgroundColor: isStarred ? 'rgba(245, 158, 11, 0.12)' : 'var(--gw-canvas)',
                color: isStarred ? '#F59E0B' : 'var(--gw-ink-primary)',
              }}
            >
              <Star className={`h-4 w-4 ${isStarred ? 'fill-amber-500' : ''}`} />
              {isStarred ? '已 Star' : 'Star 仓库'}
            </button>

            <button
              type="button"
              onClick={() => toggleReadLater(repo)}
              className="flex items-center justify-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition-colors"
              style={{
                borderColor: isReadLater ? 'var(--gw-accent)' : 'var(--gw-border)',
                backgroundColor: isReadLater ? 'var(--gw-accent-soft)' : 'var(--gw-canvas)',
                color: isReadLater ? 'var(--gw-accent)' : 'var(--gw-ink-primary)',
              }}
            >
              <Bookmark className={`h-4 w-4 ${isReadLater ? 'fill-current' : ''}`} />
              {isReadLater ? '已在稍后读' : '稍后读'}
            </button>

            <button
              type="button"
              onClick={() => setShowCollectionPicker((v) => !v)}
              className="flex items-center justify-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition-colors"
              style={{
                borderColor: 'var(--gw-border)',
                backgroundColor: 'var(--gw-canvas)',
                color: 'var(--gw-ink-primary)',
              }}
            >
              <FolderPlus className="h-4 w-4" />
              收藏夹
            </button>

            <button
              type="button"
              onClick={() => setShowNoteEditor((v) => !v)}
              className="flex items-center justify-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition-colors"
              style={{
                borderColor: existingNote ? 'var(--gw-success)' : 'var(--gw-border)',
                backgroundColor: 'var(--gw-canvas)',
                color: existingNote ? 'var(--gw-success)' : 'var(--gw-ink-primary)',
              }}
            >
              <StickyNote className="h-4 w-4" />
              {existingNote ? '编辑笔记' : '私密笔记'}
            </button>
          </div>

          {/* Author bar */}
          <div
            className="mt-4 flex flex-wrap items-center justify-between gap-2 rounded-xl border p-3"
            style={{ backgroundColor: 'var(--gw-canvas)', borderColor: 'var(--gw-border)' }}
          >
            <div className="flex items-center gap-2.5">
              {avatarUrl && <img src={avatarUrl} alt={repo.owner} className="h-8 w-8 rounded-full" />}
              <div>
                <div className="text-sm font-bold" style={{ color: 'var(--gw-ink-primary)' }}>
                  @{repo.owner}
                </div>
                <div className="text-[11px]" style={{ color: 'var(--gw-ink-muted)' }}>
                  查看作者更多开源作品或同步关注
                </div>
              </div>
            </div>
            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={handleLoadOwnerRepos}
                className="rounded-lg border px-2.5 py-1.5 text-xs font-semibold"
                style={{ borderColor: 'var(--gw-border)', color: 'var(--gw-ink-secondary)' }}
              >
                {loadingOwnerRepos ? '加载中…' : ownerRepos ? '收起仓库' : 'Ta 的仓库'}
              </button>
              <button
                type="button"
                onClick={() => void toggleFollow(repo.owner)}
                className="inline-flex items-center gap-1 rounded-lg px-2.5 py-1.5 text-xs font-semibold"
                style={{
                  backgroundColor: isFollowed ? 'var(--gw-chip-bg)' : 'var(--gw-accent-soft)',
                  color: isFollowed ? 'var(--gw-ink-secondary)' : 'var(--gw-accent)',
                }}
              >
                {isFollowed ? <UserCheck className="h-3.5 w-3.5" /> : <UserPlus className="h-3.5 w-3.5" />}
                {isFollowed ? '已关注' : '关注'}
              </button>
            </div>
          </div>

          {/* Owner repos expansion */}
          {ownerRepos && (
            <div
              className="mt-2.5 max-h-52 space-y-1.5 overflow-y-auto rounded-xl border p-2.5"
              style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
            >
              {ownerRepos.map((item) => (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => openRepoDetail(item)}
                  className="flex w-full items-center justify-between gap-3 rounded-lg px-2.5 py-2 text-left transition-colors hover:opacity-85"
                  style={{ backgroundColor: 'var(--gw-card)' }}
                >
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-xs font-bold" style={{ color: 'var(--gw-ink-primary)' }}>
                      {item.name}
                    </div>
                    <div className="truncate text-[11px]" style={{ color: 'var(--gw-ink-muted)' }}>
                      {item.desc || '暂无简介'}
                    </div>
                  </div>
                  <span className="shrink-0 text-xs font-semibold" style={{ color: 'var(--gw-ink-secondary)' }}>
                    ★ {formatCompactNumber(item.stars)}
                  </span>
                </button>
              ))}
            </div>
          )}

          {/* Collection Picker */}
          {showCollectionPicker && (
            <div
              className="mt-3 rounded-xl border p-3.5"
              style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
            >
              <div className="mb-2 text-xs font-bold" style={{ color: 'var(--gw-ink-primary)' }}>
                加入本地收藏夹（与 GitHub Star 独立存储）
              </div>
              <div className="flex flex-wrap gap-2">
                {collections.map((c) => {
                  const included = c.repoIds.includes(repo.id);
                  return (
                    <button
                      key={c.id}
                      type="button"
                      onClick={() => toggleRepoInCollection(c.id, repo)}
                      className="rounded-lg border px-2.5 py-1 text-xs font-semibold"
                      style={{
                        borderColor: included ? 'var(--gw-accent)' : 'var(--gw-border)',
                        backgroundColor: included ? 'var(--gw-accent-soft)' : 'var(--gw-card)',
                        color: included ? 'var(--gw-accent)' : 'var(--gw-ink-secondary)',
                      }}
                    >
                      {included ? '✓ ' : '+ '}
                      {c.name} ({c.repoIds.length})
                    </button>
                  );
                })}
              </div>
              <form
                className="mt-2.5 flex gap-2"
                onSubmit={(e) => {
                  e.preventDefault();
                  if (!newColName.trim()) return;
                  const created = createCollection(newColName.trim());
                  toggleRepoInCollection(created.id, repo);
                  setNewColName('');
                }}
              >
                <input
                  value={newColName}
                  onChange={(e) => setNewColName(e.target.value)}
                  placeholder="新建分组名（如：周末折腾）"
                  className="flex-1 rounded-lg border px-3 py-1.5 text-xs outline-none"
                  style={{
                    borderColor: 'var(--gw-border)',
                    backgroundColor: 'var(--gw-card)',
                    color: 'var(--gw-ink-primary)',
                  }}
                />
                <button
                  type="submit"
                  className="rounded-lg px-3 py-1.5 text-xs font-bold text-white"
                  style={{ backgroundColor: 'var(--gw-accent)' }}
                >
                  新建并加入
                </button>
              </form>
            </div>
          )}

          {/* Note Editor */}
          {showNoteEditor && (
            <div
              className="mt-3 rounded-xl border p-3.5"
              style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-canvas)' }}
            >
              <div className="mb-2 text-xs font-bold" style={{ color: 'var(--gw-ink-primary)' }}>
                本地私密笔记（仅存于本机浏览器，支持 Markdown）
              </div>
              <textarea
                rows={4}
                value={noteDraft}
                onChange={(e) => setNoteDraft(e.target.value)}
                placeholder="记录使用灵感、部署踩坑或二次改造想法…"
                className="w-full rounded-lg border p-2.5 text-xs outline-none"
                style={{
                  borderColor: 'var(--gw-border)',
                  backgroundColor: 'var(--gw-card)',
                  color: 'var(--gw-ink-primary)',
                }}
              />
              <div className="mt-2 flex justify-end gap-2">
                <button
                  type="button"
                  onClick={() => setShowNoteEditor(false)}
                  className="rounded-lg px-3 py-1.5 text-xs font-semibold"
                  style={{ color: 'var(--gw-ink-muted)' }}
                >
                  取消
                </button>
                <button
                  type="button"
                  onClick={() => {
                    saveNote(repo, noteDraft);
                    setShowNoteEditor(false);
                  }}
                  className="rounded-lg px-3.5 py-1.5 text-xs font-bold text-white"
                  style={{ backgroundColor: 'var(--gw-accent)' }}
                >
                  保存笔记
                </button>
              </div>
            </div>
          )}

          {/* Agent Prompt + AI Quick Brief */}
          <div className="mt-4 grid gap-2.5 sm:grid-cols-2">
            <button
              type="button"
              onClick={handleCopyAgentPrompt}
              className="flex items-center justify-center gap-2 rounded-xl border px-3.5 py-2.5 text-xs font-bold transition-colors hover:opacity-90"
              style={{
                borderColor: 'var(--gw-border)',
                backgroundColor: 'var(--gw-canvas)',
                color: 'var(--gw-ink-primary)',
              }}
            >
              {copiedPrompt ? (
                <Check className="h-4 w-4" style={{ color: 'var(--gw-success)' }} />
              ) : (
                <Bot className="h-4 w-4" style={{ color: 'var(--gw-accent)' }} />
              )}
              <span>{copiedPrompt ? '已复制 Agent 安装提示词' : '复制「Agent 安装提示词」'}</span>
              <Copy className="h-3.5 w-3.5 opacity-60" />
            </button>

            <button
              type="button"
              onClick={handleAiBrief}
              disabled={loadingBrief}
              className="flex items-center justify-center gap-2 rounded-xl border px-3.5 py-2.5 text-xs font-bold transition-colors hover:opacity-90 disabled:opacity-60"
              style={{
                borderColor: 'var(--gw-accent)',
                backgroundColor: 'var(--gw-accent-soft)',
                color: 'var(--gw-accent)',
              }}
            >
              <Sparkles className="h-4 w-4" />
              <span>{loadingBrief ? 'AI 速览生成中…' : 'AI 快速解读（3 点速览）'}</span>
            </button>
          </div>

          {aiBrief && (
            <div
              className="mt-3 whitespace-pre-wrap rounded-xl border p-3.5 text-xs leading-relaxed"
              style={{
                borderColor: 'var(--gw-accent)',
                backgroundColor: 'var(--gw-accent-soft)',
                color: 'var(--gw-ink-primary)',
              }}
            >
              <div className="mb-1 flex items-center gap-1 font-bold" style={{ color: 'var(--gw-accent)' }}>
                <Sparkles className="h-3.5 w-3.5" /> AI 速览
              </div>
              {aiBrief}
            </div>
          )}
        </div>

        {/* Sticky bottom CTA */}
        <div
          className="flex items-center justify-between gap-3 border-t px-4 py-3 sm:px-6"
          style={{ borderColor: 'var(--gw-border)', backgroundColor: 'var(--gw-card)' }}
        >
          <div className="hidden text-xs sm:block" style={{ color: 'var(--gw-ink-muted)' }}>
            自动探测官方中文 README · 支持双主题图与 AI 伴读
          </div>
          <button
            type="button"
            onClick={() => openReadmeReader(repo)}
            className="flex w-full items-center justify-center gap-2 rounded-xl px-5 py-2.5 text-sm font-bold text-white shadow-sm transition-opacity hover:opacity-92 sm:w-auto"
            style={{ backgroundColor: 'var(--gw-accent)' }}
          >
            <BookOpen className="h-4 w-4" />
            沉浸阅读 README
          </button>
        </div>
      </div>

      {/* Lightbox preview */}
      {lightboxOpen && images.length > 0 && (
        <div
          className="fixed inset-0 z-[60] flex items-center justify-center bg-black/90 p-4"
          onClick={() => setLightboxOpen(false)}
        >
          <img
            src={images[imgIndex]}
            alt={repo.name}
            className="max-h-[90vh] max-w-[94vw] rounded-lg object-contain"
          />
          <button
            type="button"
            onClick={() => setLightboxOpen(false)}
            className="absolute top-4 right-4 rounded-full bg-white/15 p-2 text-white hover:bg-white/25"
          >
            <X className="h-5 w-5" />
          </button>
        </div>
      )}
    </div>
  );
}
