import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthService {
  static const _key = 'registered_users';

  static Future<List<Map<String, dynamic>>> _users() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<String?> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final users = await _users();
    final e = email.trim().toLowerCase();
    final p = phone.trim();

    if (users.any((u) => u['email'] == e)) {
      return 'This email is already registered';
    }
    if (users.any((u) => u['phone'] == p)) {
      return 'This phone number is already registered';
    }

    users.add({
      'name': name.trim(),
      'email': e,
      'phone': p,
      'password': password,
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(users));
    return null;
  }

  /// [id] can be email or phone. Returns error message, or null on success.
  static Future<String?> login({
    required String id,
    required String password,
  }) async {
    final users = await _users();
    final v = id.trim().toLowerCase();

    final match = users.where((u) => u['email'] == v || u['phone'] == v);
    if (match.isEmpty) return 'No account found. Please sign up first';
    if (match.first['password'] != password) return 'Incorrect password';
    return null;
  }
}
