import 'package:material_ui/material_ui.dart';

class AppTokens {
  static const ink = Color(0xFF1A1F1E);
  static const muted = Color(0xFF5F6A67);
  static const surface = Color(0xFFF7F8F7);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFD9E1DE);
  static const teal = Color(0xFF0F766E);
  static const tealSoft = Color(0xFFE7F3F1);
  static const warn = Color(0xFFB45309);
  static const danger = Color(0xFFB91C1C);
  static const radius = 14.0;
  static const maxWidth = 1100.0;
}

ThemeData buildTheme() {
  final base = ColorScheme.fromSeed(seedColor: AppTokens.teal, surface: AppTokens.surface);
  return ThemeData(
    useMaterial3: true,
    colorScheme: base.copyWith(primary: AppTokens.teal, onSurface: AppTokens.ink),
    scaffoldBackgroundColor: AppTokens.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppTokens.surface,
      foregroundColor: AppTokens.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppTokens.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        side: const BorderSide(color: AppTokens.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppTokens.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTokens.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTokens.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTokens.teal, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppTokens.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppTokens.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTokens.ink,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: AppTokens.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: AppTokens.ink, height: 1.15),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppTokens.ink, height: 1.2),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTokens.ink),
      bodyLarge: TextStyle(fontSize: 16, color: AppTokens.ink, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: AppTokens.muted, height: 1.5),
    ),
  );
}
