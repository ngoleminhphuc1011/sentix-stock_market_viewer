import 'package:flutter/material.dart';
import '../../repositories/user_profile_repository.dart';
import '../../utils/app_color_locker.dart';
import '../navigation/main_navigation_screen.dart';
import '../splash/widgets/gold_crack_background.dart';
import 'widgets/login_card.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _onLogin(BuildContext context, String name) async {
    await UserProfileRepository.instance.saveUserName(name);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(userName: name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColorLocker.obsidianBlack,
      body: SafeArea(
        child: Stack(
          children: [
            // Background: Minimalist Luxury Kintsugi Gold Crack Background
            const GoldCrackBackground(),

            // Center Content: Header + Modular LoginCard Feature Widget
            Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Upper Header: Bold Welcome Title
                    _buildHeader(),
                    const SizedBox(height: 28),

                    // Modular Login Card Feature Widget
                    LoginCard(
                      onSubmit: (name) => _onLogin(context, name),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Right Corner: Corporation Branding (Identical to SplashScreen)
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

  /// Upper Header: WELCOME TO SENTIX
  Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'WELCOME TO',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColorLocker.pureWhite,
            letterSpacing: 5.0,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'SENTIX',
          style: TextStyle(
            fontFamily: 'MonumentExtended',
            fontSize: 56,
            fontWeight: FontWeight.w700,
            color: AppColorLocker.pureWhite,
            letterSpacing: 4.0,
          ),
        ),
      ],
    );
  }
}


