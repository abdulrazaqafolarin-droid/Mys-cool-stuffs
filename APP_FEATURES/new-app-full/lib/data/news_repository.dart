import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/news_item.dart';

class NewsException implements Exception {
  NewsException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Network boundary. Swap for a fake in tests or for another backend.
abstract class NewsApi {
  Future<List<FeedItem>> fetchNews();
  Future<List<FeedItem>> fetchEvents();
}

/// Live implementation matching the recovered MySchool contract:
///   GET /api/blog?tag=latest_posts&limit=25
///   GET /api/events?tag=events&limit=25
///
/// The 4.0.2 app used `http://myschool.ng`; 8.2.2 bundles the ISRG Root X1
/// certificate, so HTTPS is the safe default. Change [baseUrl] if needed.
class HttpNewsApi implements NewsApi {
  HttpNewsApi({
    this.baseUrl = 'https://myschool.ng',
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<List<FeedItem>> fetchNews() =>
      _get('/api/blog', {'tag': 'latest_posts', 'limit': '25'}, FeedKind.news);

  @override
  Future<List<FeedItem>> fetchEvents() =>
      _get('/api/events', {'tag': 'events', 'limit': '25'}, FeedKind.event);

  Future<List<FeedItem>> _get(
    String path,
    Map<String, String> query,
    FeedKind kind,
  ) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: {...query, 'device_type': 'mobile', 'source': 'mobile'},
    );

    late final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw NewsException('The request timed out. Please try again.');
    } catch (_) {
      throw NewsException('No internet connection.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NewsException('Server error (${response.statusCode}).');
    }

    late final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw NewsException('Unexpected response from the server.');
    }

    final data = _unwrap(decoded);
    if (data is! List) {
      throw NewsException('The server returned an unexpected shape.');
    }

    return data
        .whereType<Map>()
        .map((row) => FeedItem.fromJson(Map<String, dynamic>.from(row), kind))
        .where((item) => item.url.isNotEmpty)
        .toList(growable: false);
  }

  /// Accepts `{status, data: [...]}`, `{data: {posts: [...]}}`, or a bare array.
  static dynamic _unwrap(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      final data = decoded['data'];
      if (data is List) return data;
      if (data is Map) {
        for (final key in const ['posts', 'news', 'events', 'items', 'list']) {
          final value = data[key];
          if (value is List) return value;
        }
      }
      for (final key in const ['posts', 'news', 'events', 'items', 'list']) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    return null;
  }
}

/// Repository with a tiny in-memory cache so Home, News and Updates can share
/// one fetch. Call [refresh] for pull-to-refresh.
class NewsRepository {
  NewsRepository(this._api);

  final NewsApi _api;
  final Map<FeedKind, List<FeedItem>> _cache = {};

  Future<List<FeedItem>> news({bool refresh = false}) =>
      _load(FeedKind.news, refresh);

  Future<List<FeedItem>> events({bool refresh = false}) =>
      _load(FeedKind.event, refresh);

  Future<List<FeedItem>> combined({bool refresh = false}) async {
    final results = await Future.wait([
      news(refresh: refresh),
      events(refresh: refresh),
    ]);
    final items = [...results[0], ...results[1]]..sort((a, b) {
        final ad = a.date?.millisecondsSinceEpoch ?? 0;
        final bd = b.date?.millisecondsSinceEpoch ?? 0;
        return bd.compareTo(ad);
      });
    return items;
  }

  Future<List<FeedItem>> _load(FeedKind kind, bool refresh) async {
    if (!refresh && _cache.containsKey(kind)) return _cache[kind]!;
    final items = kind == FeedKind.news
        ? await _api.fetchNews()
        : await _api.fetchEvents();
    _cache[kind] = items;
    return items;
  }

  void invalidate() => _cache.clear();
}

/// Offline/demo data used when `--dart-define=DEMO=true` (the default) so the
/// kit runs without the live API.
class DemoNewsApi implements NewsApi {
  @override
  Future<List<FeedItem>> fetchNews() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    return [
      FeedItem(
        id: 'demo-1',
        kind: FeedKind.news,
        title:
            'JAMB announces dates for UTME registration, mock and main exams',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(hours: 2)),
      ),
      FeedItem(
        id: 'demo-2',
        kind: FeedKind.news,
        title:
            'How to choose the right institution and course for your JAMB score',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(days: 1)),
      ),
      FeedItem(
        id: 'demo-3',
        kind: FeedKind.news,
        title:
            'Post-UTME screening: documents you must upload before the deadline',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  @override
  Future<List<FeedItem>> fetchEvents() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final now = DateTime.now();
    return [
      FeedItem(
        id: 'event-1',
        kind: FeedKind.event,
        title: 'JAMB UTME 2026 registration closes',
        url: 'https://myschool.ng/',
        date: now.add(const Duration(days: 5)),
      ),
      FeedItem(
        id: 'event-2',
        kind: FeedKind.event,
        title: 'WAEC result release and certificate collection',
        url: 'https://myschool.ng/',
        date: now.add(const Duration(days: 14)),
      ),
    ];
  }
}
