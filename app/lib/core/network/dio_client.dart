import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config/app_config.dart';
import '../storage/preferences_service.dart';

/// Rewrites an image URL using the user's configured acceleration proxy template.
/// Supports `{url}` (raw URL) and `{encoded_url}` (URI-encoded URL) placeholders,
/// or prefixing if no placeholder is specified.
String rewriteImageUrl(String url, String template) {
  final trimmed = template.trim();
  if (trimmed.isEmpty || url.isEmpty) return url;
  if (trimmed.contains('{encoded_url}')) {
    return trimmed.replaceAll('{encoded_url}', Uri.encodeComponent(url));
  }
  if (trimmed.contains('{url}')) {
    return trimmed.replaceAll('{url}', url);
  }
  final prefix = trimmed.endsWith('/') ? trimmed : '$trimmed/';
  return '$prefix$url';
}

/// Builds a configured Dio instance honoring system proxy by default and optional
/// in-app custom proxy override (`http://host:port` or `host:port`).
Dio createConfiguredDio({
  String customProxyAddress = '',
  Duration connectTimeout = const Duration(seconds: 12),
  Duration receiveTimeout = const Duration(seconds: 20),
}) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: const {
        'User-Agent': 'GitWan-App/1.0 (Flutter)',
      },
    ),
  );

  final proxy = customProxyAddress.trim();
  if (proxy.isNotEmpty) {
    final normalized = proxy
        .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^socks5h?://', caseSensitive: false), '');
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (uri) => 'PROXY $normalized; DIRECT';
        return client;
      },
    );
  }
  return dio;
}

class FeedFetchResult {
  final dynamic data;
  final String rawText;
  final String sourceBaseUrl;
  final int latencyMs;

  const FeedFetchResult({
    required this.data,
    required this.rawText,
    required this.sourceBaseUrl,
    required this.latencyMs,
  });
}

/// Fetches static JSON files with seamless 5-second timeout fallback across:
/// Custom Feed URL -> GitHub Pages -> jsDelivr -> raw.githubusercontent.com.
class MultiSourceFeedClient {
  MultiSourceFeedClient({
    required Dio dio,
    required AppSettings Function() readSettings,
  })  : _dio = dio,
        _readSettings = readSettings;

  final Dio _dio;
  final AppSettings Function() _readSettings;
  String? _lastHealthyBase;

  String? get lastHealthySource => _lastHealthyBase;

  List<String> _orderedSources() {
    final sources = List<String>.from(_readSettings().orderedFeedSources);
    if (_lastHealthyBase != null && sources.contains(_lastHealthyBase)) {
      sources.remove(_lastHealthyBase);
      sources.insert(0, _lastHealthyBase!);
    }
    return sources;
  }

  Future<FeedFetchResult> fetchJson(String relativePath) async {
    final cleanPath = relativePath.replaceFirst(RegExp(r'^/+'), '');
    final sources = _orderedSources();
    Object? lastError;

    for (final base in sources) {
      final url = '$base/$cleanPath';
      final sw = Stopwatch()..start();
      try {
        final res = await _dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            sendTimeout: AppConfig.feedSourceTimeout,
            receiveTimeout: AppConfig.feedSourceTimeout,
          ),
        );
        sw.stop();
        final body = res.data ?? '';
        if (res.statusCode == 200 && body.trim().isNotEmpty && !body.trimLeft().startsWith('<')) {
          _lastHealthyBase = base;
          return FeedFetchResult(
            data: body,
            rawText: body,
            sourceBaseUrl: base,
            latencyMs: sw.elapsedMilliseconds,
          );
        }
      } catch (e) {
        sw.stop();
        lastError = e;
      }
    }

    throw DioException(
      requestOptions: RequestOptions(path: cleanPath),
      error: lastError ?? 'All static feed sources failed for $cleanPath',
      type: DioExceptionType.connectionError,
    );
  }

  /// Tests latency of each configured feed source by requesting `manifest.json`.
  Future<Map<String, int?>> pingAllSources() async {
    final results = <String, int?>{};
    for (final base in _readSettings().orderedFeedSources) {
      final sw = Stopwatch()..start();
      try {
        final res = await _dio.get<String>(
          '$base/manifest.json',
          options: Options(
            responseType: ResponseType.plain,
            sendTimeout: AppConfig.feedSourceTimeout,
            receiveTimeout: AppConfig.feedSourceTimeout,
          ),
        );
        sw.stop();
        if (res.statusCode == 200 && (res.data?.trimLeft().startsWith('{') ?? false)) {
          results[base] = sw.elapsedMilliseconds;
        } else {
          results[base] = null;
        }
      } catch (_) {
        results[base] = null;
      }
    }
    return results;
  }
}
