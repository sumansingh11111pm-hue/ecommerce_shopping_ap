import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF0866E8);
  static const Color primaryDark = Color(0xFF064DB0);
  static const Color secondary = Color(0xFF102D50);

  // Background and surface
  static const Color background = Color(0xFFF4F8FC);
  static const Color surface = Colors.white;

  // Text colors
  static const Color textPrimary = Color(0xFF172033);
  static const Color textSecondary = Color(0xFF687386);

  // Status colors
  static const Color success = Color(0xFF16834A);
  static const Color error = Color(0xFFD93636);
  static const Color warning = Color(0xFFFFA726);

  // Other colors
  static const Color border = Color(0xFFE0E7F0);
  static const Color discount = Color(0xFFE53935);
  static const Color rating = Color(0xFFFFB300);

  // Compatibility with existing screens
  static const Color primaryColor = primary;
  static const Color backgroundColor = background;
}
