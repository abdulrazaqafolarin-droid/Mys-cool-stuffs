import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/auth_models.dart';

/// Persists the signed-in user, theme choice and a stable demo device id.
///
/// The real app hashes the Android ID; reuse `device_info_plus` or a platform
/// channel if you need the exact value. The generated id is stable per install.
class SessionStore {
  static const _userKey = 'myschool.user';
  static const _themeKey = 'myschool.theme';
  static const _notificationsKey = 'myschool.notifications';
  static const _deviceKey = 'myschool.device_id';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('SessionStore.init() must be called first.');
    }
    return prefs;
  }

  AppUser? readUser() {
    final raw = _store.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeUser(AppUser user) =>
      _store.setString(_userKey, user.toJsonString());

  Future<void> clearUser() => _store.remove(_userKey);

  ThemeMode readThemeMode() {
    switch (_store.getString(_themeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> writeThemeMode(ThemeMode mode) =>
      _store.setString(_themeKey, mode.name);

  bool readNotificationsEnabled() => _store.getBool(_notificationsKey) ?? true;

  Future<void> writeNotificationsEnabled(bool enabled) =>
      _store.setBool(_notificationsKey, enabled);

  String deviceId() {
    final existing = _store.getString(_deviceKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = 'ms-${DateTime.now().millisecondsSinceEpoch}-'
        '${random.nextInt(1 << 32).toRadixString(16)}';
    _store.setString(_deviceKey, id);
    return id;
  }
}
