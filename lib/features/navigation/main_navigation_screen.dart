import 'package:flutter/material.dart';
import '../../repositories/user_profile_repository.dart';
import '../../utils/app_color_locker.dart';
import '../home/home_screen.dart';
import '../news/news_screen.dart';
import '../predict/predict_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/sentix_dynamic_header.dart';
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
  bool _hasHeaderTransitioned = false;
  late String _currentUserName;
  String _currentUserAvatar = 'assets/icon/Nav_profile.png';

  static const List<SentixNavItem> _navItems = [
    SentixNavItem(label: 'Home', iconAsset: 'assets/icon/Nav_home.png'),
    SentixNavItem(label: 'Predict', iconAsset: 'assets/icon/Nav_predict.png'),
    SentixNavItem(label: 'News', iconAsset: 'assets/icon/Nav_news.png'),
    SentixNavItem(label: 'Profile', iconAsset: 'assets/icon/Nav_profile.png'),
    SentixNavItem(label: 'Settings', iconAsset: 'assets/icon/Nav_settings.png'),
  ];

  @override
  void initState() {
    super.initState();
    _currentUserName = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!.trim()
        : 'Alexander Vance';
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final savedName = await UserProfileRepository.instance.getUserName();
    final savedAvatar = await UserProfileRepository.instance.getUserAvatar();
    if (mounted) {
      setState(() {
        if (savedName != null && savedName.trim().isNotEmpty) {
          _currentUserName = savedName.trim();
        }
        if (savedAvatar != null && savedAvatar.trim().isNotEmpty) {
          _currentUserAvatar = savedAvatar.trim();
        }
      });
    }
  }

  void _onNavigateToTab(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
        _hasHeaderTransitioned = true; // Permanently transitions when switching tabs
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Permanent transition: Once triggered (by scroll or tab switch), stays compact (1.0) until reload
    final double targetProgress = _hasHeaderTransitioned ? 1.0 : 0.0;

    return Scaffold(
      backgroundColor: AppColorLocker.obsidianBlack,
      body: Stack(
        children: [
          // Ambient Background Glow Painter
          CustomPaint(painter: _GlowPainter(), size: Size.infinite),

          // IndexedStack holding persistent page instances (Zero Data Loss)
          IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(
                userName: _currentUserName,
                isActive: _currentIndex == 0,
                isHeaderTransitioned: _hasHeaderTransitioned,
                onNavigateToTab: _onNavigateToTab,
                onScrollProgress: (progress) {
                  if (progress > 0.05 && !_hasHeaderTransitioned) {
                    setState(() {
                      _hasHeaderTransitioned = true; // Permanently transitions when scrolling down
                    });
                  }
                },
              ),
              const PredictScreen(),
              const NewsScreen(),
              ProfileScreen(
                userName: _currentUserName,
                userAvatar: _currentUserAvatar,
                onNameChanged: (newName) {
                  setState(() {
                    _currentUserName = newName;
                  });
                },
                onAvatarChanged: (newAvatar) {
                  setState(() {
                    _currentUserAvatar = newAvatar;
                  });
                },
              ),
              const SettingsScreen(),
            ],
          ),

          // Dynamic Header: Smoothly transitions between Expanded & Compact states
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetProgress),
                duration: const Duration(milliseconds: 750),
                curve: Curves.easeInOutCubic,
                builder: (context, animProgress, _) {
                  return SentixDynamicHeader(
                    progress: animProgress,
                    userName: _currentUserName,
                    userAvatarAsset: _currentUserAvatar,
                    onProfileTap: () => _onNavigateToTab(3),
                  );
                },
              ),
            ),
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
