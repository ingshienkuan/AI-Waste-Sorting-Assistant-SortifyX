import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// SortifyX design system — eco / natural palette with depth.
///
/// All colours and text styles live here so the whole app stays consistent.
/// Import this file and use AppColors.* / AppText.* anywhere.
class AppColors {
  AppColors._();

  // ---- Core greens (deep, natural, layered) ----
  static const Color primary = Color(0xFF2E7D4F); // deep forest green
  static const Color primaryDark =
      Color(0xFF1B5E3A); // darker shade for gradients
  static const Color primaryLight = Color(0xFF4CAF6D); // lighter accent
  static const Color primarySoft =
      Color(0xFFE6F4EA); // very soft green tint (cards/bg)

  // ---- Earthy accents ----
  static const Color accent = Color(0xFFE8A33D); // warm amber/ochre
  static const Color accentSoft = Color(0xFFFDF3E2); // soft amber tint
  static const Color clay = Color(0xFFC97B5A); // terracotta (organic feel)

  // ---- Backgrounds & surfaces ----
  static const Color background =
      Color(0xFFF7F9F5); // warm off-white (not stark white)
  static const Color surface = Color(0xFFFFFFFF); // card surface
  static const Color surfaceAlt = Color(0xFFF0F4EE); // alt surface

  // ---- Text ----
  static const Color textDark = Color(0xFF1D2A22); // near-black green-tinted
  static const Color textMedium = Color(0xFF5A6B60); // muted
  static const Color textLight = Color(0xFF8A998E); // light/hint

  // ---- Status ----
  static const Color success = Color(0xFF2E7D4F);
  static const Color error = Color(0xFFC0492B);
  static const Color info = Color(0xFF3D7DA8);

  // ---- Admin identity (deep teal-blue, eco-aligned) ----
  static const Color adminPrimary = Color(0xFF1E5F74);
  static const Color adminDark = Color(0xFF133B49);
  static const Color adminSoft = Color(0xFFE3EEF1);
  static const LinearGradient adminGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A7A92), Color(0xFF133B49)],
  );

  // ---- Gradients ----
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A8F5E), Color(0xFF1B5E3A)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEFB75E), Color(0xFFE8A33D)],
  );
}

/// Soft, layered shadows for depth (kills the flat 2D look).
class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft = [
    BoxShadow(
      color: const Color(0xFF1B5E3A).withOpacity(0.06),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> card = [
    BoxShadow(
      color: const Color(0xFF1B5E3A).withOpacity(0.08),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> raised = [
    BoxShadow(
      color: const Color(0xFF1B5E3A).withOpacity(0.18),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}

/// Typography using Plus Jakarta Sans (warm, modern, geometric).
class AppText {
  AppText._();

  static TextStyle get display => GoogleFonts.plusJakartaSans(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
        letterSpacing: -0.5,
      );

  static TextStyle get h1 => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        letterSpacing: -0.3,
      );

  static TextStyle get h2 => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      );

  static TextStyle get body => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textMedium,
      );

  static TextStyle get bodyLight => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textLight,
      );

  static TextStyle get label => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMedium,
      );

  static TextStyle get button => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      );
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    final base = ThemeData(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        background: AppColors.background,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.textDark,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
          textStyle: AppText.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: AppText.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE0E8DD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE0E8DD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
        hintStyle: AppText.bodyLight,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}
