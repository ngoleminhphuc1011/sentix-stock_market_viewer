import 'package:flutter/material.dart';
import '../../utils/app_color_locker.dart';

class HomeScreen extends StatelessWidget {
  final String? userName;

  const HomeScreen({
    super.key,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final String greeting = (userName != null && userName!.trim().isNotEmpty)
        ? 'Welcome back, ${userName!.trim()}'
        : 'Luxury Stock Sentiment Tracker';

    return Scaffold(
      appBar: AppBar(
        title: const Text('S E N T I X'),
      ),
      body: Stack(
        children: [
          // Background Glow Effect using CustomPainter (No heavy image assets)
          CustomPaint(
            painter: _GlowPainter(),
            size: Size.infinite,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    greeting,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColorLocker.pureWhite,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Luxury Stock Sentiment Tracker',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColorLocker.paleGold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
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

    // Drawing a soft, performant gradient glow in the background
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.8,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
