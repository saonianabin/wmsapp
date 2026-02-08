import 'package:flutter/material.dart';

enum AppThemeStyle { industrial, modern }

class AppTheme {
  static ThemeData industrialTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF355070),
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: 1,
      ),
    );
  }

  static ThemeData modernTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00A896),
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF7F9FB),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: 1,
      ),
    );
  }
}
