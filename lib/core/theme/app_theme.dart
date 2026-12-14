import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static TextTheme _buildTextTheme(Color primaryInk, Color secondaryInk) {
    TextStyle style(
      double fontSize,
      double lineHeight,
      FontWeight weight,
      Color color, {
      double letterSpacing = 0,
    }) {
      return GoogleFonts.inter(
        fontSize: fontSize,
        height: lineHeight / fontSize,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      displayLarge:
          style(34, 42, FontWeight.w700, primaryInk, letterSpacing: -0.6),
      headlineMedium:
          style(24, 32, FontWeight.w700, primaryInk, letterSpacing: -0.3),
      titleLarge: style(18, 26, FontWeight.w600, primaryInk),
      bodyLarge: style(16, 24, FontWeight.w400, primaryInk),
      bodyMedium: style(14, 20, FontWeight.w400, secondaryInk),
      labelLarge: style(14, 20, FontWeight.w600, primaryInk),
      labelSmall: style(12, 16, FontWeight.w500, secondaryInk),
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.surface,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: AppColors.primaryDark,
      onSecondary: AppColors.surface,
      error: AppColors.expense,
      onError: AppColors.surface,
      errorContainer: AppColors.expenseSoft,
      onErrorContainer: AppColors.expense,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.muted,
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: _buildTextTheme(AppColors.ink, AppColors.text2),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: GoogleFonts.inter(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
          color: AppColors.text3,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.expense, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.expense, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const darkBg = Color(0xFF0E1312);
    const darkSurface = Color(0xFF161E1C);
    const darkMuted = Color(0xFF1F2A27);
    const darkBorder = Color(0xFF2B3834);
    const darkInk = Color(0xFFF3F6F5);
    const darkText2 = Color(0xFF9FB0AA);
    const darkText3 = Color(0xFF6B7D77);

    const colorScheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: darkBg,
      primaryContainer: AppColors.primaryDark,
      onPrimaryContainer: AppColors.primarySoft,
      secondary: AppColors.primarySoft,
      onSecondary: darkBg,
      error: AppColors.expense,
      onError: darkBg,
      errorContainer: Color(0xFF3A1D22),
      onErrorContainer: AppColors.expense,
      surface: darkSurface,
      onSurface: darkInk,
      surfaceContainerHighest: darkMuted,
      outline: darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBg,
      textTheme: _buildTextTheme(darkInk, darkText2),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        hintStyle: GoogleFonts.inter(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w400,
          color: darkText3,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.expense, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.expense, width: 1.5),
        ),
      ),
    );
  }
}
