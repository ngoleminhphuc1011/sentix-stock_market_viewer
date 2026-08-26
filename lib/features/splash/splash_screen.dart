import 'dart:async';
import 'package:flutter/material.dart';
import '../../repositories/user_profile_repository.dart';
import '../../utils/app_color_locker.dart';
import '../login/login_screen.dart';
import '../navigation/main_navigation_screen.dart';
import 'widgets/gold_crack_background.dart';
import 'widgets/stock_arrow_loader.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  static const Duration _splashDuration = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _startNavigationTimer();
  }

  void _startNavigationTimer() {
    _timer = Timer(_splashDuration, () async {
      if (!mounted) return;

      final String? savedName =
          await UserProfileRepository.instance.getUserName();

      if (!mounted) return;

      if (savedName != null && savedName.trim().isNotEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => MainNavigationScreen(userName: savedName),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorLocker.obsidianBlack,
      body: SafeArea(
        child: Stack(
          children: [
            // Background: Minimalist Luxury Gold Crack (Kintsugi) Veins
            GoldCrackBackground(),

            // Center content: App Name + Stock Arrow Animation
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Name
                  Text(
                    'SENTIX',
                    style: TextStyle(
                      fontFamily: 'MonumentExtended',
                      fontSize: 64,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                  SizedBox(height: 28),

                  // Stock Arrow Loading Animation (Up = Green, Down = Red)
                  StockArrowLoader(size: 104),
                ],
              ),
            ),

            // Bottom Right Corner: Corporation Name
            Positioned(
              right: 20,
              bottom: 20,
              child: Text(
                'Fulton Ngo Corporation',
                style: TextStyle(
                  fontFamily: 'Ultra',
                  fontSize: 9.5,
                  color: AppColorLocker.pureWhite.withValues(alpha: 0.55),
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

