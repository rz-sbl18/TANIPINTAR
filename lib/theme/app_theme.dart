import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // tambah google_fonts ke pubspec

class AppColors {
  // Palette utama
  static const soil       = Color(0xFF1A1208);
  static const forest     = Color(0xFF1E3A2F);
  static const leaf       = Color(0xFF2D6A4F);
  static const sprout     = Color(0xFF52B788);
  static const mist       = Color(0xFFD8F3DC);
  static const clay       = Color(0xFFB7410E);
  static const terracotta = Color(0xFFC95B28);
  static const amber      = Color(0xFFE9A83A);
  static const cream      = Color(0xFFF7F3EE);
  static const parchment  = Color(0xFFEDE8E0);
  static const fog        = Color(0xFFC4BDB4);
  static const bark       = Color(0xFF7A6E65);

  // Dark mode
  static const darkBg     = Color(0xFF0E1810);
  static const darkBgAlt  = Color(0xFF131F14);
  static const darkCard   = Color(0xFF1A2B1C);
  static const darkFg     = Color(0xFFF0EBE3);
  static const darkMuted  = Color(0xFF9EAD9A);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary:    AppColors.leaf,
        secondary:  AppColors.sprout,
        error:      AppColors.clay,
        surface:    Colors.white,
        onPrimary:  Colors.white,
        onSurface:  AppColors.soil,
      ),
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 28, fontWeight: FontWeight.w800,
          letterSpacing: -1.0, color: AppColors.soil,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 17, fontWeight: FontWeight.w700,
          letterSpacing: -0.4, color: AppColors.soil,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14, color: AppColors.soil,
        ),
        labelSmall: GoogleFonts.plusJakartaSans(
          fontSize: 10, fontWeight: FontWeight.w700,
          letterSpacing: 0.8, color: AppColors.bark,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.soil.withValues(alpha: 0.10)),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.leaf,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13, fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary:   AppColors.sprout,
        secondary: AppColors.leaf,
        error:     AppColors.terracotta,
        surface:   AppColors.darkCard,
        onSurface: AppColors.darkFg,
      ),
      scaffoldBackgroundColor: AppColors.darkBg,
      // ... (mirror dari light, ganti warna ke dark variants)
    );
  }
}