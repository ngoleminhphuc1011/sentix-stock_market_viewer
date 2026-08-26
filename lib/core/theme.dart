import 'package:flutter/material.dart';
import '../utils/app_color_locker.dart';

class AppTheme {
  static ThemeData get luxuryTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColorLocker.obsidianBlack,
      primaryColor: AppColorLocker.charcoalGray,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontFamily: 'Inter', color: AppColorLocker.pureWhite),
        bodyMedium: TextStyle(fontFamily: 'Inter', color: AppColorLocker.pureWhite),
        titleLarge: TextStyle(fontFamily: 'Inter', color: AppColorLocker.pureWhite, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColorLocker.obsidianBlack,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColorLocker.pureWhite),
        titleTextStyle: TextStyle(
          fontFamily: 'MonumentExtended',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColorLocker.pureWhite,
          letterSpacing: 2.0,
        ),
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

