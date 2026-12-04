import 'dart:convert';

/// User shape returned by `/api/members/login/`.
class AppUser {
  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.phone,
    required this.activated,
    this.displayName = '',
    this.avatarUrl = '',
  });

  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String phone;
  final bool activated;
  final String displayName;
  final String avatarUrl;

  String get name {
    if (displayName.trim().isNotEmpty) return displayName.trim();
    final full = '$firstName $lastName'.trim();
    return full.isEmpty ? username : full;
  }

  String get initials {
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return _firstLetter(parts.first);
    return '${_firstLetter(parts.first)}${_firstLetter(parts.last)}';
  }

  static String _firstLetter(String value) =>
      value.isEmpty ? '?' : value.substring(0, 1).toUpperCase();

  AppUser copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? username,
    String? email,
    String? phone,
    bool? activated,
    String? displayName,
    String? avatarUrl,
  }) {
    return AppUser(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      activated: activated ?? this.activated,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  factory AppUser.fromLoginJson(Map<String, dynamic> json) {
    return AppUser(
      id: _asInt(json['id']),
      firstName: _asString(json['first_name']),
      lastName: _asString(json['last_name']),
      username: _asString(json['username']),
      email: _asString(json['email']),
      phone: _asString(json['phone']),
      activated: _asBool(json['is_activated']),
      displayName: _asString(json['display_name']),
      avatarUrl: _asString(json['image'] ?? json['avatar']),
    );
  }

  factory AppUser.fromJson(String raw) {
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    return AppUser(
      id: _asInt(map['id']),
      firstName: _asString(map['first_name']),
      lastName: _asString(map['last_name']),
      username: _asString(map['username']),
      email: _asString(map['email']),
      phone: _asString(map['phone']),
      activated: _asBool(map['is_activated']),
      displayName: _asString(map['display_name']),
      avatarUrl: _asString(map['image']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'username': username,
        'email': email,
        'phone': phone,
        'is_activated': activated,
        'display_name': displayName,
        'image': avatarUrl,
      };

  String toJsonString() => jsonEncode(toJson());

  static String _asString(dynamic value) => value?.toString() ?? '';

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().toLowerCase();
    return text == '1' || text == 'true';
  }
}
