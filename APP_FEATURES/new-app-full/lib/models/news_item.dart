/// Feed model shared by the News and Events tabs.
///
/// The live CMS has historically returned slightly different key names for
/// news and events, so the parser is tolerant:
///   news  -> title, date_posted, url
///   event -> title, event_date, news_url
library;

enum FeedKind { news, event }

class FeedItem {
  const FeedItem({
    required this.title,
    required this.url,
    required this.kind,
    this.date,
    this.imageUrl,
    this.excerpt,
    this.id,
  });

  final String title;
  final String url;
  final FeedKind kind;
  final DateTime? date;
  final String? imageUrl;
  final String? excerpt;
  final String? id;

  bool get isEvent => kind == FeedKind.event;

  String get dateKey => isEvent ? 'event_date' : 'date_posted';

  factory FeedItem.fromJson(Map<String, dynamic> json, FeedKind kind) {
    final rawUrl = _firstString(json, const [
      'url',
      'news_url',
      'link',
      'permalink',
    ]);
    return FeedItem(
      id: _firstString(json, const ['id', 'post_id', 'news_id']),
      title:
          _firstString(json, const ['title', 'name', 'heading']) ?? 'Untitled',
      url: rawUrl ?? '',
      kind: kind,
      date: _parseDate(
        _firstValue(json, const [
          'date_posted',
          'event_date',
          'date',
          'published_at',
          'created_at',
        ]),
      ),
      imageUrl: _firstString(json, const [
        'image',
        'photo',
        'thumbnail',
        'featured_image',
        'image_url',
      ]),
      excerpt: _firstString(json, const [
        'excerpt',
        'summary',
        'description',
        'content',
      ]),
    );
  }

  static dynamic _firstValue(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value != '') return value;
    }
    return null;
  }

  static String? _firstString(Map<String, dynamic> json, List<String> keys) {
    final value = _firstValue(json, keys);
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is int) {
      // Accept both seconds and milliseconds since epoch.
      final ms = value > 100000000000 ? value : value * 1000;
      return DateTime.fromMillisecondsSinceEpoch(ms);
    }
    if (value is double) return _parseDate(value.toInt());
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    final asInt = int.tryParse(text);
    if (asInt != null) return _parseDate(asInt);
    return DateTime.tryParse(text.replaceFirst(' ', 'T'));
  }
}
