import 'package:flutter/material.dart';

import 'data/news_repository.dart';
import 'design/app_theme.dart';
import 'notifications/notification_center.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Run against the live CMS with:
  //   flutter run --dart-define=DEMO=false
  const demo = bool.fromEnvironment('DEMO', defaultValue: true);

  final repository = NewsRepository(demo ? DemoNewsApi() : HttpNewsApi());

  final notifications = NotificationCenter()
    ..add(
      AppNotification(
        id: 'seed-1',
        title: 'JAMB announces UTME dates',
        body: 'Registration, mock and main exams — see the full timetable.',
        receivedAt: DateTime.now().subtract(const Duration(hours: 2)),
        kind: AppNotificationKind.news,
        deepLink: 'https://myschool.ng/',
      ),
    )
    ..add(
      AppNotification(
        id: 'seed-2',
        title: 'Your JAMB score is ready',
        body: 'You scored 372. Tap to view your performance breakdown.',
        receivedAt: DateTime.now().subtract(const Duration(days: 1)),
        kind: AppNotificationKind.result,
      ),
    );

  runApp(MySchoolApp(repository: repository, notifications: notifications));
}

class MySchoolApp extends StatelessWidget {
  const MySchoolApp({
    super.key,
    required this.repository,
    required this.notifications,
  });

  final NewsRepository repository;
  final NotificationCenter notifications;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MySchool UI Kit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeScreen(repository: repository, notifications: notifications),
    );
  }
}
