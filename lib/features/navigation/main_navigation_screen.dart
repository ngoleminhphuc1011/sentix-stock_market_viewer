import 'package:flutter/material.dart';
import '../../utils/app_color_locker.dart';
import '../home/home_screen.dart';
import '../news/news_screen.dart';
import '../predict/predict_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/sentix_nav_bar.dart';

/// Main Navigation Screen ("Main Brain") orchestrating features, data flow, and state preservation
class MainNavigationScreen extends StatefulWidget {
  final String? userName;

  const MainNavigationScreen({super.key, this.userName});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  static const List<SentixNavItem> _navItems = [
    SentixNavItem(label: 'Home', iconAsset: 'assets/icon/Nav_home.png'),
    SentixNavItem(label: 'Predict', iconAsset: 'assets/icon/Nav_predict.png'),
    SentixNavItem(label: 'News', iconAsset: 'assets/icon/Nav_news.png'),
    SentixNavItem(label: 'Profile', iconAsset: 'assets/icon/Nav_profile.png'),
    SentixNavItem(label: 'Settings', iconAsset: 'assets/icon/Nav_settings.png'),
  ];

  void _onNavigateToTab(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorLocker.obsidianBlack,
      appBar: AppBar(
        backgroundColor: AppColorLocker.obsidianBlack,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'S E N T I X',
          style: TextStyle(
            fontFamily: 'MonumentExtended',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColorLocker.pureWhite,
            letterSpacing: 3.0,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Ambient Background Glow Painter
          CustomPaint(painter: _GlowPainter(), size: Size.infinite),

          // IndexedStack holding persistent page instances (Zero Data Loss)
          IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(
                userName: widget.userName,
                isActive: _currentIndex == 0,
                onNavigateToTab: _onNavigateToTab,
              ),
              const PredictScreen(),
              const NewsScreen(),
              ProfileScreen(userName: widget.userName),
              const SettingsScreen(),
            ],
          ),

          // Floating Sentix Navigation Bar controlling active view
          SentixNavBar(
            currentIndex: _currentIndex,
            items: _navItems,
            onTap: _onNavigateToTab,
          ),
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColorLocker.charcoalGray.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);

    // Drawing a soft gradient glow in the background
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.8,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
