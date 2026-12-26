import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import {
  buildStaticSite,
  getIsoWeek,
  selectDailyItems,
  validateStaticBundle,
} from '../src/build_static.js';
import {
  chunkArray,
  enrichCandidatesBatch,
  generateDailySummary,
  resolveLlmProvider,
} from '../src/enrich_ai.js';
import {
  extractCustomSocialPreview,
  extractReadmeImages,
  resolveCoverMedia,
} from '../src/extract_media.js';
import { classifyStack, parseTrendingHtml } from '../src/fetch_github.js';
import type { HistoryIndexJson, RawRepoCandidate, RepoCardItem, StackConfig } from '../src/types.js';

const stacks: StackConfig[] = JSON.parse(
  fs.readFileSync(path.resolve('config/stacks.json'), 'utf8'),
);

test('extractReadmeImages resolves relative/blob URLs and filters badges, svgs, logos, and tiny icons', () => {
  const readme = `
# CoolProject
![Build](https://img.shields.io/badge/build-passing-brightgreen)
![Logo](./assets/logo.png)
![Banner](https://example.com/icon.svg)
<img src="assets/tiny.png" width="32" height="32" />
<img src="assets/divider.png" width="900" height="4" />
![App Screenshot](./docs/demo.webp)
![Blob Shot](https://github.com/acme/cool/blob/main/media/ui.png)
![Dark Variant](./docs/demo-dark.png#gh-dark-mode-only)
<img src="https://cdn.example.com/preview.gif" width="800" height="480" alt="Interactive demo" />
`;

  const images = extractReadmeImages(readme, 'acme', 'cool', 'main');
  assert.deepEqual(images, [
    'https://raw.githubusercontent.com/acme/cool/main/docs/demo.webp',
    'https://raw.githubusercontent.com/acme/cool/main/media/ui.png',
    'https://cdn.example.com/preview.gif',
  ]);
});

test('extractCustomSocialPreview accepts repository-images and rejects opengraph.githubassets.com', () => {
  const autoOgHtml = `
    <html><head>
      <meta property="og:image" content="https://opengraph.githubassets.com/abc123/acme/cool" />
    </head></html>
  `;
  assert.equal(extractCustomSocialPreview(autoOgHtml), null);

  const customOgHtml = `
    <html><head>
      <meta property="og:image" content="https://repository-images.githubusercontent.com/9999/custom-card" />
    </head></html>
  `;
  assert.equal(
    extractCustomSocialPreview(customOgHtml),
    'https://repository-images.githubusercontent.com/9999/custom-card',
  );
});

test('resolveCoverMedia falls back to poster when no valid media exists', async () => {
  const cand: RawRepoCandidate = {
    id: 'acme/no-media',
    name: 'no-media',
    owner: 'acme',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1',
    defaultBranch: 'main',
    stars: 500,
    starsDelta24h: 20,
    forks: 10,
    language: 'Rust',
    license: 'MIT',
    topics: ['rust'],
    category: 'rust-sys',
    desc: 'Fast CLI utility',
    htmlUrl: 'https://github.com/acme/no-media',
    trendingSource: 'new_7d',
    readmeRaw: '![badge](https://img.shields.io/badge/a-b-red)',
  };

  const media = await resolveCoverMedia(cand, { skipSocialFetch: true });
  assert.equal(media.coverType, 'poster');
  assert.deepEqual(media.images, []);
  assert.ok(media.aspectHint >= 0.78 && media.aspectHint <= 1.25);
});

test('parseTrendingHtml extracts repos and daily star deltas', () => {
  const html = `
    <article class="Box-row">
      <h2><a href="/deepseek-ai/DeepSeek-V3">deepseek-ai / DeepSeek-V3</a></h2>
      <p>Open-source MoE language model</p>
      <span itemprop="programmingLanguage">Python</span>
      <a href="/deepseek-ai/DeepSeek-V3/stargazers">42,150</a>
      <span class="d-inline-block float-sm-right">1,280 stars today</span>
    </article>
  `;
  const parsed = parseTrendingHtml(html, 'trending_daily');
  assert.equal(parsed.length, 1);
  assert.equal(parsed[0].id, 'deepseek-ai/DeepSeek-V3');
  assert.equal(parsed[0].stars, 42150);
  assert.equal(parsed[0].starsDelta24h, 1280);
  assert.equal(parsed[0].language, 'Python');
});

test('classifyStack maps repos to the 8 built-in stacks', () => {
  assert.equal(
    classifyStack({ name: 'mini-llm', desc: 'Edge LLM inference engine', language: 'Python', topics: ['llm', 'agent'] }, stacks),
    'ai',
  );
  assert.equal(
    classifyStack({ name: 'flutter-ui', desc: 'Cross-platform mobile kit', language: 'Dart', topics: ['flutter'] }, stacks),
    'cross-platform',
  );
  assert.equal(
    classifyStack({ name: 'esp-bot', desc: 'ESP32 robotics firmware', language: 'C', topics: ['esp32', 'robotics'] }, stacks),
    'hardware',
  );
});

test('resolveLlmProvider follows custom > github-models > fallback priority', () => {
  const custom = resolveLlmProvider({ LLM_API_KEY: 'sk-test', LLM_BASE_URL: 'https://api.deepseek.com/v1', LLM_MODEL: 'deepseek-chat', GITHUB_TOKEN: 'ghs_x' });
  assert.equal(custom.name, 'custom');
  assert.equal(custom.endpoint, 'https://api.deepseek.com/v1/chat/completions');

  const ghModels = resolveLlmProvider({ GITHUB_TOKEN: 'ghs_token' });
  assert.equal(ghModels.name, 'github-models');
  assert.equal(ghModels.model, 'openai/gpt-4o-mini');

  const fallback = resolveLlmProvider({});
  assert.equal(fallback.name, 'fallback');
  assert.equal(chunkArray([1, 2, 3, 4, 5], 2).length, 3);
});

test('selectDailyItems enforces 14-day cooldown and exempts 2x star surge', () => {
  const mkItem = (id: string, stars: number, category: string): RepoCardItem => ({
    id,
    name: id.split('/')[1],
    owner: id.split('/')[0],
    avatarUrl: 'https://avatars.githubusercontent.com/u/1',
    defaultBranch: 'main',
    stars,
    starsDelta24h: 100,
    language: 'Rust',
    topics: ['rust'],
    category,
    zhTitle: `Title ${id}`,
    painPoint: 'Pain point',
    highlights: ['Fast'],
    desc: 'Desc',
    images: [],
    coverType: 'poster',
    aspectHint: 1.0,
    htmlUrl: `https://github.com/${id}`,
    trendingSource: 'trending_daily',
  });

  const history: HistoryIndexJson = {
    updatedAt: '2026-12-20T00:00:00Z',
    entries: {
      'acme/cooled': { id: 'acme/cooled', lastFeaturedAt: '2026-12-20', starsAtFeatured: 1000 },
      'acme/surged': { id: 'acme/surged', lastFeaturedAt: '2026-12-20', starsAtFeatured: 1000 },
      'acme/expired': { id: 'acme/expired', lastFeaturedAt: '2026-12-01', starsAtFeatured: 1000 },
    },
  };

  const pool = [
    mkItem('acme/cooled', 1500, 'ai'), // within 14d & < 2x -> blocked
    mkItem('acme/surged', 2200, 'ai'), // within 14d & >= 2x -> exempt + reFeatured
    mkItem('acme/expired', 1200, 'web'), // > 14d -> allowed
    mkItem('acme/fresh', 800, 'rust-sys'), // never featured -> allowed
  ];

  const selected = selectDailyItems(pool, history, '2026-12-26', { targetCount: 10, cooldownDays: 14 });
  const ids = selected.map((i) => i.id);

  assert.ok(!ids.includes('acme/cooled'));
  assert.ok(ids.includes('acme/surged'));
  assert.equal(selected.find((i) => i.id === 'acme/surged')?.reFeatured, true);
  assert.ok(ids.includes('acme/expired'));
  assert.ok(ids.includes('acme/fresh'));
});

test('buildStaticSite and validateStaticBundle emit blueprint-compliant JSON files', async () => {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'gitwan-pipeline-test-'));
  try {
    const candidates: RawRepoCandidate[] = stacks.map((s, idx) => ({
      id: `org/repo-${s.id}`,
      name: `repo-${s.id}`,
      owner: 'org',
      avatarUrl: 'https://avatars.githubusercontent.com/u/1',
      defaultBranch: 'main',
      stars: 1000 + idx * 300,
      starsDelta24h: 80 + idx * 10,
      forks: 40,
      language: s.languages[0] ?? 'TypeScript',
      license: 'MIT',
      topics: s.topics.slice(0, 3),
      category: s.id,
      desc: `Sample open-source tool for ${s.name}`,
      htmlUrl: `https://github.com/org/repo-${s.id}`,
      trendingSource: 'trending_daily',
    }));

    const enriched = await enrichCandidatesBatch(candidates, resolveLlmProvider({}));
    const items: RepoCardItem[] = candidates.map((c) => {
      const e = enriched.get(c.id.toLowerCase())!;
      return {
        id: c.id,
        name: c.name,
        owner: c.owner,
        avatarUrl: c.avatarUrl,
        defaultBranch: c.defaultBranch,
        stars: c.stars,
        starsDelta24h: c.starsDelta24h,
        forks: c.forks,
        language: c.language,
        license: c.license,
        topics: c.topics,
        category: c.category,
        zhTitle: e.zhTitle,
        painPoint: e.painPoint,
        highlights: e.highlights,
        desc: c.desc,
        images: [],
        coverType: 'poster',
        aspectHint: 1.0,
        htmlUrl: c.htmlUrl,
        trendingSource: c.trendingSource,
        aiEnriched: e.aiEnriched,
      };
    });

    const summary = await generateDailySummary('2026-12-26', items, stacks, resolveLlmProvider({}));
    const manifest = buildStaticSite({
      date: '2026-12-26',
      outDir: tmpDir,
      stacks,
      allItems: items,
      dailyItems: items,
      dailyHeadline: summary.headline,
      dailySummary: summary.summary,
      updatedHistory: { updatedAt: '2026-12-26T00:00:00Z', entries: {} },
    });

    assert.equal(manifest.schemaVersion, 1);
    assert.equal(manifest.latestDaily, '2026-12-26');
    assert.equal(manifest.feedWeeks[0], getIsoWeek('2026-12-26'));
    assert.equal(manifest.stacks.length, 8);
    validateStaticBundle(tmpDir);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});
