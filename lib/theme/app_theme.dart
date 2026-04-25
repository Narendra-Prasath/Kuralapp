import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color bgPrimary = Color(0xFFF7F3EE);
  static const Color bgCard = Color(0xFFFFFCF8);
  static const Color bgNavBar = Color(0xEDFFFCF8); // 0.92 opacity
  static const Color textPrimary = Color(0xFF2F2F2F);
  static const Color textSecondary = Color(0xFF6F6F6F);
  static const Color textMuted = Color(0xFF9A9A9A);
  static const Color accent = Color(0xFF7A4E2D);
  static const Color accentSoft = Color(0xFFC8A97E);
  static const Color accentHover = Color(0xFF5E3A1F);
  static const Color border = Color(0xFFE5DDD3);
  static const Color favorite = Color(0xFFD4574E);
  static const Color desktopBg = Color(0xFFEDE8E2);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      colorScheme: ColorScheme.light(
        primary: AppColors.accent,
        onPrimary: Colors.white,
        surface: AppColors.bgCard,
        onSurface: AppColors.textPrimary,
        secondary: AppColors.accentSoft,
        outline: AppColors.border,
      ),
      textTheme: TextTheme(
        // For Tamil verses
        headlineLarge: GoogleFonts.notoSerifTamil(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          height: 1.6,
        ),
        // For daily Tamil verse (larger)
        displayMedium: GoogleFonts.notoSerifTamil(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          height: 1.6,
        ),
        // App title Tamil
        titleLarge: GoogleFonts.notoSerifTamil(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0.16,
        ),
        // App title English subtitle
        titleSmall: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
          letterSpacing: 0.28,
        ),
        // English translation
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          fontStyle: FontStyle.italic,
          color: AppColors.textSecondary,
          height: 1.7,
        ),
        // Tamil meaning
        bodyMedium: GoogleFonts.notoSerifTamil(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
          height: 1.8,
        ),
        // English meaning
        bodySmall: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
          height: 1.65,
        ),
        // Labels (meaning section labels)
        labelSmall: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 1.1,
        ),
        // Page titles
        headlineMedium: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        // Kural number badge
        labelMedium: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.bgNavBar,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        margin: const EdgeInsets.only(bottom: 16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accentSoft, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 44, vertical: 12),
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5,
          color: AppColors.textMuted.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
