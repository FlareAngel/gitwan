import fs from 'node:fs';
import path from 'node:path';
import type {
  ChannelJson,
  DailyJson,
  FeedWeekJson,
  HistoryIndexJson,
  ManifestJson,
  RepoCardItem,
  StackConfig,
} from './types.js';

export function getIsoWeek(dateStr: string): string {
  const date = new Date(`${dateStr}T00:00:00Z`);
  const dayNum = date.getUTCDay() || 7;
  date.setUTCDate(date.getUTCDate() + 4 - dayNum);
  const yearStart = new Date(Date.UTC(date.getUTCFullYear(), 0, 1));
  const weekNo = Math.ceil(((date.getTime() - yearStart.getTime()) / 86400000 + 1) / 7);
  return `${date.getUTCFullYear()}-W${String(weekNo).padStart(2, '0')}`;
}

export function daysBetween(earlierDate: string, laterDate: string): number {
  const a = new Date(`${earlierDate}T00:00:00Z`).getTime();
  const b = new Date(`${laterDate}T00:00:00Z`).getTime();
  return Math.floor((b - a) / 86400000);
}

export function pruneHistoryIndex(
  history: HistoryIndexJson,
  currentDate: string,
  retainDays = 30,
): HistoryIndexJson {
  const entries: HistoryIndexJson['entries'] = {};
  for (const [key, entry] of Object.entries(history.entries)) {
    const age = daysBetween(entry.lastFeaturedAt, currentDate);
    if (age <= retainDays) {
      entries[key] = entry;
    }
  }
  return {
    updatedAt: new Date().toISOString(),
    entries,
  };
}

export function selectDailyItems(
  pool: RepoCardItem[],
  history: HistoryIndexJson,
  currentDate: string,
  options: { targetCount?: number; cooldownDays?: number } = {},
): RepoCardItem[] {
  const targetCount = options.targetCount ?? 10;
  const cooldownDays = options.cooldownDays ?? 14;

  const eligible: Array<{ item: RepoCardItem; score: number }> = [];

  for (const rawItem of pool) {
    const key = rawItem.id.toLowerCase();
    const prev = history.entries[key];
    let reFeatured = false;

    if (prev) {
      const age = daysBetween(prev.lastFeaturedAt, currentDate);
      if (age >= 0 && age < cooldownDays) {
        // Cooldown exemption: stars doubled (>= 2x) -> "热度再起"
        if (prev.starsAtFeatured > 0 && rawItem.stars >= prev.starsAtFeatured * 2) {
          reFeatured = true;
        } else {
          continue;
        }
      }
    }

    const sourceBonus =
      rawItem.trendingSource === 'trending_daily'
        ? 30
        : rawItem.trendingSource === 'new_7d'
          ? 24
          : rawItem.trendingSource === 'trending_weekly'
            ? 18
            : rawItem.trendingSource === 'rising_30d'
              ? 14
              : 10;
    const deltaBonus = Math.min(25, Math.log10(1 + Math.max(0, rawItem.starsDelta24h)) * 9);
    const starBonus = Math.min(18, Math.log10(1 + Math.max(0, rawItem.stars)) * 3.5);
    const mediaBonus = rawItem.coverType === 'readme' ? 8 : rawItem.coverType === 'social' ? 5 : 0;
    const reFeatureBonus = reFeatured ? 10 : 0;

    eligible.push({
      item: reFeatured ? { ...rawItem, reFeatured: true } : rawItem,
      score: sourceBonus + deltaBonus + starBonus + mediaBonus + reFeatureBonus,
    });
  }

  eligible.sort((a, b) => b.score - a.score);

  // Pick with category diversity (at most 3 items per category first pass)
  const selected: RepoCardItem[] = [];
  const catCount = new Map<string, number>();

  for (const entry of eligible) {
    if (selected.length >= targetCount) break;
    const count = catCount.get(entry.item.category) ?? 0;
    if (count >= 3) continue;
    selected.push(entry.item);
    catCount.set(entry.item.category, count + 1);
  }

  // Second pass if fewer than targetCount (e.g. narrow candidate set)
  if (selected.length < targetCount) {
    const chosenIds = new Set(selected.map((i) => i.id.toLowerCase()));
    for (const entry of eligible) {
      if (selected.length >= targetCount) break;
      if (chosenIds.has(entry.item.id.toLowerCase())) continue;
      selected.push(entry.item);
      chosenIds.add(entry.item.id.toLowerCase());
    }
  }

  return selected;
}

function readJsonSafe<T>(filePath: string): T | null {
  try {
    if (!fs.existsSync(filePath)) return null;
    return JSON.parse(fs.readFileSync(filePath, 'utf8')) as T;
  } catch {
    return null;
  }
}

function writeJson(filePath: string, data: unknown): void {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, JSON.stringify(data, null, 2) + '\n', 'utf8');
}

function mergeRepoLists(
  incoming: RepoCardItem[],
  existing: RepoCardItem[],
  maxItems: number,
): RepoCardItem[] {
  const byId = new Map<string, RepoCardItem>();
  // Existing first, incoming overwrites with fresher stats & enrichment
  for (const item of existing) {
    byId.set(item.id.toLowerCase(), item);
  }
  for (const item of incoming) {
    const key = item.id.toLowerCase();
    const prev = byId.get(key);
    // Preserve previous AI-enriched Chinese metadata if today ran in fallback mode
    if (prev?.aiEnriched && !item.aiEnriched) {
      byId.set(key, {
        ...item,
        zhTitle: prev.zhTitle,
        painPoint: prev.painPoint,
        highlights: prev.highlights,
        aiEnriched: true,
      });
    } else {
      byId.set(key, item);
    }
  }

  return Array.from(byId.values())
    .sort((a, b) => {
      const scoreA = a.starsDelta24h * 15 + Math.log10(1 + a.stars) * 100 + (a.coverType !== 'poster' ? 40 : 0);
      const scoreB = b.starsDelta24h * 15 + Math.log10(1 + b.stars) * 100 + (b.coverType !== 'poster' ? 40 : 0);
      return scoreB - scoreA;
    })
    .slice(0, maxItems);
}

export interface BuildStaticParams {
  date: string;
  outDir: string;
  existingDir?: string;
  stacks: StackConfig[];
  allItems: RepoCardItem[];
  dailyItems: RepoCardItem[];
  dailyHeadline: string;
  dailySummary: string;
  updatedHistory: HistoryIndexJson;
}

export function loadExistingHistory(existingDir?: string): HistoryIndexJson {
  if (existingDir) {
    const existing = readJsonSafe<HistoryIndexJson>(path.join(existingDir, 'history_index.json'));
    if (existing && existing.entries) {
      return existing;
    }
  }
  return { updatedAt: new Date().toISOString(), entries: {} };
}

export function buildStaticSite(params: BuildStaticParams): ManifestJson {
  const {
    date,
    outDir,
    existingDir,
    stacks,
    allItems,
    dailyItems,
    dailyHeadline,
    dailySummary,
    updatedHistory,
  } = params;

  const nowIso = new Date().toISOString();
  fs.mkdirSync(outDir, { recursive: true });
  fs.mkdirSync(path.join(outDir, 'daily'), { recursive: true });
  fs.mkdirSync(path.join(outDir, 'channels'), { recursive: true });
  fs.mkdirSync(path.join(outDir, 'feed', 'weeks'), { recursive: true });

  // 1. Copy previous daily/*.json (retain up to 90 days)
  const availableDailySet = new Set<string>([date]);
  if (existingDir && fs.existsSync(path.join(existingDir, 'daily'))) {
    for (const file of fs.readdirSync(path.join(existingDir, 'daily'))) {
      const match = file.match(/^(\d{4}-\d{2}-\d{2})\.json$/);
      if (!match) continue;
      const d = match[1];
      if (d !== date && daysBetween(d, date) <= 90) {
        fs.copyFileSync(path.join(existingDir, 'daily', file), path.join(outDir, 'daily', file));
        availableDailySet.add(d);
      }
    }
  }

  // Write today's daily briefing
  const dailyDoc: DailyJson = {
    date,
    headline: dailyHeadline,
    summary: dailySummary,
    items: dailyItems,
  };
  writeJson(path.join(outDir, 'daily', `${date}.json`), dailyDoc);

  // 2. Write history_index.json (30-day rolling index)
  const nextHistory = pruneHistoryIndex(updatedHistory, date, 30);
  for (const item of dailyItems) {
    nextHistory.entries[item.id.toLowerCase()] = {
      id: item.id,
      lastFeaturedAt: date,
      starsAtFeatured: item.stars,
    };
  }
  writeJson(path.join(outDir, 'history_index.json'), nextHistory);

  // 3. Build channels/{stack}.json for all 8 built-in stacks
  const manifestStacks: ManifestJson['stacks'] = [];
  for (const stack of stacks) {
    const prevChannel = existingDir
      ? readJsonSafe<ChannelJson>(path.join(existingDir, 'channels', `${stack.id}.json`))
      : null;
    const incomingForStack = allItems.filter((i) => i.category === stack.id);
    const merged = mergeRepoLists(incomingForStack, prevChannel?.items ?? [], 60);

    const channelDoc: ChannelJson = {
      id: stack.id,
      name: stack.name,
      updatedAt: nowIso,
      items: merged,
    };
    writeJson(path.join(outDir, 'channels', `${stack.id}.json`), channelDoc);
    manifestStacks.push({ id: stack.id, name: stack.name, count: merged.length });
  }

  // 4. Build 60-day rolling weekly shards: feed/weeks/YYYY-Www.json (retain latest 9 weeks)
  const currentWeek = getIsoWeek(date);
  const weekFiles = new Map<string, FeedWeekJson>();

  if (existingDir && fs.existsSync(path.join(existingDir, 'feed', 'weeks'))) {
    for (const file of fs.readdirSync(path.join(existingDir, 'feed', 'weeks'))) {
      const match = file.match(/^(\d{4}-W\d{2})\.json$/);
      if (!match) continue;
      const doc = readJsonSafe<FeedWeekJson>(path.join(existingDir, 'feed', 'weeks', file));
      if (doc && Array.isArray(doc.items)) {
        weekFiles.set(match[1], doc);
      }
    }
  }

  const prevCurrentWeek = weekFiles.get(currentWeek);
  const mergedWeekItems = mergeRepoLists(allItems, prevCurrentWeek?.items ?? [], 220);
  weekFiles.set(currentWeek, {
    week: currentWeek,
    updatedAt: nowIso,
    items: mergedWeekItems,
  });

  // Sort weeks descending and keep latest 9 weeks (~60 days)
  const sortedWeeks = Array.from(weekFiles.keys()).sort().reverse().slice(0, 9);
  const latestPool: RepoCardItem[] = [];
  for (const weekKey of sortedWeeks) {
    const doc = weekFiles.get(weekKey)!;
    writeJson(path.join(outDir, 'feed', 'weeks', `${weekKey}.json`), doc);
    if (latestPool.length < 100) {
      latestPool.push(...doc.items);
    }
  }

  // Convenience feed/latest.json snapshot
  const latestUnique = mergeRepoLists(latestPool, [], 80);
  writeJson(path.join(outDir, 'feed', 'latest.json'), {
    updatedAt: nowIso,
    count: latestUnique.length,
    items: latestUnique,
  });

  // 5. Write manifest.json
  const availableDailies = Array.from(availableDailySet).sort().reverse();
  const manifest: ManifestJson = {
    schemaVersion: 1,
    updatedAt: nowIso,
    latestDaily: date,
    availableDailies,
    feedWeeks: sortedWeeks,
    stacks: manifestStacks,
  };
  writeJson(path.join(outDir, 'manifest.json'), manifest);

  // 6. GitHub Pages helper files
  fs.writeFileSync(path.join(outDir, '.nojekyll'), '', 'utf8');
  fs.writeFileSync(
    path.join(outDir, 'index.html'),
    `<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>GitWan Data Feed</title>
  <style>
    body{font-family:system-ui,-apple-system,sans-serif;max-width:680px;margin:48px auto;padding:0 20px;background:#0d1117;color:#e6edf3;line-height:1.6}
    a{color:#58a6ff}code{background:#161b22;padding:2px 6px;border-radius:4px}
    .card{background:#161b22;border:1px solid #30363d;border-radius:12px;padding:20px;margin-top:20px}
  </style>
</head>
<body>
  <h1>GitWan（极玩开源）静态内容源</h1>
  <p>本站点由 GitHub Actions 自动生成并发布至 orphan <code>data</code> 分支，为 GitWan App 提供零服务器静态 JSON 数据。</p>
  <div class="card">
    <p>最新日报：<strong>${date}</strong></p>
    <p>更新时间：<code>${nowIso}</code></p>
    <ul>
      <li><a href="./manifest.json">manifest.json</a></li>
      <li><a href="./daily/${date}.json">daily/${date}.json</a></li>
      <li><a href="./feed/latest.json">feed/latest.json</a></li>
      <li><a href="./feed/weeks/${currentWeek}.json">feed/weeks/${currentWeek}.json</a></li>
    </ul>
  </div>
</body>
</html>
`,
    'utf8',
  );

  return manifest;
}

export function validateStaticBundle(outDir: string): void {
  const manifest = readJsonSafe<ManifestJson>(path.join(outDir, 'manifest.json'));
  if (!manifest) throw new Error('Missing or invalid manifest.json');
  if (manifest.schemaVersion !== 1) throw new Error(`Invalid schemaVersion: ${manifest.schemaVersion}`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(manifest.latestDaily)) {
    throw new Error(`Invalid latestDaily: ${manifest.latestDaily}`);
  }
  if (!Array.isArray(manifest.availableDailies) || manifest.availableDailies.length === 0) {
    throw new Error('availableDailies must be non-empty');
  }
  if (!Array.isArray(manifest.feedWeeks) || manifest.feedWeeks.length === 0) {
    throw new Error('feedWeeks must be non-empty');
  }
  if (!Array.isArray(manifest.stacks) || manifest.stacks.length !== 8) {
    throw new Error(`Expected 8 stacks in manifest, got ${manifest.stacks?.length}`);
  }

  const daily = readJsonSafe<DailyJson>(path.join(outDir, 'daily', `${manifest.latestDaily}.json`));
  if (!daily) throw new Error(`Missing daily/${manifest.latestDaily}.json`);
  if (!daily.headline || !daily.summary || !Array.isArray(daily.items)) {
    throw new Error('Invalid daily JSON structure');
  }
  for (const item of daily.items) {
    if (!item.id || !item.owner || !item.name || !item.zhTitle || !item.category) {
      throw new Error(`Invalid daily repo item: ${JSON.stringify(item)}`);
    }
    if (!['readme', 'social', 'poster'].includes(item.coverType)) {
      throw new Error(`Invalid coverType: ${item.coverType}`);
    }
    if (item.images.some((img) => img.includes('opengraph.githubassets.com'))) {
      throw new Error(`Forbidden opengraph.githubassets.com image leaked in ${item.id}`);
    }
  }

  for (const stack of manifest.stacks) {
    const ch = readJsonSafe<ChannelJson>(path.join(outDir, 'channels', `${stack.id}.json`));
    if (!ch || ch.id !== stack.id || !Array.isArray(ch.items)) {
      throw new Error(`Invalid channel JSON for ${stack.id}`);
    }
  }

  for (const week of manifest.feedWeeks) {
    const wk = readJsonSafe<FeedWeekJson>(path.join(outDir, 'feed', 'weeks', `${week}.json`));
    if (!wk || wk.week !== week || !Array.isArray(wk.items)) {
      throw new Error(`Invalid feed week JSON for ${week}`);
    }
  }

  const history = readJsonSafe<HistoryIndexJson>(path.join(outDir, 'history_index.json'));
  if (!history || typeof history.entries !== 'object') {
    throw new Error('Invalid history_index.json');
  }
}
