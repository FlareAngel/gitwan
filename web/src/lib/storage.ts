import type {
  AppSettings,
  CustomChannelRule,
  InterestEvidence,
  LocalCollection,
  OfflineReadmeCache,
  ReleaseRadarItem,
  RepoItem,
} from '../types/gitwan';
import { DEFAULT_SETTINGS } from './constants';

const PREFIX = 'gitwan_web_v1_';

function readJson<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(PREFIX + key);
    if (!raw) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

function writeJson(key: string, value: unknown): void {
  try {
    localStorage.setItem(PREFIX + key, JSON.stringify(value));
  } catch {
    // Ignore storage quota errors gracefully
  }
}

export const storage = {
  getSettings(): AppSettings {
    const saved = readJson<Partial<AppSettings>>('settings', {});
    const today = new Date().toISOString().slice(0, 10);
    const merged: AppSettings = { ...DEFAULT_SETTINGS, ...saved };
    if (merged.aiTokenDate !== today) {
      merged.aiTokenDate = today;
      merged.aiTokensUsedToday = 0;
    }
    return merged;
  },
  saveSettings(settings: AppSettings): void {
    writeJson('settings', settings);
  },

  getGitHubToken(): string {
    return localStorage.getItem(PREFIX + 'github_token') ?? '';
  },
  setGitHubToken(token: string): void {
    const clean = token.trim();
    if (!clean) {
      localStorage.removeItem(PREFIX + 'github_token');
    } else {
      localStorage.setItem(PREFIX + 'github_token', clean);
    }
  },

  getAiApiKey(): string {
    return localStorage.getItem(PREFIX + 'ai_api_key') ?? '';
  },
  setAiApiKey(key: string): void {
    const clean = key.trim();
    if (!clean) {
      localStorage.removeItem(PREFIX + 'ai_api_key');
    } else {
      localStorage.setItem(PREFIX + 'ai_api_key', clean);
    }
  },

  getRepoCache(): Record<string, RepoItem> {
    return readJson<Record<string, RepoItem>>('repo_cache', {});
  },
  upsertRepos(repos: RepoItem[]): Record<string, RepoItem> {
    const map = this.getRepoCache();
    for (const r of repos) {
      map[r.id.toLowerCase()] = r;
    }
    // Keep cache bounded to ~400 repos to avoid blowing localStorage quota
    const entries = Object.entries(map);
    if (entries.length > 400) {
      const trimmed = Object.fromEntries(entries.slice(entries.length - 400));
      writeJson('repo_cache', trimmed);
      return trimmed;
    }
    writeJson('repo_cache', map);
    return map;
  },

  getStarredIds(): string[] {
    return readJson<string[]>('starred_ids', []);
  },
  saveStarredIds(ids: string[]): void {
    writeJson('starred_ids', Array.from(new Set(ids)));
  },

  getFollowedLogins(): string[] {
    return readJson<string[]>('followed_logins', []);
  },
  saveFollowedLogins(logins: string[]): void {
    writeJson('followed_logins', Array.from(new Set(logins.map((l) => l.toLowerCase()))));
  },

  getReadLaterIds(): string[] {
    return readJson<string[]>('read_later_ids', []);
  },
  saveReadLaterIds(ids: string[]): void {
    writeJson('read_later_ids', Array.from(new Set(ids)));
  },

  getCollections(): LocalCollection[] {
    return readJson<LocalCollection[]>('collections', []);
  },
  saveCollections(cols: LocalCollection[]): void {
    writeJson('collections', cols);
  },

  getNotes(): Record<string, { content: string; updatedAt: number }> {
    return readJson<Record<string, { content: string; updatedAt: number }>>('notes', {});
  },
  saveNotes(notes: Record<string, { content: string; updatedAt: number }>): void {
    writeJson('notes', notes);
  },

  getCustomChannels(): CustomChannelRule[] {
    return readJson<CustomChannelRule[]>('custom_channels', []);
  },
  saveCustomChannels(channels: CustomChannelRule[]): void {
    writeJson('custom_channels', channels);
  },

  getInterestEvidences(): InterestEvidence[] {
    return readJson<InterestEvidence[]>('interest_evidences', []);
  },
  saveInterestEvidences(evidences: InterestEvidence[]): void {
    writeJson('interest_evidences', evidences);
  },

  getPinnedRadarRepos(): string[] {
    return readJson<string[]>('radar_pinned', []);
  },
  savePinnedRadarRepos(ids: string[]): void {
    writeJson('radar_pinned', Array.from(new Set(ids)));
  },

  getMutedRadarRepos(): string[] {
    return readJson<string[]>('radar_muted', []);
  },
  saveMutedRadarRepos(ids: string[]): void {
    writeJson('radar_muted', Array.from(new Set(ids.map((i) => i.toLowerCase()))));
  },

  getCachedReleases(): ReleaseRadarItem[] {
    return readJson<ReleaseRadarItem[]>('radar_releases', []);
  },
  saveCachedReleases(items: ReleaseRadarItem[]): void {
    writeJson('radar_releases', items);
  },

  getOfflineReadmes(): Record<string, OfflineReadmeCache> {
    return readJson<Record<string, OfflineReadmeCache>>('offline_readmes', {});
  },
  saveOfflineReadme(entry: OfflineReadmeCache): void {
    const map = this.getOfflineReadmes();
    map[entry.repoId.toLowerCase()] = entry;
    // Keep latest 25 cached READMEs to respect browser 5MB quota
    const entries = Object.values(map).sort((a, b) => b.cachedAt - a.cachedAt).slice(0, 25);
    const next: Record<string, OfflineReadmeCache> = {};
    for (const item of entries) {
      next[item.repoId.toLowerCase()] = item;
    }
    writeJson('offline_readmes', next);
  },
};
