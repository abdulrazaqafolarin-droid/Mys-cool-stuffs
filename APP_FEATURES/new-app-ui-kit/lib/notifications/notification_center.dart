import 'package:flutter/foundation.dart';

enum AppNotificationKind { news, event, result, general }

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.kind = AppNotificationKind.general,
    this.deepLink,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final AppNotificationKind kind;
  final String? deepLink;
  bool read;
}

/// In-app notification store. It is deliberately independent of Firebase so
/// the kit builds without `google-services.json`.
///
/// Wire it to FCM like this (see `docs/FCM_SETUP.md`):
/// ```dart
/// FirebaseMessaging.onMessage.listen((m) => center.handleRemoteMessage({
///   'notification': m.notification?.toMap(),
///   'data': m.data,
/// }));
/// ```
class NotificationCenter extends ChangeNotifier {
  final List<AppNotification> _items = [];

  List<AppNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((item) => !item.read).length;

  void add(AppNotification notification) {
    _items.insert(0, notification);
    notifyListeners();
  }

  void markRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    if (_items[index].read) return;
    _items[index].read = true;
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (final item in _items) {
      if (!item.read) {
        item.read = true;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void remove(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != before) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Normalises an FCM message map into an [AppNotification].
  ///
  /// Supported payload:
  /// ```json
  /// {"notification":{"title":"...","body":"..."},
  ///  "data":{"type":"news","id":"123","url":"https://..."}}
  /// ```
  void handleRemoteMessage(Map<String, dynamic> message) {
    final rawData = message['data'];
    final data = <String, String>{};
    if (rawData is Map) {
      rawData.forEach((key, value) => data['$key'] = '$value');
    }
    final rawNotification = message['notification'];
    final notification = rawNotification is Map
        ? Map<String, dynamic>.from(rawNotification)
        : const <String, dynamic>{};

    final title = (notification['title'] ?? data['title'] ?? 'MySchool')
        .toString();
    final body = (notification['body'] ?? data['body'] ?? '').toString();
    if (title.isEmpty && body.isEmpty) return;

    add(
      AppNotification(
        id: data['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        receivedAt: DateTime.now(),
        kind: _kindFrom(data['type']),
        deepLink: data['url'] ?? data['link'],
      ),
    );
  }

  static AppNotificationKind _kindFrom(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'news':
      case 'blog':
        return AppNotificationKind.news;
      case 'event':
      case 'events':
        return AppNotificationKind.event;
      case 'result':
      case 'exam':
        return AppNotificationKind.result;
      default:
        return AppNotificationKind.general;
    }
  }
}
