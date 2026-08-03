import 'package:flutter/material.dart';
import '../../utils/app_color_locker.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              'Luxury Stock Sentiment Tracker',
              style: Theme.of(context).textTheme.titleLarge,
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
