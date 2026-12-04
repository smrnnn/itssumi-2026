import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Warna Utama
  static const Color primary = Color(0xFF006C4F);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8FAF9);
  static const Color onSurface = Color(0xFF191C1C);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F4F3);
  static const Color surfaceContainerHigh = Color(0xFFE6E9E8);
  static const Color surfaceContainer = Color(0xFFECEEED);
  static const Color onSurfaceVariant = Color(0xFF3E4944);
  static const Color outline = Color(0xFF6E7A73);
  static const Color outlineVariant = Color(0xFFBEC9C2);

  // Warna Aksen & Status
  static const Color primaryFixed = Color(0xFF9BF4CF);
  static const Color onPrimaryFixedVariant = Color(0xFF00513B);
  static const Color tertiaryFixed = Color(0xFFF5E389);
  static const Color tertiary = Color(0xFF6B5E11);
  static const Color onTertiaryFixed = Color(0xFF211C00);

  // Warna Error & Peringatan (YANG TADI TERLEWAT)
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6); // <-- BARIS INI YANG TADI HILANG
  static const Color onErrorContainer = Color(0xFF93000A);

  // Teks
  static TextStyle headlineLgMobile = GoogleFonts.plusJakartaSans(
    fontSize: 22, fontWeight: FontWeight.w600, color: onSurface,
  );
  static TextStyle headlineMd = GoogleFonts.plusJakartaSans(
    fontSize: 20, fontWeight: FontWeight.w600, color: onSurface,
  );
  static TextStyle bodyMd = GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400, color: onSurface,
  );
  static TextStyle bodySm = GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w400, color: onSurfaceVariant,
  );
  static TextStyle labelLg = GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w500, color: onSurface,
  );
  static TextStyle labelMd = GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500, color: onSurfaceVariant,
  );
}