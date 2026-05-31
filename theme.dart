import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Google Fonts کو صرف cached fonts استعمال کرنے پر مجبور کریں
// (Codemagic build environment میں network issue سے بچاؤ)
void configureGoogleFonts() {
  GoogleFonts.config.allowRuntimeFetching = false;
}

// ============================================================
// IQBAL TRADERS - App Theme & Constants
// ============================================================

class AppTheme {
  static const Color primary     = Color(0xFF667eea);
  static const Color primaryDark = Color(0xFF764ba2);
  static const Color success     = Color(0xFF28a745);
  static const Color danger      = Color(0xFFdc3545);
  static const Color warning     = Color(0xFFffc107);
  static const Color info        = Color(0xFF17a2b8);
  static const Color orange      = Color(0xFFfd7e14);
  static const Color purple      = Color(0xFF6f42c1);
  static const Color lightBg     = Color(0xFFF8F9FA);
  static const Color cardBorder  = Color(0xFFDEE2E6);
  static const Color textPrimary = Color(0xFF495057);

  // اردو فونٹ — آن لائن ہو تو Noto Nastaliq ورنہ system fallback
  static TextStyle urduStyle({
    double fontSize = 14,
    FontWeight weight = FontWeight.normal,
    Color color = textPrimary,
  }) {
    try {
      return GoogleFonts.notoNastaliqUrdu(
        fontSize: fontSize, fontWeight: weight, color: color,
      );
    } catch (_) {
      return TextStyle(fontSize: fontSize, fontWeight: weight, color: color);
    }
  }

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: primaryDark,
        error: danger,
        surface: Colors.white,
      ),
    );

    TextTheme urduTextTheme;
    try {
      urduTextTheme = GoogleFonts.notoNastaliqUrduTextTheme(base.textTheme).copyWith(
        bodyMedium: GoogleFonts.notoNastaliqUrdu(color: textPrimary, fontSize: 14),
        bodySmall:  GoogleFonts.notoNastaliqUrdu(color: textPrimary, fontSize: 12),
      );
    } catch (_) {
      urduTextTheme = base.textTheme;
    }

    return base.copyWith(
      textTheme: urduTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        labelStyle: const TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        hintStyle: TextStyle(color: Colors.grey.shade400),
      ),
      scaffoldBackgroundColor: lightBg,
      dividerTheme: const DividerThemeData(color: cardBorder, thickness: 0.8),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
