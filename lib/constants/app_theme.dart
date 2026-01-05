import 'package:flutter/material.dart';

class AppTheme {
  // Telkom University Brand Colors
  static const Color telkomRed = Color(0xFFE31E24);
  static const Color telkomRedDark = Color(0xFFC41E24);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  
  // Chat Colors
  static const Color userMessageColor = telkomRed;
  static const Color botMessageColor = Color(0xFFE5E5EA);
  static const Color userMessageTextColor = Colors.white;
  static const Color botMessageTextColor = Colors.black87;
  
  // Material Theme
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: telkomRed,
      scaffoldBackgroundColor: backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: telkomRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: telkomRed,
        primary: telkomRed,
        secondary: telkomRedDark,
      ),
      useMaterial3: true,
    );
  }
}
