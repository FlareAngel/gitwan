import 'dart:convert';

import '../../core/network/dio_client.dart';
import '../../domain/models/repo_item.dart';
import '../db/app_database.dart';

class StaticFeedApi {
  StaticFeedApi({
    required MultiSourceFeedClient feedClient,
    required AppDatabase db,
  })  : _feedClient = feedClient,
        _db = db;

  final MultiSourceFeedClient _feedClient;
  final AppDatabase _db;

  String? get activeSource => _feedClient.lastHealthySource;

  Future<FeedManifest> fetchManifest({bool forceRefresh = false}) async {
    const cacheKey = 'manifest';
    if (!forceRefresh) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        // Trigger background refresh silently when cached exists
        _refreshSnapshotInBackground(cacheKey, 'manifest.json');
        return FeedManifest.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
    }

    try {
      final res = await _feedClient.fetchJson('manifest.json');
      await _db.saveFeedSnapshot(cacheKey, res.rawText);
      return FeedManifest.fromJson(jsonDecode(res.rawText) as Map<String, dynamic>);
    } catch (_) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        return FeedManifest.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  Future<DailyBriefing> fetchDaily(String date, {bool forceRefresh = false}) async {
    final cacheKey = 'daily:$date';
    if (!forceRefresh) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        return DailyBriefing.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
    }

    try {
      final res = await _feedClient.fetchJson('daily/$date.json');
      await _db.saveFeedSnapshot(cacheKey, res.rawText);
      final briefing = DailyBriefing.fromJson(jsonDecode(res.rawText) as Map<String, dynamic>);
      await _db.upsertRepos(briefing.items);
      return briefing;
    } catch (_) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        return DailyBriefing.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  Future<List<RepoItem>> fetchChannel(String stackId, {bool forceRefresh = false}) async {
    final cacheKey = 'channel:$stackId';
    if (!forceRefresh) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return (map['items'] as List<dynamic>? ?? const [])
            .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    try {
      final res = await _feedClient.fetchJson('channels/$stackId.json');
      await _db.saveFeedSnapshot(cacheKey, res.rawText);
      final map = jsonDecode(res.rawText) as Map<String, dynamic>;
      final items = (map['items'] as List<dynamic>? ?? const [])
          .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
          .toList();
      await _db.upsertRepos(items);
      return items;
    } catch (_) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return (map['items'] as List<dynamic>? ?? const [])
            .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  Future<List<RepoItem>> fetchFeedWeek(String weekKey, {bool forceRefresh = false}) async {
    final cacheKey = 'week:$weekKey';
    if (!forceRefresh) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return (map['items'] as List<dynamic>? ?? const [])
            .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    try {
      final res = await _feedClient.fetchJson('feed/weeks/$weekKey.json');
      await _db.saveFeedSnapshot(cacheKey, res.rawText);
      final map = jsonDecode(res.rawText) as Map<String, dynamic>;
      final items = (map['items'] as List<dynamic>? ?? const [])
          .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
          .toList();
      await _db.upsertRepos(items);
      return items;
    } catch (_) {
      final cached = await _db.getFeedSnapshot(cacheKey);
      if (cached != null) {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return (map['items'] as List<dynamic>? ?? const [])
            .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  /// Loads up to [maxWeeks] rolling curated weekly shards (60-day rolling pool).
  Future<List<RepoItem>> fetchRollingCuratedPool({
    FeedManifest? manifest,
    int maxWeeks = 8,
    bool forceRefresh = false,
  }) async {
    final m = manifest ?? await fetchManifest(forceRefresh: forceRefresh);
    final seen = <String>{};
    final pool = <RepoItem>[];
    final targetWeeks = m.feedWeeks.take(maxWeeks).toList();

    for (var i = 0; i < targetWeeks.length; i++) {
      try {
        final items = await fetchFeedWeek(
          targetWeeks[i],
          forceRefresh: forceRefresh && i == 0,
        );
        for (final item in items) {
          if (seen.add(item.id.toLowerCase())) {
            pool.add(item);
          }
        }
      } catch (_) {
        // Ignore single shard failure if others succeed
      }
    }
    return pool;
  }

  Future<Map<String, int?>> pingAllSources() => _feedClient.pingAllSources();

  void _refreshSnapshotInBackground(String cacheKey, String path) {
    _feedClient.fetchJson(path).then((res) {
      final decoded = jsonDecode(res.rawText);
      if (cacheKey == 'manifest') {
        if (decoded is! Map<String, dynamic> ||
            (decoded['latestDaily']?.toString().isEmpty ?? true)) {
          return;
        }
      }
      _db.saveFeedSnapshot(cacheKey, res.rawText);
    }).catchError((_) {});
  }
}
