
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String _loggedInKey = 'shopeasy_logged_in';
  static const String _nameKey = 'shopeasy_auth_name';
  static const String _emailKey = 'shopeasy_auth_email';
  static const String _passwordKey = 'shopeasy_auth_password';

  bool _isLoggedIn = false;
  bool _isLoaded = false;

  String _name = '';
  String _email = '';

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoaded => _isLoaded;
  String get name => _name;
  String get email => _email;

  // Load saved login details
  Future<void> loadAuth() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      _isLoggedIn = prefs.getBool(_loggedInKey) ?? false;
      _name = prefs.getString(_nameKey) ?? '';
      _email = prefs.getString(_emailKey) ?? '';
    } catch (e) {
      debugPrint('Error loading auth: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  // Signup
  Future<String?> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanEmail.isEmpty || password.length < 6) {
      return 'Please enter valid details. Password must be 6+ characters.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      return 'Please enter a valid email address.';
    }

    final existingEmail = prefs.getString(_emailKey);

    if (existingEmail != null &&
        existingEmail.toLowerCase() == cleanEmail) {
      return 'An account with this email already exists.';
    }

    await prefs.setString(_nameKey, cleanName);
    await prefs.setString(_emailKey, cleanEmail);
    await prefs.setString(_passwordKey, password);
    await prefs.setBool(_loggedInKey, true);

    _name = cleanName;
    _email = cleanEmail;
    _isLoggedIn = true;
    _isLoaded = true;

    notifyListeners();
    return null;
  }

  // Login
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);

    if (savedEmail == null || savedPassword == null) {
      return 'Account not found. Please sign up first.';
    }

    if (savedEmail != email.trim().toLowerCase() ||
        savedPassword != password) {
      return 'Invalid email or password.';
    }

    _name = prefs.getString(_nameKey) ?? '';
    _email = savedEmail;
    _isLoggedIn = true;
    _isLoaded = true;

    await prefs.setBool(_loggedInKey, true);

    notifyListeners();
    return null;
  }

  // NEW: Update account name and email from Edit Profile
  Future<void> updateAccountDetails({
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanEmail.isEmpty) {
      throw ArgumentError('Name and email cannot be empty.');
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw ArgumentError('Please enter a valid email address.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, cleanName);
    await prefs.setString(_emailKey, cleanEmail);

    _name = cleanName;
    _email = cleanEmail;

    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_loggedInKey, false);

    _isLoggedIn = false;

    notifyListeners();
  }
}
