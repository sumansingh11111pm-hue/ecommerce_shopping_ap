
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider extends ChangeNotifier {
  String _name = 'ShopEasy User';
  String _email = 'user@example.com';
  String _phone = '';

  static const String _nameKey = 'shopeasy_profile_name';
  static const String _emailKey = 'shopeasy_profile_email';
  static const String _phoneKey = 'shopeasy_profile_phone';

  static const String _authNameKey = 'shopeasy_auth_name';
  static const String _authEmailKey = 'shopeasy_auth_email';

  bool _isLoaded = false;

  String get name => _name;
  String get email => _email;
  String get phone => _phone;

  Future<void> loadProfile() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Profile details ko preference dein.
      // Agar profile details save nahi hain, Signup/Login ki details use karein.
      _name = prefs.getString(_nameKey) ??
          prefs.getString(_authNameKey) ??
          'ShopEasy User';

      _email = prefs.getString(_emailKey) ??
          prefs.getString(_authEmailKey) ??
          'user@example.com';

      _phone = prefs.getString(_phoneKey) ?? '';

      // Signup se aayi details ko profile keys mein bhi save karein.
      await prefs.setString(_nameKey, _name);
      await prefs.setString(_emailKey, _email);
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();

    if (cleanName.isEmpty || cleanEmail.isEmpty) {
      throw ArgumentError('Name and email cannot be empty.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, cleanName);
    await prefs.setString(_emailKey, cleanEmail);
    await prefs.setString(_phoneKey, phone.trim());

    _name = cleanName;
    _email = cleanEmail;
    _phone = phone.trim();
    _isLoaded = true;

    notifyListeners();
  }
}
