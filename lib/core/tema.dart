import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Token warna TANIPINTAR.
class Warna {
  // ── Hijau (Padi) ──────────────────────────────
  static const hutan  = Color(0xFF1E3A2F);
  static const daun   = Color(0xFF2D6A4F);
  static const tunas  = Color(0xFF52B788);
  static const kabut  = Color(0xFFD8F3DC);

  // ── Terakota (Ubi Jalar) ──────────────────────
  static const ubi        = Color(0xFFA8380B);
  static const ubiGelap   = Color(0xFFB7410E);

  // ── Netral ────────────────────────────────────
  static const tinta      = Color(0xFF1A1208);
  static const kulit      = Color(0xFFF7F3EE);
  static const kertas     = Color(0xFFEDE8E0);
  static const kabupaten  = Color(0xFFC4BDB4);
  static const kulit2     = Color(0xFF6F645B);

  // ── Status ────────────────────────────────────
  static const emas       = Color(0xFFE9A83A);
  static const bahaya     = Color(0xFFB7410E);

  // ── Dark mode ─────────────────────────────────
  static const gelapBg    = Color(0xFF0E1810);
  static const gelapBgAlt = Color(0xFF131F14);
  static const gelapKartu = Color(0xFF1A2B1C);
  static const gelapTeks  = Color(0xFFF0EBE3);
  static const gelapRedup = Color(0xFF9EAD9A);

  // ── Alias lama ────────────────────────────────
  static const padi   = daun;
  static const redup  = kulit2;
  static const latar  = kulit;
  static const garis  = kabupaten;
}

// ── Radius standar ────────────────────────────────
class RadiusApp {
  static const sm   = BorderRadius.all(ui.Radius.circular(8));
  static const md   = BorderRadius.all(ui.Radius.circular(14));
  static const lg   = BorderRadius.all(ui.Radius.circular(20));
  static const pill = BorderRadius.all(ui.Radius.circular(999));
}

ThemeData buatTema() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary:        Warna.daun,
      secondary:      Warna.tunas,
      error:          Warna.bahaya,
      surface:        Colors.white,
      onPrimary:      Colors.white,
      onSurface:      Warna.tinta,
      surfaceContainerHighest: Warna.kertas,
    ),
    scaffoldBackgroundColor: Warna.kulit,

    textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 28, fontWeight: FontWeight.w800,
        letterSpacing: -1.0, color: Warna.tinta, height: 1.1,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w700,
        letterSpacing: -0.3, color: Warna.tinta,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14, color: Warna.tinta, height: 1.55,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12, color: Warna.kulit2,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10, fontWeight: FontWeight.w700,
        letterSpacing: 0.8, color: Warna.kulit2,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 13, fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Warna.tinta.withValues(alpha: 0.09)),
      ),
      margin: EdgeInsets.zero,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Warna.daun,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Warna.daun,
        side: const BorderSide(color: Warna.daun, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Warna.tinta,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: FontWeight.w700,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF9EAD9A), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF9EAD9A), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Warna.daun, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Warna.bahaya, width: 1.5),
      ),
      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: Warna.kulit2),
    ),

    dividerTheme: DividerThemeData(
      color: Warna.tinta.withValues(alpha: 0.09),
      thickness: 1,
      space: 0,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: Warna.kulit,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w700,
        color: Warna.tinta,
      ),
      iconTheme: const IconThemeData(color: Warna.tinta),
    ),
  );
}

ThemeData buatTemaGelap() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.dark(
      primary:   Warna.tunas,
      secondary: Warna.daun,
      error:     Warna.ubi,
      surface:   Warna.gelapKartu,
      onSurface: Warna.gelapTeks,
    ),
    scaffoldBackgroundColor: Warna.gelapBg,
    textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 28, fontWeight: FontWeight.w800,
        letterSpacing: -1.0, color: Warna.gelapTeks, height: 1.1,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w700,
        letterSpacing: -0.3, color: Warna.gelapTeks,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14, color: Warna.gelapTeks,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12, color: Warna.gelapRedup,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10, fontWeight: FontWeight.w700,
        letterSpacing: 0.8, color: Warna.gelapRedup,
      ),
    ),
    cardTheme: CardThemeData(
      color: Warna.gelapKartu,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Warna.gelapTeks.withValues(alpha: 0.08)),
      ),
      margin: EdgeInsets.zero,
    ),
  );
}