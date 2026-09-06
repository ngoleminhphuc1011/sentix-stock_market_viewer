import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_color_locker.dart';

/// Global scroll behavior that removes all visible scrollbars while enabling smooth scrolling
class SentixScrollBehavior extends MaterialScrollBehavior {
  const SentixScrollBehavior();

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

class AppTheme {
  static ThemeData get luxuryTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColorLocker.obsidianBlack,
      primaryColor: AppColorLocker.charcoalGray,
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(false),
        trackVisibility: WidgetStatePropertyAll(false),
      ),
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

