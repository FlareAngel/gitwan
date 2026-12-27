import 'dart:convert';

import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../../domain/filter/readme_preprocessor.dart';
import '../../domain/models/repo_item.dart';

class DeviceCodeResponse {
  final String deviceCode;
  final String userCode;
  final String verificationUri;
  final int expiresIn;
  final int interval;

  const DeviceCodeResponse({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUri,
    required this.expiresIn,
    required this.interval,
  });
}

class ReadmeFetchBundle {
  final String originalMarkdown;
  final String? chineseMarkdown;
  final String? chineseFilePath;

  const ReadmeFetchBundle({
    required this.originalMarkdown,
    this.chineseMarkdown,
    this.chineseFilePath,
  });

  bool get hasOfficialChinese => chineseMarkdown != null && chineseMarkdown!.trim().isNotEmpty;
}

class GitHubApi {
  GitHubApi({
    required Dio dio,
    required Future<String?> Function() readToken,
    void Function(GitHubRateLimit limit)? onRateLimit,
  })  : _dio = dio,
        _readToken = readToken,
        _onRateLimit = onRateLimit;

  final Dio _dio;
  final Future<String?> Function() _readToken;
  final void Function(GitHubRateLimit limit)? _onRateLimit;

  Future<Options> _authOptions({String accept = 'application/vnd.github+json'}) async {
    final token = await _readToken();
    final headers = <String, dynamic>{
      'Accept': accept,
      'X-GitHub-Api-Version': '2022-11-28',
    };
    if (token != null && token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${token.trim()}';
    }
    return Options(headers: headers);
  }

  void _captureRateLimit(Headers headers) {
    final limit = int.tryParse(headers.value('x-ratelimit-limit') ?? '');
    final remaining = int.tryParse(headers.value('x-ratelimit-remaining') ?? '');
    final resetSec = int.tryParse(headers.value('x-ratelimit-reset') ?? '');
    if (limit != null && remaining != null) {
      _onRateLimit?.call(
        GitHubRateLimit(
          limit: limit,
          remaining: remaining,
          resetAt: resetSec != null
              ? DateTime.fromMillisecondsSinceEpoch(resetSec * 1000)
              : null,
        ),
      );
    }
  }

  // --- OAuth Device Flow (Zero Backend) ---
  Future<DeviceCodeResponse> requestDeviceCode() async {
    final res = await _dio.post<Map<String, dynamic>>(
      'https://github.com/login/device/code',
      data: {
        'client_id': AppConfig.githubOAuthClientId,
        'scope': AppConfig.githubOAuthScope,
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: const {'Accept': 'application/json'},
      ),
    );
    final data = res.data ?? const {};
    if (data['device_code'] == null || data['user_code'] == null) {
      throw Exception(data['error_description'] ?? 'Failed to initiate GitHub Device Flow');
    }
    return DeviceCodeResponse(
      deviceCode: data['device_code'].toString(),
      userCode: data['user_code'].toString(),
      verificationUri: (data['verification_uri'] ?? 'https://github.com/login/device').toString(),
      expiresIn: (data['expires_in'] as num?)?.toInt() ?? 900,
      interval: (data['interval'] as num?)?.toInt() ?? 5,
    );
  }

  /// Polls once for Device Flow access token.
  /// Returns token string on success, null if authorization_pending/slow_down,
  /// or throws on terminal error (expired_token, access_denied).
  Future<String?> pollDeviceAccessToken(String deviceCode) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'https://github.com/login/oauth/access_token',
      data: {
        'client_id': AppConfig.githubOAuthClientId,
        'device_code': deviceCode,
        'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
      },
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: const {'Accept': 'application/json'},
      ),
    );
    final data = res.data ?? const {};
    if (data['access_token'] != null) {
      return data['access_token'].toString();
    }
    final err = data['error']?.toString();
    if (err == 'authorization_pending' || err == 'slow_down') {
      return null;
    }
    throw Exception(data['error_description'] ?? err ?? 'GitHub authorization failed');
  }

  // --- User Profile & Quota ---
  Future<({GitHubUserProfile user, List<String> scopes})> fetchCurrentUser({
    String? overrideToken,
  }) async {
    final opts = overrideToken != null
        ? Options(headers: {
            'Accept': 'application/vnd.github+json',
            'Authorization': 'Bearer ${overrideToken.trim()}',
          })
        : await _authOptions();
    final res = await _dio.get<Map<String, dynamic>>(
      'https://api.github.com/user',
      options: opts,
    );
    _captureRateLimit(res.headers);
    final scopesHeader = res.headers.value('x-oauth-scopes') ?? '';
    final scopes = scopesHeader
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return (user: GitHubUserProfile.fromJson(res.data!), scopes: scopes);
  }

  // --- Search & Repo Details ---
  Future<List<RepoItem>> searchRepositories(
    String query, {
    String sort = 'stars',
    int perPage = 24,
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'https://api.github.com/search/repositories',
      queryParameters: {
        'q': query,
        'sort': sort,
        'order': 'desc',
        'per_page': perPage,
        'page': page,
      },
      options: await _authOptions(),
    );
    _captureRateLimit(res.headers);
    final items = (res.data?['items'] as List<dynamic>? ?? const []);
    return items.map((e) => RepoItem.fromGitHubApi(e as Map<String, dynamic>)).toList();
  }

  Future<RepoItem> fetchRepoDetail(String repoId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'https://api.github.com/repos/$repoId',
      options: await _authOptions(),
    );
    _captureRateLimit(res.headers);
    return RepoItem.fromGitHubApi(res.data!);
  }

  Future<List<RepoItem>> fetchOwnerRepos(String login, {int perPage = 20}) async {
    final res = await _dio.get<List<dynamic>>(
      'https://api.github.com/users/$login/repos',
      queryParameters: {
        'sort': 'updated',
        'per_page': perPage,
      },
      options: await _authOptions(),
    );
    _captureRateLimit(res.headers);
    return (res.data ?? const [])
        .map((e) => RepoItem.fromGitHubApi(e as Map<String, dynamic>))
        .toList();
  }

  // --- Star & Following Real GitHub Sync ---
  Future<List<RepoItem>> fetchMyStarredRepos({int perPage = 60}) async {
    final res = await _dio.get<List<dynamic>>(
      'https://api.github.com/user/starred',
      queryParameters: {
        'sort': 'created',
        'direction': 'desc',
        'per_page': perPage,
      },
      options: await _authOptions(),
    );
    _captureRateLimit(res.headers);
    return (res.data ?? const [])
        .map((e) => RepoItem.fromGitHubApi(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> setStarred(String repoId, bool star) async {
    final opts = await _authOptions();
    if (star) {
      final res = await _dio.put<void>(
        'https://api.github.com/user/starred/$repoId',
        options: opts,
      );
      _captureRateLimit(res.headers);
    } else {
      final res = await _dio.delete<void>(
        'https://api.github.com/user/starred/$repoId',
        options: opts,
      );
      _captureRateLimit(res.headers);
    }
  }

  Future<List<String>> fetchMyFollowingLogins({int perPage = 100}) async {
    final res = await _dio.get<List<dynamic>>(
      'https://api.github.com/user/following',
      queryParameters: {'per_page': perPage},
      options: await _authOptions(),
    );
    _captureRateLimit(res.headers);
    return (res.data ?? const [])
        .map((e) => ((e as Map<String, dynamic>)['login'] ?? '').toString().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> setFollowingOwner(String login, bool follow) async {
    final opts = await _authOptions();
    if (follow) {
      final res = await _dio.put<void>(
        'https://api.github.com/user/following/$login',
        options: opts,
      );
      _captureRateLimit(res.headers);
    } else {
      final res = await _dio.delete<void>(
        'https://api.github.com/user/following/$login',
        options: opts,
      );
      _captureRateLimit(res.headers);
    }
  }

  // --- README & Automatic Chinese README Detection ---
  Future<ReadmeFetchBundle> fetchReadmeWithChineseProbe({
    required String owner,
    required String repo,
    required String defaultBranch,
  }) async {
    String original = '';

    // 1. Fetch primary README via raw first (saves REST quota), fallback to GitHub API
    final rawCandidates = [
      'https://raw.githubusercontent.com/$owner/$repo/$defaultBranch/README.md',
      'https://raw.githubusercontent.com/$owner/$repo/$defaultBranch/readme.md',
    ];
    for (final url in rawCandidates) {
      try {
        final res = await _dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
        if (res.statusCode == 200 && (res.data?.trim().isNotEmpty ?? false)) {
          original = res.data!;
          break;
        }
      } catch (_) {}
    }

    if (original.isEmpty) {
      try {
        final res = await _dio.get<Map<String, dynamic>>(
          'https://api.github.com/repos/$owner/$repo/readme',
          options: await _authOptions(),
        );
        _captureRateLimit(res.headers);
        final content = res.data?['content']?.toString();
        if (content != null) {
          original = utf8.decode(base64.decode(content.replaceAll('\n', '')), allowMalformed: true);
        }
      } catch (_) {}
    }

    if (original.isEmpty) {
      throw Exception('无法加载 $owner/$repo 的 README 文档');
    }

    // 2. Probe official Chinese README: link inside primary README first, then standard filenames
    final detectedLinkPath = ReadmePreprocessor.detectChineseReadmePath(original);
    final zhCandidates = <String>{
      ?detectedLinkPath,
      'README_zh.md',
      'README_CN.md',
      'README.zh-CN.md',
      'README-zh.md',
      'README_zh-CN.md',
    }.toList();

    String? zhContent;
    String? zhPath;
    for (final path in zhCandidates) {
      final url = ReadmePreprocessor.resolveAssetUrl(
        path,
        owner: owner,
        repo: repo,
        defaultBranch: defaultBranch,
      );
      try {
        final res = await _dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            sendTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 5),
          ),
        );
        final body = res.data?.trimLeft() ?? '';
        final lowerHead = body.length > 32 ? body.substring(0, 32).toLowerCase() : body.toLowerCase();
        final looksLikeHtml = lowerHead.startsWith('<!doctype') || lowerHead.startsWith('<html');
        if (res.statusCode == 200 && body.length > 60 && !looksLikeHtml) {
          zhContent = res.data!;
          zhPath = path;
          break;
        }
      } catch (_) {}
    }

    return ReadmeFetchBundle(
      originalMarkdown: original,
      chineseMarkdown: zhContent,
      chineseFilePath: zhPath,
    );
  }

  // --- GraphQL Batch Release Radar (40~50 repos per single query) ---

  /// Builds a batched GitHub GraphQL query using field aliases (`r0`, `r1`, ...)
  /// fetching the latest 5 releases per repo so prereleases/drafts can be filtered cleanly.
  static String buildBatchReleasesGraphQLQuery(List<String> repoIds) {
    final buffer = StringBuffer('query GitWanReleaseRadar {\n');
    for (var i = 0; i < repoIds.length; i++) {
      final parts = repoIds[i].split('/');
      if (parts.length != 2) continue;
      final owner = parts[0].replaceAll('"', '');
      final name = parts[1].replaceAll('"', '');
      buffer.writeln('''
  r$i: repository(owner: "$owner", name: "$name") {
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
  }''');
    }
    buffer.writeln('}');
    return buffer.toString();
  }

  /// Parses batched GraphQL response into filtered [ReleaseRadarItem] list.
  /// Filters out `isPrerelease` and `isDraft` by default unless [includePrerelease] is true.
  static List<ReleaseRadarItem> parseBatchReleasesResponse(
    Map<String, dynamic> data, {
    bool includePrerelease = false,
  }) {
    final results = <ReleaseRadarItem>[];
    for (final entry in data.entries) {
      final repoObj = entry.value;
      if (repoObj is! Map<String, dynamic>) continue;
      final repoId = repoObj['nameWithOwner']?.toString();
      if (repoId == null || repoId.isEmpty) continue;
      final nodes =
          (repoObj['releases'] as Map<String, dynamic>?)?['nodes'] as List<dynamic>? ?? const [];
      for (final rawNode in nodes) {
        if (rawNode is! Map<String, dynamic>) continue;
        final isDraft = rawNode['isDraft'] == true;
        final isPre = rawNode['isPrerelease'] == true;
        if (isDraft) continue;
        if (!includePrerelease && isPre) continue;
        results.add(
          ReleaseRadarItem(
            repoId: repoId,
            tagName: (rawNode['tagName'] ?? '').toString(),
            releaseName: (rawNode['name'] ?? rawNode['tagName'] ?? '').toString(),
            body: (rawNode['description'] ?? '').toString(),
            publishedAt: (rawNode['publishedAt'] ?? '').toString(),
            htmlUrl: (rawNode['url'] ?? 'https://github.com/$repoId/releases').toString(),
            isPrerelease: isPre,
            isDraft: isDraft,
          ),
        );
        break; // Keep the latest eligible release for this repo
      }
    }
    results.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return results;
  }

  /// Fetches releases for up to 60+ repos in batches of 45 via GitHub GraphQL API.
  /// Falls back to REST `/repos/{id}/releases/latest` for guest users without token.
  Future<List<ReleaseRadarItem>> fetchBatchReleases(
    List<String> repoIds, {
    bool includePrerelease = false,
    int batchSize = 45,
  }) async {
    if (repoIds.isEmpty) return [];
    final token = await _readToken();

    if (token != null && token.trim().isNotEmpty) {
      final allReleases = <ReleaseRadarItem>[];
      for (var i = 0; i < repoIds.length; i += batchSize) {
        final chunk = repoIds.sublist(i, (i + batchSize).clamp(0, repoIds.length));
        final query = buildBatchReleasesGraphQLQuery(chunk);
        final res = await _dio.post<Map<String, dynamic>>(
          'https://api.github.com/graphql',
          data: {'query': query},
          options: await _authOptions(),
        );
        _captureRateLimit(res.headers);
        final payload = res.data?['data'] as Map<String, dynamic>?;
        if (payload != null) {
          allReleases.addAll(
            parseBatchReleasesResponse(payload, includePrerelease: includePrerelease),
          );
        }
      }
      allReleases.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return allReleases;
    }

    // Guest fallback: fetch top 8 pinned/recent repos via REST so radar still works cleanly
    final fallbackResults = <ReleaseRadarItem>[];
    for (final repoId in repoIds.take(8)) {
      try {
        final res = await _dio.get<Map<String, dynamic>>(
          'https://api.github.com/repos/$repoId/releases/latest',
          options: await _authOptions(),
        );
        _captureRateLimit(res.headers);
        final d = res.data;
        if (d != null && d['draft'] != true && (includePrerelease || d['prerelease'] != true)) {
          fallbackResults.add(
            ReleaseRadarItem(
              repoId: repoId,
              tagName: (d['tag_name'] ?? '').toString(),
              releaseName: (d['name'] ?? d['tag_name'] ?? '').toString(),
              body: (d['body'] ?? '').toString(),
              publishedAt: (d['published_at'] ?? '').toString(),
              htmlUrl: (d['html_url'] ?? 'https://github.com/$repoId/releases').toString(),
              isPrerelease: d['prerelease'] == true,
              isDraft: d['draft'] == true,
            ),
          );
        }
      } catch (_) {}
    }
    fallbackResults.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return fallbackResults;
  }
}
