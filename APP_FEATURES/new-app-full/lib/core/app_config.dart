/// Configuration for the reusable MySchool app.
///
/// Demo mode is the default so the app runs without the live backend or any
/// third-party credentials. Build with real mode using:
///
/// ```bash
/// flutter run --dart-define=DEMO=false
/// flutter build apk --dart-define=DEMO=false \
///   --dart-define=API_BASE=https://myschool.ng
/// ```
class AppConfig {
  AppConfig._();

  /// True by default: every feature uses local demo data.
  static const bool demoMode = bool.fromEnvironment(
    'DEMO',
    defaultValue: true,
  );

  /// The old app used `http://myschool.ng/`; 8.2.2 bundles the ISRG Root X1
  /// certificate, so HTTPS is the safe default.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://myschool.ng',
  );

  static const String source = 'mobile';
  static const String deviceType = 'mobile';
  static const Duration requestTimeout = Duration(seconds: 20);

  // Recovered endpoints (API_CONTRACT.md).
  static const String login = '/api/members/login/';
  static const String register = '/api/members/register/';
  static const String validateCode = '/api/app/validate_code';
  static const String profile = '/api/members/profile/';
  static const String editProfile = '/api/members/edit_profile';
  static const String news = '/api/blog';
  static const String events = '/api/events';
  static const String pmUnread = '/api/members/pm/notification_count/';
  static const String faqNotification =
      '/api/questions/change_notification_status';
  static const String postResult = '/api/classroom/exam_result';
  static const String ranking = '/api/classroom/exam_ranking';
  static const String orders = '/api/app/order_info';
  static const String paymentConfig = '/api/orders/payment_config';

  /// Feature flags. External providers stay off until credentials are added.
  static const bool googleSignInEnabled = bool.fromEnvironment(
    'GOOGLE_SIGN_IN',
    defaultValue: false,
  );
  static const bool appleSignInEnabled = bool.fromEnvironment(
    'APPLE_SIGN_IN',
    defaultValue: false,
  );
  static const bool biometricsEnabled = bool.fromEnvironment(
    'BIOMETRICS',
    defaultValue: false,
  );
  static const bool pushEnabled = bool.fromEnvironment(
    'PUSH',
    defaultValue: false,
  );
}
