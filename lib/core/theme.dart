import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_color_locker.dart';

class AppTheme {
  static ThemeData get luxuryTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColorLocker.obsidianBlack,
      primaryColor: AppColorLocker.charcoalGray,
      // Using Montserrat for a luxury minimalist feel
      textTheme: GoogleFonts.montserratTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyLarge: GoogleFonts.montserrat(color: AppColorLocker.pureWhite),
        bodyMedium: GoogleFonts.montserrat(color: AppColorLocker.pureWhite),
        titleLarge: GoogleFonts.montserrat(color: AppColorLocker.pureWhite, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColorLocker.obsidianBlack,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColorLocker.pureWhite),
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColorLocker.pureWhite,
        secondary: AppColorLocker.neonGreen,
        surface: AppColorLocker.charcoalGray,
        error: AppColorLocker.charcoalRed,
      ),
    );
  }
}
