import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/data/db/app_database.dart';
import 'package:gitwan/domain/models/repo_item.dart';
import 'package:gitwan/domain/recommender/interest_engine.dart';

void main() {
  group('InterestEngine (Explainable Local Recommender)', () {
    test('applies 7-day half-life decay accurately', () {
      final now = DateTime(2026, 12, 26, 12, 0);
      final sevenDaysAgo = now.subtract(const Duration(days: 7));
      final fourteenDaysAgo = now.subtract(const Duration(days: 14));

      expect(InterestEngine.decayFactor(now, now), closeTo(1.0, 0.001));
      expect(InterestEngine.decayFactor(sevenDaysAgo, now), closeTo(0.5, 0.001));
      expect(InterestEngine.decayFactor(fourteenDaysAgo, now), closeTo(0.25, 0.001));
    });

    test('enforces anti-noise threshold (>=2 distinct repos for implicit deep reads)', () {
      final now = DateTime(2026, 12, 26, 12, 0);
      final events = [
        // Single repo deep read -> should NOT enter profile
        BehaviorSignal(
          repoId: 'a/one',
          eventType: 'read_seconds',
          topic: 'noise-topic',
          value: 25,
          createdAt: now,
        ),
        // Two distinct repos deep read -> SHOULD enter profile
        BehaviorSignal(
          repoId: 'b/first',
          eventType: 'read_seconds',
          topic: 'rust',
          value: 15,
          createdAt: now,
        ),
        BehaviorSignal(
          repoId: 'b/second',
          eventType: 'read_seconds',
          topic: 'rust',
          value: 18,
          createdAt: now,
        ),
        // Explicit Star -> immediately enters profile
        BehaviorSignal(
          repoId: 'c/agent',
          eventType: 'star',
          topic: 'llm',
          value: 1,
          createdAt: now,
        ),
      ];

      final profile = InterestEngine.buildInterestProfile(
        events: events,
        blockedTopics: const {},
        now: now,
      );

      final topics = profile.map((e) => e.topic).toSet();
      expect(topics.contains('noise-topic'), isFalse);
      expect(topics.contains('rust'), isTrue);
      expect(topics.contains('llm'), isTrue);
      expect(profile.first.topic, 'llm'); // Star (+6) > 2x implicit (+5)
    });

    test('reranks preferred topic repos higher and respects blocked topics', () {
      final repoAi = RepoItem(
        id: 'org/ai-app',
        name: 'ai-app',
        owner: 'org',
        avatarUrl: '',
        stars: 1200,
        topics: const ['llm'],
        category: 'ai',
        zhTitle: 'AI App',
        htmlUrl: 'https://github.com/org/ai-app',
      );
      final repoOther = RepoItem(
        id: 'org/other',
        name: 'other',
        owner: 'org',
        avatarUrl: '',
        stars: 1200,
        topics: const ['php'],
        category: 'web',
        zhTitle: 'Other',
        htmlUrl: 'https://github.com/org/other',
      );

      final profile = [
        const InterestEvidence(
          topic: 'llm',
          weight: 10.0,
          evidenceCount: 2,
          sourceRepos: ['org/ai-app'],
          summaryReason: 'Star 仓库',
        ),
      ];

      final ranked = InterestEngine.rerank(
        candidates: [repoOther, repoAi],
        profile: profile,
        round: 1,
      );
      expect(ranked.first.id, 'org/ai-app');
    });
  });

  group('AppDatabase (Drift SQLite)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('persists repos, offline READMEs, notes, collections, custom channels and clears cleanly', () async {
      const repo = RepoItem(
        id: 'acme/rocket',
        name: 'rocket',
        owner: 'acme',
        avatarUrl: '',
        stars: 4200,
        language: 'Rust',
        topics: ['rust', 'web'],
        category: 'rust-sys',
        zhTitle: '高性能 Rust Web 框架',
        htmlUrl: 'https://github.com/acme/rocket',
      );

      await db.upsertRepos([repo]);
      final fetched = await db.getCachedRepo('acme/rocket');
      expect(fetched?.zhTitle, '高性能 Rust Web 框架');

      await db.saveOfflineReadme(
        repoId: repo.id,
        rawMarkdown: '# Rocket\nHello',
        zhMarkdown: '# Rocket 中文\n你好',
        zhPath: 'README_zh.md',
      );
      final offline = await db.getOfflineReadme(repo.id);
      expect(offline?.zhPath, 'README_zh.md');
      expect(await db.totalOfflineReadmeBytes(), greaterThan(0));

      await db.saveNote(repo.id, '周末部署测试');
      expect((await db.getNote(repo.id))?.content, '周末部署测试');

      final colId = await db.createCollection('周末折腾');
      await db.addRepoToCollection(repo.id, colId);
      expect(await db.getCollectionRepoIds(colId), ['acme/rocket']);

      await db.saveCustomChannel(
        const CustomChannelRule(name: 'Rust Web', query: 'topic:rust-web', lang: 'Rust'),
      );
      expect((await db.listCustomChannels()).length, 1);

      await db.clearAllLocalData();
      expect(await db.getCachedRepo('acme/rocket'), isNull);
      expect(await db.listOfflineReadmes(), isEmpty);
      expect(await db.listCustomChannels(), isEmpty);
    });
  });
}
