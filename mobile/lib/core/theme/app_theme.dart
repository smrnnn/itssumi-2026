import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Warna utama — Soft Periwinkle
  static const Color primary = Color(0xFF4562D9);
  static const Color accent = Color(0xFF5778FF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF2FAFF);
  static const Color onSurface = Color(0xFF222E58);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F4FC);
  static const Color surfaceContainerHigh = Color(0xFFE0E8FF);
  static const Color surfaceContainer = Color(0xFFEDF2FE);
  static const Color onSurfaceVariant = Color(0xFF536079);
  static const Color outline = Color(0xFF71809A);
  static const Color outlineVariant = Color(0xFFCEE3EA);
  static const Color inputBorder = Color(0xFFBFCCE1);

  // Warna aksen dan status
  static const Color primaryFixed = Color(0xFFE6EBFF);
  static const Color onPrimaryFixedVariant = Color(0xFF273A83);
  static const Color tertiaryFixed = Color(0xFFFFF9DB);
  static const Color tertiary = Color(0xFF745A15);
  static const Color onTertiaryFixed = Color(0xFF503C0D);
  static const Color cyanSoft = Color(0xFFE6FAFF);
  static const Color success = Color(0xFF246B46);
  static const Color successContainer = Color(0xFFE8F6ED);

  // Warna error dan peringatan
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFF0F1);
  static const Color onErrorContainer = Color(0xFFA03047);

  // Tipografi: nama style lama dipertahankan
  static TextStyle headlineLgMobile = GoogleFonts.plusJakartaSans(
    fontSize: 27,
    fontWeight: FontWeight.w700,
    color: onSurface,
  );

  static TextStyle headlineMd = GoogleFonts.plusJakartaSans(
    fontSize: 19,
    fontWeight: FontWeight.w600,
    color: onSurface,
  );

  static TextStyle bodyMd = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: onSurface,
  );

  static TextStyle bodySm = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: onSurfaceVariant,
  );

  static TextStyle labelLg = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: onSurface,
  );

  static TextStyle labelMd = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: onSurfaceVariant,
  );

  // Standar radius komponen
  static const double cardRadius = 20;
  static const double buttonRadius = 14;
  static const double fieldRadius = 12;

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryFixed,
      onPrimaryContainer: onPrimaryFixedVariant,
      primaryFixed: primaryFixed,
      onPrimaryFixedVariant: onPrimaryFixedVariant,
      secondary: accent,
      secondaryContainer: surfaceContainerHigh,
      onSecondaryContainer: onPrimaryFixedVariant,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerLowest: surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      outline: outline,
      outlineVariant: outlineVariant,
      tertiary: tertiary,
      tertiaryContainer: tertiaryFixed,
      onTertiaryContainer: onTertiaryFixed,
      tertiaryFixed: tertiaryFixed,
      onTertiaryFixed: onTertiaryFixed,
      error: error,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(fieldRadius),
      borderSide: const BorderSide(color: inputBorder),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    );

    return base.copyWith(
      scaffoldBackgroundColor: surface,
      cardColor: surfaceContainerLowest,
      dividerColor: outlineVariant,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        headlineLarge: headlineLgMobile,
        headlineMedium: headlineMd,
        titleLarge: headlineMd,
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelLarge: labelLg,
        labelMedium: labelMd,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceContainerLowest,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: headlineMd,
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 15,
        ),
        labelStyle: labelLg,
        hintStyle: bodySm,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: error, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          shape: buttonShape,
          elevation: 0,
          textStyle: labelLg.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 50),
          shape: buttonShape,
          textStyle: labelLg.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          backgroundColor: surfaceContainerLowest,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: Color(0xFFB8C8E9)),
          shape: buttonShape,
          textStyle: labelLg.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 44),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceContainerLowest,
        selectedItemColor: primary,
        unselectedItemColor: onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: surfaceContainerLowest,
        indicatorColor: surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
