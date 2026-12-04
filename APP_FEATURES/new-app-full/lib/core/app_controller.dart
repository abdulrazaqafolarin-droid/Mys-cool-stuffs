import 'package:flutter/material.dart';

import '../data/news_repository.dart';
import '../notifications/notification_center.dart';
import 'api_client.dart';
import 'app_config.dart';
import 'session.dart';
import '../features/auth/auth_models.dart';
import '../features/auth/auth_service.dart';
import '../features/exams/exam_repository.dart';

/// Owns the session, theme, news repository and notification centre.
class AppController extends ChangeNotifier {
  AppController({
    required this.session,
    required this.auth,
    required this.news,
    required this.exams,
    required this.notifications,
    required this.themeMode,
    required this.notificationsEnabled,
    this.user,
  });

  final SessionStore session;
  final AuthService auth;
  final NewsRepository news;
  final ExamRepository exams;
  final NotificationCenter notifications;

  AppUser? user;
  ThemeMode themeMode;
  bool notificationsEnabled;

  bool get isSignedIn => user != null;
  bool get isDemo => auth.isDemo;

  static Future<AppController> create() async {
    final session = SessionStore();
    await session.init();

    final auth = AppConfig.demoMode
        ? DemoAuthService(session)
        : HttpAuthService(api: ApiClient(), session: session);

    final news = AppConfig.demoMode
        ? NewsRepository(DemoNewsApi())
        : NewsRepository(HttpNewsApi(baseUrl: AppConfig.baseUrl));

    final notifications = NotificationCenter();
    if (AppConfig.demoMode) {
      notifications.add(
        AppNotification(
          id: 'demo-welcome',
          title: 'Welcome to MySchool',
          body: 'Your dashboard, exams and news are ready.',
          receivedAt: DateTime.now().subtract(const Duration(minutes: 20)),
        ),
      );
      notifications.add(
        AppNotification(
          id: 'demo-jamb',
          title: 'JAMB UTME registration closes soon',
          body: 'Complete your registration before the deadline.',
          receivedAt: DateTime.now().subtract(const Duration(hours: 3)),
          kind: AppNotificationKind.event,
          deepLink: 'https://myschool.ng/',
        ),
      );
    }

    return AppController(
      session: session,
      auth: auth,
      news: news,
      exams: DemoExamRepository(),
      notifications: notifications,
      themeMode: session.readThemeMode(),
      notificationsEnabled: session.readNotificationsEnabled(),
      user: session.readUser(),
    );
  }

  Future<void> signIn(AppUser value) async {
    user = value;
    await session.writeUser(value);
    notifyListeners();
  }

  Future<void> updateUser(AppUser value) async {
    user = value;
    await session.writeUser(value);
    notifyListeners();
  }

  Future<void> signOut() async {
    await auth.logout();
    user = null;
    notifications.clear();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await session.writeThemeMode(mode);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled = enabled;
    await session.writeNotificationsEnabled(enabled);
    notifyListeners();
  }
}
