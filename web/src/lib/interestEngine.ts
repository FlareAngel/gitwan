import type { InterestEvidence, RepoItem } from '../types/gitwan';

const HALF_LIFE_MS = 7 * 24 * 60 * 60 * 1000;

export function decayedWeight(ev: InterestEvidence, now = Date.now()): number {
  if (ev.blocked) return 0;
  const age = Math.max(0, now - ev.updatedAt);
  const decay = Math.pow(0.5, age / HALF_LIFE_MS);
  // Anti-noise gate: implicit signals need >= 2 distinct repos or strong explicit weight >= 2.5
  if (ev.sourceRepos.length < 2 && ev.weight < 2.5) {
    return ev.weight * decay * 0.35;
  }
  return ev.weight * decay;
}

export function recordRepoInterest(
  current: InterestEvidence[],
  repo: RepoItem,
  signalStrength: number, // e.g. 1.0 view, 3.0 star/read-later/deep-read
): InterestEvidence[] {
  const now = Date.now();
  const byKey = new Map(current.map((e) => [e.key, { ...e, sourceRepos: [...e.sourceRepos] }]));

  const keys: Array<{ key: string; label: string; mult: number }> = [];
  if (repo.language) {
    keys.push({ key: `lang:${repo.language.toLowerCase()}`, label: repo.language, mult: 1.0 });
  }
  if (repo.category && repo.category !== 'search') {
    keys.push({ key: `cat:${repo.category}`, label: `技术栈:${repo.category}`, mult: 0.9 });
  }
  for (const topic of repo.topics.slice(0, 3)) {
    const clean = topic.toLowerCase();
    keys.push({ key: `topic:${clean}`, label: `#${clean}`, mult: 0.8 });
  }

  for (const { key, label, mult } of keys) {
    const prev = byKey.get(key);
    if (prev?.blocked) continue;
    const base = prev ? decayedWeight(prev, now) : 0;
    const repos = prev ? prev.sourceRepos : [];
    if (!repos.includes(repo.id)) repos.push(repo.id);
    byKey.set(key, {
      key,
      label,
      weight: Math.min(20, Number((base + signalStrength * mult).toFixed(2))),
      sourceRepos: repos.slice(-10),
      updatedAt: now,
      blocked: false,
    });
  }

  return Array.from(byKey.values())
    .sort((a, b) => decayedWeight(b, now) - decayedWeight(a, now))
    .slice(0, 36);
}

export function rerankCandidates(params: {
  candidates: RepoItem[];
  evidences: InterestEvidence[];
  followedOwners: Set<string>;
  seenRepoIds?: Set<string>;
  round?: number;
}): RepoItem[] {
  const { candidates, evidences, followedOwners, seenRepoIds, round = 0 } = params;
  const now = Date.now();
  const weightMap = new Map<string, number>();
  for (const ev of evidences) {
    const w = decayedWeight(ev, now);
    if (w > 0.2) weightMap.set(ev.key, w);
  }

  const scored = candidates.map((repo, idx) => {
    let score = Math.log10(1 + Math.max(0, repo.stars)) * 12 + Math.min(35, repo.starsDelta24h * 0.25);
    if (repo.coverType !== 'poster') score += 6;
    if (repo.reFeatured) score += 8;
    if (followedOwners.has(repo.owner.toLowerCase())) score += 18;
    if (repo.language) score += (weightMap.get(`lang:${repo.language.toLowerCase()}`) ?? 0) * 4.5;
    if (repo.category) score += (weightMap.get(`cat:${repo.category}`) ?? 0) * 4.0;
    for (const topic of repo.topics.slice(0, 4)) {
      score += (weightMap.get(`topic:${topic.toLowerCase()}`) ?? 0) * 3.5;
    }
    if (seenRepoIds?.has(repo.id)) {
      score -= 40;
    }
    // Deterministic gentle variety per shuffle round
    const hash = ((repo.id.length * 31 + idx * 17 + round * 53) % 19) * 0.65;
    return { repo, score: score + hash };
  });

  scored.sort((a, b) => b.score - a.score);
  return scored.map((s) => s.repo);
}
