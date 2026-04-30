import 'package:flutter/material.dart';

/// Palette de couleurs FlowZone
class AppColors {
  // ── Primaires ─────────────────────────────────────────────────
  static const primary = Color(0xFF6C63FF);       // Violet signature
  static const primaryLight = Color(0xFF9D97FF);
  static const primaryDark = Color(0xFF4A42CC);

  // ── Accent gamification ────────────────────────────────────────
  static const gold = Color(0xFFFFB800);           // XP / récompenses
  static const emerald = Color(0xFF00C896);        // Succès / streaks
  static const coral = Color(0xFFFF6B6B);          // Alertes / dépenses
  static const sky = Color(0xFF38BDF8);            // Informations

  // ── Finance ────────────────────────────────────────────────────
  static const income = Color(0xFF00C896);
  static const expense = Color(0xFFFF6B6B);
  static const saving = Color(0xFF38BDF8);

  // ── Neutres Dark ───────────────────────────────────────────────
  static const darkBg = Color(0xFF0F0F13);
  static const darkSurface = Color(0xFF1A1A24);
  static const darkCard = Color(0xFF22222F);
  static const darkBorder = Color(0xFF2E2E3F);

  // ── Neutres Light ──────────────────────────────────────────────
  static const lightBg = Color(0xFFF7F7FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE8E8F0);

  // ── Texte Dark ─────────────────────────────────────────────────
  static const textPrimaryDark = Color(0xFFF0F0FA);
  static const textSecondaryDark = Color(0xFF8888AA);
  static const textMutedDark = Color(0xFF55556A);

  // ── Texte Light ────────────────────────────────────────────────
  static const textPrimaryLight = Color(0xFF12121A);
  static const textSecondaryLight = Color(0xFF55556A);
  static const textMutedLight = Color(0xFFAAAAAC);

  // ── Catégories dépenses ────────────────────────────────────────
  static const categoryColors = [
    Color(0xFFFF9500), // Logement
    Color(0xFF38BDF8), // Alimentation
    Color(0xFF00C896), // Épargne
    Color(0xFF6C63FF), // Transport
    Color(0xFFBF5AF2), // Loisirs
    Color(0xFFFF6B6B), // Santé
    Color(0xFFFFB800), // Éducation
    Color(0xFF64748B), // Autre
  ];
}

/// Thème complet de l'application
class AppTheme {
  // ── DARK THEME ─────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Satoshi',

      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.emerald,
        tertiary: AppColors.gold,
        surface: AppColors.darkSurface,
        error: AppColors.coral,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimaryDark,
        outline: AppColors.darkBorder,
      ),

      scaffoldBackgroundColor: AppColors.darkBg,

      // ── Cards ──────────────────────────────────────────────────
      cardTheme: CardTheme(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── AppBar ─────────────────────────────────────────────────
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Satoshi',
          color: AppColors.textPrimaryDark,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimaryDark),
      ),

      // ── TextTheme ──────────────────────────────────────────────
      textTheme: _buildTextTheme(AppColors.textPrimaryDark, AppColors.textSecondaryDark),

      // ── Inputs ─────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.coral),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondaryDark),
        hintStyle: const TextStyle(color: AppColors.textMutedDark),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // ── Buttons ────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── BottomNav ──────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMutedDark,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // ── SnackBar ───────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkCard,
        contentTextStyle: const TextStyle(color: AppColors.textPrimaryDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── LIGHT THEME ────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Satoshi',

      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.emerald,
        tertiary: AppColors.gold,
        surface: AppColors.lightSurface,
        error: AppColors.coral,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimaryLight,
        outline: AppColors.lightBorder,
      ),

      scaffoldBackgroundColor: AppColors.lightBg,

      cardTheme: CardTheme(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Satoshi',
          color: AppColors.textPrimaryLight,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimaryLight),
      ),

      textTheme: _buildTextTheme(AppColors.textPrimaryLight, AppColors.textSecondaryLight),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.coral),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondaryLight),
        hintStyle: const TextStyle(color: AppColors.textMutedLight),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMutedLight,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  // ── TextTheme partagé ──────────────────────────────────────────
  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: TextStyle(fontFamily: 'Satoshi', fontSize: 57, fontWeight: FontWeight.w900, color: primary),
      displayMedium: TextStyle(fontFamily: 'Satoshi', fontSize: 45, fontWeight: FontWeight.w700, color: primary),
      displaySmall: TextStyle(fontFamily: 'Satoshi', fontSize: 36, fontWeight: FontWeight.w700, color: primary),
      headlineLarge: TextStyle(fontFamily: 'Satoshi', fontSize: 32, fontWeight: FontWeight.w700, color: primary),
      headlineMedium: TextStyle(fontFamily: 'Satoshi', fontSize: 28, fontWeight: FontWeight.w700, color: primary),
      headlineSmall: TextStyle(fontFamily: 'Satoshi', fontSize: 24, fontWeight: FontWeight.w600, color: primary),
      titleLarge: TextStyle(fontFamily: 'Satoshi', fontSize: 22, fontWeight: FontWeight.w600, color: primary),
      titleMedium: TextStyle(fontFamily: 'Satoshi', fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      titleSmall: TextStyle(fontFamily: 'Satoshi', fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      bodyLarge: TextStyle(fontFamily: 'Satoshi', fontSize: 16, fontWeight: FontWeight.w400, color: primary),
      bodyMedium: TextStyle(fontFamily: 'Satoshi', fontSize: 14, fontWeight: FontWeight.w400, color: secondary),
      bodySmall: TextStyle(fontFamily: 'Satoshi', fontSize: 12, fontWeight: FontWeight.w400, color: secondary),
      labelLarge: TextStyle(fontFamily: 'Satoshi', fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      labelMedium: TextStyle(fontFamily: 'Satoshi', fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      labelSmall: TextStyle(fontFamily: 'Satoshi', fontSize: 11, fontWeight: FontWeight.w500, color: secondary),
    );
  }
}
