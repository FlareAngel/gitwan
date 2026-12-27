import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import type {
  ActiveTab,
  AppSettings,
  CustomChannelRule,
  GitHubRateLimit,
  GitHubUserProfile,
  InterestEvidence,
  LocalCollection,
  OfflineReadmeCache,
  ReleaseRadarItem,
  RepoItem,
  ThemeKind,
} from '../types/gitwan';
import type { AiRuntimeConfig } from '../lib/aiClient';
import { AI_PROVIDER_PRESETS } from '../lib/constants';
import {
  fetchCurrentUser,
  fetchMyFollowingLogins,
  fetchMyStarredRepos,
  setGitHubFollow,
  setGitHubRateLimitListener,
  setGitHubStar,
} from '../lib/githubApi';
import { recordRepoInterest } from '../lib/interestEngine';
import { storage } from '../lib/storage';

export interface ToastItem {
  id: number;
  message: string;
  tone: 'info' | 'success' | 'error';
}

interface AppContextValue {
  activeTab: ActiveTab;
  setActiveTab: (tab: ActiveTab) => void;
  settings: AppSettings;
  updateSettings: (patch: Partial<AppSettings>) => void;
  setTheme: (theme: ThemeKind) => void;
  githubToken: string;
  githubUser: GitHubUserProfile | null;
  githubScopes: string[];
  rateLimit: GitHubRateLimit | null;
  loginWithPat: (token: string) => Promise<void>;
  logoutGitHub: () => void;
  aiApiKey: string;
  saveAiApiKey: (key: string) => void;
  getAiRuntimeConfig: () => AiRuntimeConfig;

  repoCache: Record<string, RepoItem>;
  cacheRepos: (repos: RepoItem[]) => void;

  starredIds: Set<string>;
  toggleStar: (repo: RepoItem) => Promise<void>;
  followedLogins: Set<string>;
  toggleFollow: (login: string) => Promise<void>;
  readLaterIds: string[];
  toggleReadLater: (repo: RepoItem) => void;
  collections: LocalCollection[];
  createCollection: (name: string) => LocalCollection;
  deleteCollection: (id: string) => void;
  toggleRepoInCollection: (collectionId: string, repo: RepoItem) => void;
  notes: Record<string, { content: string; updatedAt: number }>;
  saveNote: (repo: RepoItem, content: string) => void;

  customChannels: CustomChannelRule[];
  addCustomChannel: (rule: Omit<CustomChannelRule, 'id' | 'createdAt'>) => CustomChannelRule;
  removeCustomChannel: (id: string) => void;
  toggleStackSubscription: (stackId: string) => void;

  interestEvidences: InterestEvidence[];
  trackInterest: (repo: RepoItem, strength: number) => void;
  toggleInterestBlock: (key: string) => void;
  clearInterestProfile: () => void;

  pinnedRadarRepos: string[];
  mutedRadarRepos: string[];
  togglePinRadarRepo: (repoId: string) => void;
  toggleMuteRadarRepo: (repoId: string) => void;
  cachedReleases: ReleaseRadarItem[];
  setCachedReleases: (items: ReleaseRadarItem[]) => void;

  offlineReadmes: Record<string, OfflineReadmeCache>;
  saveOfflineReadme: (entry: OfflineReadmeCache) => void;

  activeDetailRepo: RepoItem | null;
  openRepoDetail: (repo: RepoItem) => void;
  closeRepoDetail: () => void;

  activeReaderRepo: RepoItem | null;
  openReadmeReader: (repo: RepoItem) => void;
  closeReadmeReader: () => void;

  pendingTopicSearch: string | null;
  jumpToTopicSearch: (topic: string) => void;
  consumePendingTopicSearch: () => string | null;

  toasts: ToastItem[];
  showToast: (message: string, tone?: 'info' | 'success' | 'error') => void;
}

const AppContext = createContext<AppContextValue | null>(null);

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [activeTab, setActiveTabState] = useState<ActiveTab>(() => {
    const hash = window.location.hash.replace(/^#\/?/, '').split('?')[0];
    if (hash === 'daily' || hash === 'subscribe' || hash === 'profile') return hash;
    return 'discover';
  });

  const [settings, setSettings] = useState<AppSettings>(() => storage.getSettings());
  const [githubToken, setGithubToken] = useState<string>(() => storage.getGitHubToken());
  const [githubUser, setGithubUser] = useState<GitHubUserProfile | null>(null);
  const [githubScopes, setGithubScopes] = useState<string[]>([]);
  const [rateLimit, setRateLimit] = useState<GitHubRateLimit | null>(null);
  const [aiApiKey, setAiApiKey] = useState<string>(() => storage.getAiApiKey());

  const [repoCache, setRepoCache] = useState<Record<string, RepoItem>>(() => storage.getRepoCache());
  const [starredList, setStarredList] = useState<string[]>(() => storage.getStarredIds());
  const [followedList, setFollowedList] = useState<string[]>(() => storage.getFollowedLogins());
  const [readLaterIds, setReadLaterIds] = useState<string[]>(() => storage.getReadLaterIds());
  const [collections, setCollections] = useState<LocalCollection[]>(() => storage.getCollections());
  const [notes, setNotes] = useState<Record<string, { content: string; updatedAt: number }>>(() =>
    storage.getNotes(),
  );
  const [customChannels, setCustomChannels] = useState<CustomChannelRule[]>(() =>
    storage.getCustomChannels(),
  );
  const [interestEvidences, setInterestEvidences] = useState<InterestEvidence[]>(() =>
    storage.getInterestEvidences(),
  );
  const [pinnedRadarRepos, setPinnedRadarRepos] = useState<string[]>(() =>
    storage.getPinnedRadarRepos(),
  );
  const [mutedRadarRepos, setMutedRadarRepos] = useState<string[]>(() =>
    storage.getMutedRadarRepos(),
  );
  const [cachedReleases, setCachedReleasesState] = useState<ReleaseRadarItem[]>(() =>
    storage.getCachedReleases(),
  );
  const [offlineReadmes, setOfflineReadmes] = useState<Record<string, OfflineReadmeCache>>(() =>
    storage.getOfflineReadmes(),
  );

  const [activeDetailRepo, setActiveDetailRepo] = useState<RepoItem | null>(null);
  const [activeReaderRepo, setActiveReaderRepo] = useState<RepoItem | null>(null);
  const [pendingTopicSearch, setPendingTopicSearch] = useState<string | null>(null);
  const [toasts, setToasts] = useState<ToastItem[]>([]);

  const showToast = useCallback((message: string, tone: 'info' | 'success' | 'error' = 'info') => {
    const id = Date.now() + Math.random();
    setToasts((prev) => [...prev.slice(-3), { id, message, tone }]);
    window.setTimeout(() => {
      setToasts((prev) => prev.filter((t) => t.id !== id));
    }, 3200);
  }, []);

  // Apply theme to <html data-theme="...">
  useEffect(() => {
    document.documentElement.setAttribute('data-theme', settings.theme);
    const meta = document.querySelector('meta[name="theme-color"]');
    if (meta) {
      meta.setAttribute(
        'content',
        settings.theme === 'dark' ? '#0D1117' : settings.theme === 'sepia' ? '#F5EFE6' : '#F6F7F9',
      );
    }
  }, [settings.theme]);

  // Listen to GitHub rate limit headers
  useEffect(() => {
    setGitHubRateLimitListener((limit) => setRateLimit(limit));
    return () => setGitHubRateLimitListener(null);
  }, []);

  // Lock background page scrolling while detail modal or fullscreen README reader is open
  // so the browser does not render a redundant outer scrollbar next to the modal scrollbar.
  useEffect(() => {
    const hasModal = Boolean(activeDetailRepo || activeReaderRepo);
    if (!hasModal) return;
    const prevHtmlOverflow = document.documentElement.style.overflow;
    const prevBodyOverflow = document.body.style.overflow;
    document.documentElement.style.overflow = 'hidden';
    document.body.style.overflow = 'hidden';
    return () => {
      document.documentElement.style.overflow = prevHtmlOverflow;
      document.body.style.overflow = prevBodyOverflow;
    };
  }, [activeDetailRepo, activeReaderRepo]);

  // Sync URL hash with active tab
  const setActiveTab = useCallback((tab: ActiveTab) => {
    setActiveTabState(tab);
    const nextHash = `#/${tab}`;
    if (window.location.hash !== nextHash) {
      window.history.replaceState(null, '', nextHash);
    }
  }, []);

  useEffect(() => {
    const onHashChange = () => {
      const hash = window.location.hash.replace(/^#\/?/, '').split('?')[0];
      if (hash === 'discover' || hash === 'daily' || hash === 'subscribe' || hash === 'profile') {
        setActiveTabState(hash);
      }
    };
    window.addEventListener('hashchange', onHashChange);
    return () => window.removeEventListener('hashchange', onHashChange);
  }, []);

  const cacheRepos = useCallback((repos: RepoItem[]) => {
    if (repos.length === 0) return;
    setRepoCache((prev) => {
      const merged = storage.upsertRepos(repos);
      return { ...prev, ...merged };
    });
  }, []);

  // Auto-restore GitHub session when PAT exists
  useEffect(() => {
    if (!githubToken) {
      setGithubUser(null);
      setGithubScopes([]);
      return;
    }
    let cancelled = false;
    fetchCurrentUser(githubToken)
      .then(({ user, scopes }) => {
        if (!cancelled) {
          setGithubUser(user);
          setGithubScopes(scopes);
        }
      })
      .catch(() => {
        if (!cancelled) setGithubUser(null);
      });
    return () => {
      cancelled = true;
    };
  }, [githubToken]);

  const updateSettings = useCallback((patch: Partial<AppSettings>) => {
    setSettings((prev) => {
      const next = { ...prev, ...patch };
      storage.saveSettings(next);
      return next;
    });
  }, []);

  const setTheme = useCallback(
    (theme: ThemeKind) => updateSettings({ theme }),
    [updateSettings],
  );

  const loginWithPat = useCallback(
    async (rawToken: string) => {
      const token = rawToken.trim();
      const { user, scopes } = await fetchCurrentUser(token);
      storage.setGitHubToken(token);
      setGithubToken(token);
      setGithubUser(user);
      setGithubScopes(scopes);

      // Sync recent Stars and Following from GitHub
      try {
        const [starredRepos, following] = await Promise.all([
          fetchMyStarredRepos(token, 60),
          fetchMyFollowingLogins(token, 100),
        ]);
        cacheRepos(starredRepos);
        const mergedStars = Array.from(new Set([...starredRepos.map((r) => r.id), ...storage.getStarredIds()]));
        storage.saveStarredIds(mergedStars);
        setStarredList(mergedStars);
        storage.saveFollowedLogins(following);
        setFollowedList(following);
      } catch {
        // Non-fatal sync error
      }
      showToast(`已登录 GitHub：@${user.login}`, 'success');
    },
    [cacheRepos, showToast],
  );

  const logoutGitHub = useCallback(() => {
    storage.setGitHubToken('');
    setGithubToken('');
    setGithubUser(null);
    setGithubScopes([]);
    showToast('已退出 GitHub 登录（本地收藏与笔记已保留）', 'info');
  }, [showToast]);

  const saveAiApiKey = useCallback((key: string) => {
    storage.setAiApiKey(key);
    setAiApiKey(key.trim());
  }, []);

  const getAiRuntimeConfig = useCallback((): AiRuntimeConfig => {
    const preset = AI_PROVIDER_PRESETS.find((p) => p.id === settings.aiPresetId);
    const today = new Date().toISOString().slice(0, 10);
    const usedToday = settings.aiTokenDate === today ? settings.aiTokensUsedToday : 0;
    return {
      baseUrl: settings.aiBaseUrl,
      model: settings.aiModel,
      apiKey: aiApiKey,
      requiresKey: preset ? preset.requiresKey : true,
      usedTokens: usedToday,
      dailyBudget: settings.aiDailyTokenBudget,
      onTokensUsed: (delta: number) => {
        setSettings((prev) => {
          const curToday = new Date().toISOString().slice(0, 10);
          const base = prev.aiTokenDate === curToday ? prev.aiTokensUsedToday : 0;
          const next = { ...prev, aiTokenDate: curToday, aiTokensUsedToday: base + delta };
          storage.saveSettings(next);
          return next;
        });
      },
    };
  }, [settings, aiApiKey]);

  const trackInterest = useCallback(
    (repo: RepoItem, strength: number) => {
      if (settings.privacyDisableInterestTracking) return;
      setInterestEvidences((prev) => {
        const next = recordRepoInterest(prev, repo, strength);
        storage.saveInterestEvidences(next);
        return next;
      });
    },
    [settings.privacyDisableInterestTracking],
  );

  const starredIds = useMemo(() => new Set(starredList), [starredList]);
  const followedLogins = useMemo(() => new Set(followedList), [followedList]);

  const toggleStar = useCallback(
    async (repo: RepoItem) => {
      const willStar = !starredIds.has(repo.id);
      cacheRepos([repo]);
      const next = willStar
        ? [repo.id, ...starredList.filter((id) => id !== repo.id)]
        : starredList.filter((id) => id !== repo.id);
      setStarredList(next);
      storage.saveStarredIds(next);
      if (willStar) trackInterest(repo, 3.0);

      if (githubToken) {
        try {
          await setGitHubStar(repo.id, willStar, githubToken);
          showToast(willStar ? `已在 GitHub Star ${repo.id}` : `已取消 Star ${repo.id}`, 'success');
        } catch (err) {
          showToast(err instanceof Error ? err.message : 'GitHub Star 同步失败', 'error');
        }
      } else {
        showToast(willStar ? `已本地标星 ${repo.name}（登录 PAT 可同步 GitHub）` : `已取消标星 ${repo.name}`, 'info');
      }
    },
    [starredIds, starredList, githubToken, cacheRepos, trackInterest, showToast],
  );

  const toggleFollow = useCallback(
    async (login: string) => {
      const lower = login.toLowerCase();
      const willFollow = !followedLogins.has(lower);
      const next = willFollow
        ? [lower, ...followedList.filter((l) => l !== lower)]
        : followedList.filter((l) => l !== lower);
      setFollowedList(next);
      storage.saveFollowedLogins(next);

      if (githubToken) {
        try {
          await setGitHubFollow(login, willFollow, githubToken);
          showToast(willFollow ? `已关注 @${login}` : `已取消关注 @${login}`, 'success');
        } catch (err) {
          showToast(err instanceof Error ? err.message : 'GitHub Follow 同步失败', 'error');
        }
      } else {
        showToast(willFollow ? `已本地关注 @${login}` : `已取消关注 @${login}`, 'info');
      }
    },
    [followedLogins, followedList, githubToken, showToast],
  );

  const toggleReadLater = useCallback(
    (repo: RepoItem) => {
      cacheRepos([repo]);
      const exists = readLaterIds.includes(repo.id);
      const next = exists
        ? readLaterIds.filter((id) => id !== repo.id)
        : [repo.id, ...readLaterIds];
      setReadLaterIds(next);
      storage.saveReadLaterIds(next);
      if (!exists) trackInterest(repo, 2.5);
      showToast(exists ? `已从稍后读移除 ${repo.name}` : `已加入稍后读：${repo.name}`, 'info');
    },
    [readLaterIds, cacheRepos, trackInterest, showToast],
  );

  const createCollection = useCallback(
    (name: string): LocalCollection => {
      const col: LocalCollection = {
        id: `col_${Date.now()}`,
        name: name.trim(),
        repoIds: [],
        createdAt: new Date().toISOString(),
      };
      setCollections((prev) => {
        const next = [col, ...prev];
        storage.saveCollections(next);
        return next;
      });
      return col;
    },
    [],
  );

  const deleteCollection = useCallback((id: string) => {
    setCollections((prev) => {
      const next = prev.filter((c) => c.id !== id);
      storage.saveCollections(next);
      return next;
    });
  }, []);

  const toggleRepoInCollection = useCallback(
    (collectionId: string, repo: RepoItem) => {
      cacheRepos([repo]);
      setCollections((prev) => {
        const next = prev.map((c) => {
          if (c.id !== collectionId) return c;
          const exists = c.repoIds.includes(repo.id);
          return {
            ...c,
            repoIds: exists ? c.repoIds.filter((id) => id !== repo.id) : [repo.id, ...c.repoIds],
          };
        });
        storage.saveCollections(next);
        return next;
      });
    },
    [cacheRepos],
  );

  const saveNote = useCallback(
    (repo: RepoItem, content: string) => {
      cacheRepos([repo]);
      setNotes((prev) => {
        const next = { ...prev };
        if (!content.trim()) {
          delete next[repo.id];
        } else {
          next[repo.id] = { content, updatedAt: Date.now() };
        }
        storage.saveNotes(next);
        return next;
      });
      showToast('本地私密笔记已保存', 'success');
    },
    [cacheRepos, showToast],
  );

  const addCustomChannel = useCallback(
    (rule: Omit<CustomChannelRule, 'id' | 'createdAt'>): CustomChannelRule => {
      const item: CustomChannelRule = {
        ...rule,
        id: `ch_${Date.now()}`,
        createdAt: new Date().toISOString(),
      };
      setCustomChannels((prev) => {
        const next = [item, ...prev];
        storage.saveCustomChannels(next);
        return next;
      });
      showToast(`已创建频道「${item.name}」`, 'success');
      return item;
    },
    [showToast],
  );

  const removeCustomChannel = useCallback((id: string) => {
    setCustomChannels((prev) => {
      const next = prev.filter((c) => c.id !== id);
      storage.saveCustomChannels(next);
      return next;
    });
  }, []);

  const toggleStackSubscription = useCallback(
    (stackId: string) => {
      const cur = settings.subscribedStacks;
      const exists = cur.includes(stackId);
      const next = exists ? cur.filter((s) => s !== stackId) : [...cur, stackId];
      updateSettings({ subscribedStacks: next });
    },
    [settings.subscribedStacks, updateSettings],
  );

  const toggleInterestBlock = useCallback((key: string) => {
    setInterestEvidences((prev) => {
      const next = prev.map((e) => (e.key === key ? { ...e, blocked: !e.blocked } : e));
      storage.saveInterestEvidences(next);
      return next;
    });
  }, []);

  const clearInterestProfile = useCallback(() => {
    setInterestEvidences([]);
    storage.saveInterestEvidences([]);
    showToast('已彻底清空本地兴趣画像', 'info');
  }, [showToast]);

  const togglePinRadarRepo = useCallback((repoId: string) => {
    setPinnedRadarRepos((prev) => {
      const exists = prev.some((id) => id.toLowerCase() === repoId.toLowerCase());
      const next = exists
        ? prev.filter((id) => id.toLowerCase() !== repoId.toLowerCase())
        : [repoId, ...prev];
      storage.savePinnedRadarRepos(next);
      return next;
    });
  }, []);

  const toggleMuteRadarRepo = useCallback((repoId: string) => {
    const lower = repoId.toLowerCase();
    setMutedRadarRepos((prev) => {
      const exists = prev.includes(lower);
      const next = exists ? prev.filter((id) => id !== lower) : [lower, ...prev];
      storage.saveMutedRadarRepos(next);
      return next;
    });
  }, []);

  const setCachedReleases = useCallback((items: ReleaseRadarItem[]) => {
    setCachedReleasesState(items);
    storage.saveCachedReleases(items);
  }, []);

  const saveOfflineReadme = useCallback((entry: OfflineReadmeCache) => {
    storage.saveOfflineReadme(entry);
    setOfflineReadmes(storage.getOfflineReadmes());
  }, []);

  const openRepoDetail = useCallback(
    (repo: RepoItem) => {
      cacheRepos([repo]);
      trackInterest(repo, 1.0);
      setActiveDetailRepo(repo);
    },
    [cacheRepos, trackInterest],
  );

  const closeRepoDetail = useCallback(() => setActiveDetailRepo(null), []);

  const openReadmeReader = useCallback(
    (repo: RepoItem) => {
      cacheRepos([repo]);
      trackInterest(repo, 2.5);
      setActiveReaderRepo(repo);
    },
    [cacheRepos, trackInterest],
  );

  const closeReadmeReader = useCallback(() => setActiveReaderRepo(null), []);

  const jumpToTopicSearch = useCallback(
    (topic: string) => {
      setActiveDetailRepo(null);
      setActiveReaderRepo(null);
      setPendingTopicSearch(topic);
      setActiveTab('discover');
    },
    [setActiveTab],
  );

  const consumePendingTopicSearch = useCallback(() => {
    const val = pendingTopicSearch;
    setPendingTopicSearch(null);
    return val;
  }, [pendingTopicSearch]);

  const value: AppContextValue = {
    activeTab,
    setActiveTab,
    settings,
    updateSettings,
    setTheme,
    githubToken,
    githubUser,
    githubScopes,
    rateLimit,
    loginWithPat,
    logoutGitHub,
    aiApiKey,
    saveAiApiKey,
    getAiRuntimeConfig,
    repoCache,
    cacheRepos,
    starredIds,
    toggleStar,
    followedLogins,
    toggleFollow,
    readLaterIds,
    toggleReadLater,
    collections,
    createCollection,
    deleteCollection,
    toggleRepoInCollection,
    notes,
    saveNote,
    customChannels,
    addCustomChannel,
    removeCustomChannel,
    toggleStackSubscription,
    interestEvidences,
    trackInterest,
    toggleInterestBlock,
    clearInterestProfile,
    pinnedRadarRepos,
    mutedRadarRepos,
    togglePinRadarRepo,
    toggleMuteRadarRepo,
    cachedReleases,
    setCachedReleases,
    offlineReadmes,
    saveOfflineReadme,
    activeDetailRepo,
    openRepoDetail,
    closeRepoDetail,
    activeReaderRepo,
    openReadmeReader,
    closeReadmeReader,
    pendingTopicSearch,
    jumpToTopicSearch,
    consumePendingTopicSearch,
    toasts,
    showToast,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
}

export function useApp(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
}
