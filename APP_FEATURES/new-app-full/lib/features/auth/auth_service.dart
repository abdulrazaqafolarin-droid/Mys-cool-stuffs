import '../../core/api_client.dart';
import '../../core/app_config.dart';
import '../../core/session.dart';
import 'auth_models.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RegisterRequest {
  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.username,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String username;
  final String password;
}

abstract class AuthService {
  bool get isDemo;

  Future<AppUser> login(String username, String password);

  Future<AppUser> register(RegisterRequest request);

  Future<AppUser> activate(AppUser user, String code);

  Future<void> logout();
}

/// Local implementation used when `DEMO=true` (the default).
///
/// Any non-empty username/password works. The activation code is `123456`.
class DemoAuthService implements AuthService {
  DemoAuthService(this._session);

  final SessionStore _session;

  @override
  bool get isDemo => true;

  @override
  Future<AppUser> login(String username, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (username.trim().isEmpty || password.isEmpty) {
      throw AuthException('Enter your username and password.');
    }
    final user = AppUser(
      id: 1001,
      firstName: 'Demo',
      lastName: 'Student',
      username: username.trim(),
      email: 'demo@myschool.local',
      phone: '08000000000',
      activated: true,
      displayName: 'Demo Student',
    );
    await _session.writeUser(user);
    return user;
  }

  @override
  Future<AppUser> register(RegisterRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (request.username.trim().isEmpty || request.password.isEmpty) {
      throw AuthException('Enter a username and password.');
    }
    final user = AppUser(
      id: 1002,
      firstName: request.firstName,
      lastName: request.lastName,
      username: request.username.trim(),
      email: request.email,
      phone: request.phone,
      activated: false,
      displayName: '${request.firstName} ${request.lastName}'.trim(),
    );
    await _session.writeUser(user);
    return user;
  }

  @override
  Future<AppUser> activate(AppUser user, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (code.trim() != '123456') {
      throw AuthException('Invalid demo code. Use 123456.');
    }
    final updated = user.copyWith(activated: true);
    await _session.writeUser(updated);
    return updated;
  }

  @override
  Future<void> logout() => _session.clearUser();
}

/// Live implementation of the recovered 4.0.2 endpoints.
class HttpAuthService implements AuthService {
  HttpAuthService({required ApiClient api, required SessionStore session})
      : _api = api,
        _session = session;

  final ApiClient _api;
  final SessionStore _session;

  @override
  bool get isDemo => false;

  @override
  Future<AppUser> login(String username, String password) async {
    final data = await _api.getObject(AppConfig.login, {
      'username': username.trim(),
      'password': password,
      'device_id': _session.deviceId(),
      'source': AppConfig.source,
    });
    final rawUser = data['user'];
    if (rawUser is! Map) {
      throw AuthException('Login succeeded but no user was returned.');
    }
    final user = AppUser.fromLoginJson(Map<String, dynamic>.from(rawUser));
    await _session.writeUser(user);
    return user;
  }

  @override
  Future<AppUser> register(RegisterRequest request) async {
    final data = await _api.getObject(AppConfig.register, {
      'first_name': request.firstName,
      'last_name': request.lastName,
      'email': request.email,
      'phone': request.phone,
      'username': request.username.trim(),
      'password': request.password,
      'source': AppConfig.source,
    });
    final user = AppUser(
      id: int.tryParse(data['user_id']?.toString() ?? '') ?? 0,
      firstName: request.firstName,
      lastName: request.lastName,
      username: request.username.trim(),
      email: request.email,
      phone: request.phone,
      activated: false,
      displayName: '${request.firstName} ${request.lastName}'.trim(),
    );
    await _session.writeUser(user);
    return user;
  }

  @override
  Future<AppUser> activate(AppUser user, String code) async {
    await _api.getData(AppConfig.validateCode, {
      'activation_code': code.trim(),
      'user_id': '${user.id}',
      'device_id': _session.deviceId(),
      'source': AppConfig.source,
    });
    final updated = user.copyWith(activated: true);
    await _session.writeUser(updated);
    return updated;
  }

  @override
  Future<void> logout() => _session.clearUser();
}
