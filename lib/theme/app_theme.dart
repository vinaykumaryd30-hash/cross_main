import 'package:flutter/material.dart';

/// CrossCheck brand palette, lifted from the original React app's styles.css
class AppColors {
  static const primary = Color(0xFF0874E8);
  static const primaryDark = Color(0xFF0246A0);
  static const navyDark = Color(0xFF031D42);
  static const navyDarker = Color(0xFF0C1F40);
  static const sidebarBg = Color(0xFF041E46);

  static const success = Color(0xFF16A968);
  static const successDark = Color(0xFF118253);
  static const warning = Color(0xFFF6B51E);
  static const warningDark = Color(0xFFA66F00);
  static const danger = Color(0xFFEE4D5F);
  static const dangerDark = Color(0xFFB42318);

  static const textMuted = Color(0xFF66758D);
  static const border = Color(0xFFE2E8F0);
  static const bg = Color(0xFFF5F8FC);
  static const cardBg = Colors.white;
}

Color riskColor(String? level) {
  switch ((level ?? '').toUpperCase()) {
    case 'LOW':
      return AppColors.success;
    case 'MEDIUM':
      return AppColors.warning;
    case 'HIGH':
      return AppColors.danger;
    default:
      return AppColors.textMuted;
  }
}

Color statusColor(String? status) {
  switch ((status ?? '').toUpperCase()) {
    case 'VERIFIED':
    case 'HIRED':
    case 'MATCH':
      return AppColors.success;
    case 'PENDING':
      return AppColors.warning;
    case 'FAILED':
    case 'MISMATCH':
    case 'NOT HIRED':
      return AppColors.danger;
    default:
      return AppColors.textMuted;
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Roboto',
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navyDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
