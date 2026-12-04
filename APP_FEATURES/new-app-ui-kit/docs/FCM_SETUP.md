# FCM wiring (optional)

The kit intentionally does not depend on Firebase, so it builds without
`google-services.json`. In the real 8.2.2 app, push is provided by
`firebase_messaging` and these manifest entries are present:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="com.google.android.c2dm.permission.RECEIVE"/>

<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/ic_notification"/>
<meta-data
    android:name="com.google.firebase.messaging.default_notification_color"
    android:resource="@color/colorPrimary"/>
<meta-data
    android:name="firebase_messaging_auto_init_enabled"
    android:value="false"/>
```

## 1. Add dependencies

```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_messaging: ^15.1.3
```

Add `google-services.json` to `android/app/` and the Google Services Gradle plugin, then:

```dart
await Firebase.initializeApp();
// 8.2.2 sets firebase_messaging_auto_init_enabled=false.
await FirebaseMessaging.instance.setAutoInitEnabled(true);
```

Analytics collection is also disabled by manifest metadata; enable it separately only if
your privacy policy allows it.

## 2. Request the Android 13+ permission

```dart
final messaging = FirebaseMessaging.instance;
await messaging.requestPermission(alert: true, badge: true, sound: true);
```

## 3. Feed the centre

```dart
final center = NotificationCenter();

FirebaseMessaging.onMessage.listen((message) {
  center.handleRemoteMessage({
    'notification': message.notification?.toMap(),
    'data': message.data,
  });
});

FirebaseMessaging.onMessageOpenedApp.listen((message) {
  center.handleRemoteMessage({
    'notification': message.notification?.toMap(),
    'data': message.data,
  });
  final url = message.data['url'];
  if (url != null) {
    navigatorKey.currentState?.push(MaterialPageRoute(
      builder: (_) => NewsDetailScreen(
        item: FeedItem(
          title: message.notification?.title ?? 'MySchool',
          url: url,
          kind: FeedKind.news,
        ),
      ),
    ));
  }
});
```

## 4. Suggested topics

| Topic | When |
|---|---|
| `news` | new blog post |
| `events` | new event / exam date |
| `results` | result released |
| `all` | broadcast |

Subscribe/unsubscribe:

```dart
await messaging.subscribeToTopic('news');
await messaging.subscribeToTopic('events');
```

## 5. Payload

```json
{
  "notification": {
    "title": "JAMB announces UTME dates",
    "body": "Registration, mock and main exams"
  },
  "data": {
    "type": "news",
    "id": "12345",
    "url": "https://myschool.ng/blog/..."
  }
}
```

`NotificationCenter.handleRemoteMessage` maps `type` to `AppNotificationKind` and stores
`url` as `deepLink`, which `NotificationsScreen` opens in `NewsDetailScreen`.
