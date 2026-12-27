import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/core/providers/app_providers.dart';
import 'package:gitwan/core/storage/secure_storage_service.dart';
import 'package:gitwan/core/theme/app_theme.dart';
import 'package:gitwan/data/db/app_database.dart';
import 'package:gitwan/domain/models/repo_item.dart';
import 'package:gitwan/features/reader/readme_reader_screen.dart';
import 'package:gitwan/features/shared/widgets/app_logo_mark.dart';
import 'package:gitwan/features/shared/widgets/repo_masonry_card.dart';
import 'package:gitwan/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubHttpAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"items":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  testWidgets('RepoMasonryCard renders geek poster fallback and toggles Star state', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const repo = RepoItem(
      id: 'buguoshixc/gitwan',
      name: 'gitwan',
      owner: 'buguoshixc',
      avatarUrl: '',
      stars: 2048,
      starsDelta24h: 120,
      language: 'Dart',
      topics: ['flutter', 'github'],
      category: 'cross-platform',
      zhTitle: '现代极客卡片风开源发现 App',
      highlights: ['原生 Markdown 沉浸阅读'],
      desc: 'Modern geek card GitHub discovery app',
      htmlUrl: 'https://github.com/buguoshixc/gitwan',
    );

    var tapped = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStoreProvider.overrideWithValue(InMemorySecureStore()),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.build(AppThemeKind.dark),
          home: Scaffold(
            body: SizedBox(
              width: 200,
              child: RepoMasonryCard(
                repo: repo,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('现代极客卡片风开源发现 App'), findsOneWidget);
    expect(find.text('2.0k'), findsOneWidget);
    expect(find.text('#flutter'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));

    await tester.tap(find.text('现代极客卡片风开源发现 App'));
    expect(tapped, isTrue);
  });

  testWidgets('GitWanApp renders 4-tab shell with cached curated feed and switches tabs cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // Seed offline SQLite snapshot so Discover & Daily render deterministically without real network calls
    await db.saveFeedSnapshot(
      'manifest',
      jsonEncode({
        'schemaVersion': 1,
        'updatedAt': '2026-12-27T00:00:00Z',
        'latestDaily': '2026-12-27',
        'availableDailies': ['2026-12-27'],
        'feedWeeks': ['2026-W52'],
        'stacks': [
          {'id': 'ai', 'name': 'AI & Agent', 'count': 1},
        ],
      }),
    );
    final sampleItem = {
      'id': 'acme/demo-ai',
      'name': 'demo-ai',
      'owner': 'acme',
      'avatarUrl': '',
      'defaultBranch': 'main',
      'stars': 3200,
      'starsDelta24h': 210,
      'language': 'Rust',
      'topics': ['llm', 'edge'],
      'category': 'ai',
      'zhTitle': '极速端侧多模态推理引擎',
      'painPoint': '解决笔记本显存不足问题',
      'highlights': ['单文件部署'],
      'desc': 'Edge inference engine',
      'images': <String>[],
      'coverType': 'poster',
      'aspectHint': 1.0,
      'htmlUrl': 'https://github.com/acme/demo-ai',
    };
    await db.saveFeedSnapshot(
      'week:2026-W52',
      jsonEncode({'week': '2026-W52', 'updatedAt': '2026-12-27T00:00:00Z', 'items': [sampleItem]}),
    );
    await db.saveFeedSnapshot(
      'daily:2026-12-27',
      jsonEncode({
        'date': '2026-12-27',
        'headline': '今日聚焦端侧推理与跨端开发',
        'summary': '端侧多模态与极客效率工具持续升温。',
        'items': [sampleItem],
      }),
    );

    final stubDio = Dio()..httpClientAdapter = _StubHttpAdapter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStoreProvider.overrideWithValue(InMemorySecureStore()),
          appDatabaseProvider.overrideWithValue(db),
          dioProvider.overrideWithValue(stubDio),
        ],
        child: const GitWanApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('发现'), findsOneWidget);
    expect(find.text('日报'), findsOneWidget);
    expect(find.text('订阅'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
    expect(find.text('极速端侧多模态推理引擎'), findsOneWidget);

    // Switch to Daily tab and verify briefing hero renders
    await tester.tap(find.text('日报'));
    await tester.pumpAndSettle();
    expect(find.text('今日聚焦端侧推理与跨端开发'), findsOneWidget);

    // Switch to Me tab and verify guest mode card + interest profile section
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.text('游客模式（免登录可刷静态池）'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('我的本地兴趣画像（透明可解释）'), findsOneWidget);

    // Verify Sepia theme + vector AppLogoMark
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeKind.sepia),
        home: const Scaffold(body: Center(child: AppLogoMark(size: 64))),
      ),
    );
    expect(find.byType(AppLogoMark), findsOneWidget);
  });

  testWidgets('ReadmeReaderScreen renders HTML-mixed GitHub Markdown cleanly in dark mode', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_seen': true,
      'reader_theme': 'dark',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const repo = RepoItem(
      id: 'acme/horizon',
      name: 'horizon',
      owner: 'acme',
      avatarUrl: '',
      stars: 5000,
      starsDelta24h: 120,
      category: 'ai',
      zhTitle: 'Horizon News Radar',
      desc: 'AI news radar',
      htmlUrl: 'https://github.com/acme/horizon',
    );

    await db.saveOfflineReadme(
      repoId: repo.id,
      rawMarkdown: '''
<div align="center">
  <h1>Horizon Reader</h1>
  <p><strong>Enjoy the News itself.</strong></p>
  <p><a href="https://example.com">Website</a>&nbsp;•&nbsp;<a href="#install">Install</a></p>
</div>

## Install

Run `dart pub get` and check **bold text**.

- Item Alpha
- Item Beta
''',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStoreProvider.overrideWithValue(InMemorySecureStore()),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.build(AppThemeKind.dark),
          home: const ReadmeReaderScreen(repo: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final renderedTexts = find.byType(EditableText).evaluate().map((e) {
      final w = e.widget as EditableText;
      return w.controller.text;
    }).toList();

    expect(renderedTexts.any((t) => t.contains('Horizon Reader')), isTrue);
    expect(renderedTexts.any((t) => t.contains('Enjoy the News itself.')), isTrue);
    expect(renderedTexts.any((t) => t.contains('Item Alpha')), isTrue);
    // Ensure raw HTML tags and Markdown syntax do not leak into rendered text
    expect(renderedTexts.any((t) => t.contains('<h1>') || t.contains('<strong>') || t.contains('<a ')), isFalse);
    expect(renderedTexts.any((t) => t.contains('## Install') || t.contains('**bold text**')), isFalse);
  });
}
