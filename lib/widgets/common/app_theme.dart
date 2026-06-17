// widgets/common/app_theme.dart
// Design tokens — warna, typography, spacing konsisten di seluruh app.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const bg       = Color(0xFF0A0C10);
  static const surface  = Color(0xFF0F1318);
  static const surface2 = Color(0xFF151B22);
  static const surface3 = Color(0xFF1C2430);
  static const border   = Color(0x12FFFFFF);
  static const border2  = Color(0x1FFFFFFF);

  static const accent   = Color(0xFF00D4AA);
  static const accent2  = Color(0xFF0EA5E9);

  static const red      = Color(0xFFEF4444);
  static const orange   = Color(0xFFF97316);
  static const yellow   = Color(0xFFEAB308);
  static const green    = Color(0xFF22C55E);
  static const blue     = Color(0xFF38BDF8);

  static const text     = Color(0xFFE2E8F0);
  static const text2    = Color(0xFF94A3B8);
  static const text3    = Color(0xFF475569);

  static Color severityColor(String sev) => switch (sev.toLowerCase()) {
        'critical' => red,
        'high'     => orange,
        'medium'   => yellow,
        'low'      => green,
        'info'     => blue,
        _          => text3,
      };

  static Color severityBg(String sev) => severityColor(sev).withOpacity(0.12);

  static Color riskColor(double score) {
    if (score >= 8) return red;
    if (score >= 6) return orange;
    if (score >= 3) return yellow;
    return green;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        useMaterial3:    true,
        brightness:      Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary:   AppColors.accent,
          secondary: AppColors.accent2,
          surface:   AppColors.surface,
          error:     AppColors.red,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(
          const TextTheme(
            bodyLarge:   TextStyle(color: AppColors.text),
            bodyMedium:  TextStyle(color: AppColors.text2),
            bodySmall:   TextStyle(color: AppColors.text3),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor:  AppColors.surface,
          foregroundColor:  AppColors.text,
          elevation:        0,
          centerTitle:      false,
          titleTextStyle:   TextStyle(
            color:      AppColors.text,
            fontSize:   16,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardThemeData(
          color:     AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled:      true,
          fillColor:   AppColors.surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
          hintStyle: const TextStyle(color: AppColors.text3, fontSize: 14),
        ),
        dividerColor: AppColors.border,
      );

  // Text styles
  static TextStyle get mono => GoogleFonts.jetBrainsMono(
        color: AppColors.text2,
        fontSize: 12,
      );

  static TextStyle get monoSmall => GoogleFonts.jetBrainsMono(
        color: AppColors.text3,
        fontSize: 11,
      );

  static TextStyle get label => GoogleFonts.jetBrainsMono(
        color:         AppColors.text3,
        fontSize:      10,
        letterSpacing: 0.12,
      );
}