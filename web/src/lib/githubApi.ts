import type {
  CustomChannelRule,
  GitHubRateLimit,
  GitHubUserProfile,
  ReleaseRadarItem,
  RepoItem,
} from '../types/gitwan';
import { detectChineseReadmePath } from './readmePreprocessor';

export interface ReadmeFetchBundle {
  originalMarkdown: string;
  chineseMarkdown?: string;
  chineseFilePath?: string;
}

type RateLimitListener = (limit: GitHubRateLimit) => void;

let rateLimitListener: RateLimitListener | null = null;

export function setGitHubRateLimitListener(listener: RateLimitListener | null): void {
  rateLimitListener = listener;
}

function captureRateLimit(headers: Headers): void {
  const limit = Number(headers.get('x-ratelimit-limit'));
  const remaining = Number(headers.get('x-ratelimit-remaining'));
  const reset = Number(headers.get('x-ratelimit-reset'));
  if (Number.isFinite(limit) && Number.isFinite(remaining) && limit > 0) {
    rateLimitListener?.({
      limit,
      remaining,
      resetAt: Number.isFinite(reset) && reset > 0 ? reset * 1000 : undefined,
    });
  }
}

function buildAuthHeaders(token?: string, accept = 'application/vnd.github+json'): Record<string, string> {
  const headers: Record<string, string> = {
    Accept: accept,
    'X-GitHub-Api-Version': '2022-11-28',
  };
  const clean = (token ?? '').trim();
  if (clean) {
    headers.Authorization = `Bearer ${clean}`;
  }
  return headers;
}

interface RawGitHubRepo {
  full_name?: string;
  name?: string;
  owner?: { login?: string; avatar_url?: string };
  default_branch?: string;
  stargazers_count?: number;
  forks_count?: number;
  language?: string | null;
  license?: { spdx_id?: string; name?: string } | null;
  topics?: string[];
  description?: string | null;
  html_url?: string;
  created_at?: string;
  updated_at?: string;
  pushed_at?: string;
}

export function mapGitHubApiRepo(raw: RawGitHubRepo, isRealtimeSearch = true): RepoItem {
  const owner = raw.owner?.login ?? 'unknown';
  const name = raw.name ?? 'repo';
  const id = raw.full_name ?? `${owner}/${name}`;
  const desc = (raw.description ?? '').trim();
  const license = raw.license?.spdx_id && raw.license.spdx_id !== 'NOASSERTION'
    ? raw.license.spdx_id
    : raw.license?.name ?? null;

  return {
    id,
    name,
    owner,
    avatarUrl: raw.owner?.avatar_url ?? '',
    defaultBranch: raw.default_branch ?? 'main',
    stars: raw.stargazers_count ?? 0,
    starsDelta24h: 0,
    forks: raw.forks_count ?? 0,
    language: raw.language ?? null,
    license,
    topics: Array.isArray(raw.topics) ? raw.topics : [],
    category: 'search',
    zhTitle: desc || id,
    painPoint: desc,
    highlights: [],
    desc,
    images: [],
    coverType: 'poster',
    aspectHint: 1.16,
    htmlUrl: raw.html_url ?? `https://github.com/${id}`,
    createdAt: raw.created_at,
    updatedAt: raw.updated_at,
    pushedAt: raw.pushed_at,
    aiEnriched: false,
    isRealtimeSearch,
  };
}

export function buildCustomChannelQuery(rule: CustomChannelRule): string {
  const parts: string[] = [];
  if (rule.query.trim()) parts.push(rule.query.trim());
  if (rule.lang && rule.lang.trim()) parts.push(`language:${rule.lang.trim()}`);
  if (rule.minStars > 0) parts.push(`stars:>=${rule.minStars}`);
  if (rule.days > 0) {
    const since = new Date(Date.now() - rule.days * 86400_000).toISOString().slice(0, 10);
    parts.push(`pushed:>=${since}`);
  }
  return parts.join(' ').trim() || 'stars:>100';
}

export async function fetchCurrentUser(token: string): Promise<{ user: GitHubUserProfile; scopes: string[] }> {
  const res = await fetch('https://api.github.com/user', {
    headers: buildAuthHeaders(token),
  });
  captureRateLimit(res.headers);
  if (!res.ok) {
    throw new Error(`GitHub 鉴权失败 (HTTP ${res.status})，请检查 PAT 是否有效`);
  }
  const d = await res.json();
  const scopes = (res.headers.get('x-oauth-scopes') ?? '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  return {
    user: {
      login: d.login,
      name: d.name ?? null,
      avatarUrl: d.avatar_url ?? '',
      bio: d.bio ?? null,
      publicRepos: d.public_repos ?? 0,
      followers: d.followers ?? 0,
      following: d.following ?? 0,
      htmlUrl: d.html_url ?? `https://github.com/${d.login}`,
    },
    scopes,
  };
}

export async function searchRepositories(
  query: string,
  options: { token?: string; sort?: 'stars' | 'updated' | 'best-match'; perPage?: number; page?: number } = {},
): Promise<RepoItem[]> {
  const params = new URLSearchParams({
    q: query,
    per_page: String(options.perPage ?? 24),
    page: String(options.page ?? 1),
  });
  if (options.sort && options.sort !== 'best-match') {
    params.set('sort', options.sort);
    params.set('order', 'desc');
  }
  const res = await fetch(`https://api.github.com/search/repositories?${params.toString()}`, {
    headers: buildAuthHeaders(options.token),
  });
  captureRateLimit(res.headers);
  if (!res.ok) {
    if (res.status === 403) {
      throw new Error('GitHub 搜索配额受限（未登录每分钟限 10 次），可在「我的」配置 PAT 提升配额');
    }
    throw new Error(`GitHub 搜索失败 (HTTP ${res.status})`);
  }
  const data = await res.json();
  return ((data.items as RawGitHubRepo[]) ?? []).map((item) => mapGitHubApiRepo(item, true));
}

export async function fetchRepoDetail(repoId: string, token?: string): Promise<RepoItem> {
  const res = await fetch(`https://api.github.com/repos/${repoId}`, {
    headers: buildAuthHeaders(token),
  });
  captureRateLimit(res.headers);
  if (!res.ok) throw new Error(`获取仓库信息失败 (HTTP ${res.status})`);
  return mapGitHubApiRepo((await res.json()) as RawGitHubRepo, false);
}

export async function fetchOwnerRepos(login: string, token?: string, perPage = 16): Promise<RepoItem[]> {
  const res = await fetch(
    `https://api.github.com/users/${encodeURIComponent(login)}/repos?sort=updated&per_page=${perPage}`,
    { headers: buildAuthHeaders(token) },
  );
  captureRateLimit(res.headers);
  if (!res.ok) throw new Error(`加载 @${login} 仓库失败 (HTTP ${res.status})`);
  const items = (await res.json()) as RawGitHubRepo[];
  return items.map((r) => mapGitHubApiRepo(r, false));
}

export async function fetchMyStarredRepos(token: string, perPage = 60): Promise<RepoItem[]> {
  const res = await fetch(
    `https://api.github.com/user/starred?sort=created&direction=desc&per_page=${perPage}`,
    { headers: buildAuthHeaders(token) },
  );
  captureRateLimit(res.headers);
  if (!res.ok) throw new Error(`同步 Star 列表失败 (HTTP ${res.status})`);
  const items = (await res.json()) as RawGitHubRepo[];
  return items.map((r) => mapGitHubApiRepo(r, false));
}

export async function setGitHubStar(repoId: string, star: boolean, token: string): Promise<void> {
  const res = await fetch(`https://api.github.com/user/starred/${repoId}`, {
    method: star ? 'PUT' : 'DELETE',
    headers: buildAuthHeaders(token),
  });
  captureRateLimit(res.headers);
  if (!res.ok && res.status !== 204) {
    throw new Error(`GitHub Star 同步失败 (HTTP ${res.status})`);
  }
}

export async function fetchMyFollowingLogins(token: string, perPage = 100): Promise<string[]> {
  const res = await fetch(`https://api.github.com/user/following?per_page=${perPage}`, {
    headers: buildAuthHeaders(token),
  });
  captureRateLimit(res.headers);
  if (!res.ok) return [];
  const items = (await res.json()) as Array<{ login?: string }>;
  return items.map((i) => (i.login ?? '').toLowerCase()).filter(Boolean);
}

export async function setGitHubFollow(login: string, follow: boolean, token: string): Promise<void> {
  const res = await fetch(`https://api.github.com/user/following/${encodeURIComponent(login)}`, {
    method: follow ? 'PUT' : 'DELETE',
    headers: buildAuthHeaders(token),
  });
  captureRateLimit(res.headers);
  if (!res.ok && res.status !== 204) {
    throw new Error(`GitHub Follow 同步失败 (HTTP ${res.status})`);
  }
}

export async function fetchReadmeWithChineseProbe(params: {
  owner: string;
  repo: string;
  defaultBranch: string;
  token?: string;
}): Promise<ReadmeFetchBundle> {
  const { owner, repo, defaultBranch, token } = params;
  let original = '';

  const rawCandidates = [
    `https://raw.githubusercontent.com/${owner}/${repo}/${defaultBranch}/README.md`,
    `https://raw.githubusercontent.com/${owner}/${repo}/${defaultBranch}/readme.md`,
  ];

  for (const url of rawCandidates) {
    try {
      const res = await fetch(url);
      if (res.ok) {
        const txt = await res.text();
        if (txt.trim().length > 0 && !txt.trimStart().startsWith('<!DOCTYPE')) {
          original = txt;
          break;
        }
      }
    } catch {
      // continue fallback
    }
  }

  if (!original) {
    const res = await fetch(`https://api.github.com/repos/${owner}/${repo}/readme`, {
      headers: buildAuthHeaders(token),
    });
    captureRateLimit(res.headers);
    if (res.ok) {
      const data = await res.json();
      if (typeof data.content === 'string') {
        const cleanBase64 = data.content.replace(/\n/g, '');
        const bytes = Uint8Array.from(atob(cleanBase64), (c) => c.charCodeAt(0));
        original = new TextDecoder('utf-8').decode(bytes);
      }
    }
  }

  if (!original) {
    throw new Error(`无法加载 ${owner}/${repo} 的 README 文档`);
  }

  const detectedLink = detectChineseReadmePath(original);
  const zhCandidates = Array.from(
    new Set(
      [
        detectedLink,
        'README_zh.md',
        'README_CN.md',
        'README.zh-CN.md',
        'README-zh.md',
        'README_zh-CN.md',
      ].filter((x): x is string => Boolean(x)),
    ),
  );

  let chineseMarkdown: string | undefined;
  let chineseFilePath: string | undefined;

  for (const candidate of zhCandidates) {
    const url = /^https?:\/\//i.test(candidate)
      ? candidate
      : `https://raw.githubusercontent.com/${owner}/${repo}/${defaultBranch}/${candidate.replace(/^\.?\//, '')}`;
    try {
      const res = await fetch(url);
      if (res.ok) {
        const txt = await res.text();
        if (txt.trim().length > 60 && !txt.trimStart().startsWith('<!DOCTYPE')) {
          chineseMarkdown = txt;
          chineseFilePath = candidate;
          break;
        }
      }
    } catch {
      // try next candidate
    }
  }

  return { originalMarkdown: original, chineseMarkdown, chineseFilePath };
}

function buildBatchReleasesGraphQLQuery(repoIds: string[]): string {
  const lines = ['query GitWanReleaseRadar {'];
  repoIds.forEach((repoId, i) => {
    const [owner, name] = repoId.split('/');
    if (!owner || !name) return;
    lines.push(`
  r${i}: repository(owner: "${owner.replace(/"/g, '')}", name: "${name.replace(/"/g, '')}") {
    nameWithOwner
    releases(first: 5, orderBy: {field: CREATED_AT, direction: DESC}) {
      nodes {
        tagName
        name
        description
        publishedAt
        url
        isPrerelease
        isDraft
      }
    }
  }`);
  });
  lines.push('}');
  return lines.join('\n');
}

export async function fetchBatchReleases(
  repoIds: string[],
  options: { token?: string; includePrerelease?: boolean; batchSize?: number } = {},
): Promise<ReleaseRadarItem[]> {
  const { token, includePrerelease = false, batchSize = 45 } = options;
  if (repoIds.length === 0) return [];

  if (token && token.trim().length > 0) {
    const results: ReleaseRadarItem[] = [];
    for (let i = 0; i < repoIds.length; i += batchSize) {
      const chunk = repoIds.slice(i, i + batchSize);
      const query = buildBatchReleasesGraphQLQuery(chunk);
      const res = await fetch('https://api.github.com/graphql', {
        method: 'POST',
        headers: {
          ...buildAuthHeaders(token),
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ query }),
      });
      captureRateLimit(res.headers);
      if (!res.ok) continue;
      const json = await res.json();
      const data = (json?.data ?? {}) as Record<string, {
        nameWithOwner?: string;
        releases?: {
          nodes?: Array<{
            tagName?: string;
            name?: string;
            description?: string;
            publishedAt?: string;
            url?: string;
            isPrerelease?: boolean;
            isDraft?: boolean;
          }>;
        };
      } | null>;

      for (const repoObj of Object.values(data)) {
        if (!repoObj?.nameWithOwner) continue;
        const nodes = repoObj.releases?.nodes ?? [];
        for (const node of nodes) {
          if (node.isDraft) continue;
          if (!includePrerelease && node.isPrerelease) continue;
          results.push({
            repoId: repoObj.nameWithOwner,
            tagName: node.tagName ?? '',
            releaseName: node.name || node.tagName || '',
            body: node.description ?? '',
            publishedAt: node.publishedAt ?? '',
            htmlUrl: node.url ?? `https://github.com/${repoObj.nameWithOwner}/releases`,
            isPrerelease: Boolean(node.isPrerelease),
            isDraft: Boolean(node.isDraft),
          });
          break;
        }
      }
    }
    results.sort((a, b) => b.publishedAt.localeCompare(a.publishedAt));
    return results;
  }

  // Guest fallback via REST (top 8 repos to protect unauthenticated rate limit)
  const settled = await Promise.allSettled(
    repoIds.slice(0, 8).map(async (repoId) => {
      const res = await fetch(`https://api.github.com/repos/${repoId}/releases/latest`, {
        headers: buildAuthHeaders(),
      });
      captureRateLimit(res.headers);
      if (!res.ok) return null;
      const d = await res.json();
      if (d.draft || (!includePrerelease && d.prerelease)) return null;
      return {
        repoId,
        tagName: String(d.tag_name ?? ''),
        releaseName: String(d.name || d.tag_name || ''),
        body: String(d.body ?? ''),
        publishedAt: String(d.published_at ?? ''),
        htmlUrl: String(d.html_url ?? `https://github.com/${repoId}/releases`),
        isPrerelease: Boolean(d.prerelease),
        isDraft: Boolean(d.draft),
      } satisfies ReleaseRadarItem;
    }),
  );

  const out: ReleaseRadarItem[] = [];
  for (const s of settled) {
    if (s.status === 'fulfilled' && s.value) out.push(s.value);
  }
  out.sort((a, b) => b.publishedAt.localeCompare(a.publishedAt));
  return out;
}
