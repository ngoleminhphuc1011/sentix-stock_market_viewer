import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../utils/app_color_locker.dart';

class StockArrowLoader extends StatefulWidget {
  final double width;
  final double height;

  const StockArrowLoader({
    super.key,
    double? size,
    double? width,
    double? height,
  })  : width = width ?? size ?? 125.0,
        height = height ?? (size != null ? size * 0.46 : 58.0);

  @override
  State<StockArrowLoader> createState() => _StockArrowLoaderState();
}

class _StockArrowLoaderState extends State<StockArrowLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _drawProgress;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // 0.00 -> 0.70: Draw stock line snappy & smoothly
    // 0.70 -> 0.86: Hold full completed graph & arrow
    // 0.86 -> 1.00: Clean fade out and loop
    _drawProgress = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 30,
      ),
    ]).animate(_controller);

    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 84,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 16,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.width, widget.height),
          painter: StockGraphPainter(
            progressAnimation: _drawProgress,
          ),
        ),
      ),
    );
  }
}

class StockGraphPainter extends CustomPainter {
  final Animation<double> progressAnimation;

  StockGraphPainter({required this.progressAnimation})
      : super(repaint: progressAnimation);

  double get progress => progressAnimation.value;

  // Normalized points for crisp zigzag stock movements
  static const List<Offset> _normalizedPoints = [
    Offset(0.00, 0.82), // Start bottom-left
    Offset(0.20, 0.48), // Surge up (Green)
    Offset(0.38, 0.72), // Pullback (Red)
    Offset(0.58, 0.36), // Rally up (Green)
    Offset(0.72, 0.54), // Micro dip (Red)
    Offset(1.00, 0.12), // Bullish breakout peak (Green)
  ];

  // Reusable pre-allocated Paint objects to eliminate GC overhead per frame
  final Paint _segmentGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

  final Paint _segmentLinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  final Paint _arrowGlowPaint = Paint()
    ..style = PaintingStyle.fill
    ..isAntiAlias = true
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);

  final Paint _arrowPaint = Paint()
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  final Path _arrowPath = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final double prog = progress;
    if (prog <= 0.001) return;

    final double w = size.width;
    final double h = size.height;

    // Thicker, bold premium line stroke and proportional arrow
    final double strokeWidth = (h * 0.092).clamp(3.2, 4.2);
    final double arrowSize = (h * 0.32).clamp(9.0, 15.0);

    // Compute pixel points and segment lengths
    final int pointCount = _normalizedPoints.length;
    final points = List<Offset>.generate(
      pointCount,
      (i) => Offset(_normalizedPoints[i].dx * w, _normalizedPoints[i].dy * h),
      growable: false,
    );

    double totalLength = 0.0;
    final segmentLengths = List<double>.generate(
      pointCount - 1,
      (i) {
        final len = (points[i + 1] - points[i]).distance;
        totalLength += len;
        return len;
      },
      growable: false,
    );

    final targetLength = totalLength * prog;
    double accumulated = 0.0;

    Offset currentTip = points.first;
    double currentAngle = 0.0;
    Color currentSegmentColor = AppColorLocker.neonGreen;

    for (int i = 0; i < segmentLengths.length; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final segLen = segmentLengths[i];

      // Green when surging up (dy decreases), Red when falling down (dy increases)
      final bool isUp = p2.dy <= p1.dy;
      final Color segmentColor =
          isUp ? AppColorLocker.neonGreen : AppColorLocker.charcoalRed;

      if (accumulated + segLen <= targetLength) {
        _drawSegment(canvas, p1, p2, segmentColor, strokeWidth);
        accumulated += segLen;
        currentTip = p2;
        currentAngle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        currentSegmentColor = segmentColor;
      } else if (accumulated < targetLength) {
        final remaining = targetLength - accumulated;
        final fraction = (remaining / segLen).clamp(0.0, 1.0);
        final pPartial = Offset.lerp(p1, p2, fraction)!;

        _drawSegment(canvas, p1, pPartial, segmentColor, strokeWidth);
        currentTip = pPartial;
        currentAngle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
        currentSegmentColor = segmentColor;
        break;
      } else {
        break;
      }
    }

    // Draw sharp arrow chevron at current trajectory tip (leading in front, capping the stroke)
    _drawArrowHead(canvas, currentTip, currentAngle, currentSegmentColor, arrowSize);
  }

  void _drawSegment(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Color color,
    double strokeWidth,
  ) {
    if ((p2 - p1).distanceSquared < 0.01) return;

    // Vivid crisp glow
    _segmentGlowPaint
      ..color = color.withValues(alpha: 0.30)
      ..strokeWidth = strokeWidth * 1.8;
    canvas.drawLine(p1, p2, _segmentGlowPaint);

    // Ultra-crisp continuous vector line with rounded joints
    _segmentLinePaint
      ..color = color
      ..strokeWidth = strokeWidth;
    canvas.drawLine(p1, p2, _segmentLinePaint);
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    double angle,
    Color color,
    double arrowSize,
  ) {
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(angle);

    _arrowPath
      ..reset()
      ..moveTo(arrowSize * 0.55, 0) // Sharp leading tip in front
      ..lineTo(-arrowSize * 0.55, -arrowSize * 0.55) // Top wing
      ..lineTo(-arrowSize * 0.20, 0) // Inner socket covering the line end
      ..lineTo(-arrowSize * 0.55, arrowSize * 0.55) // Bottom wing
      ..close();

    // Vivid arrow tip glow
    _arrowGlowPaint.color = color.withValues(alpha: 0.36);
    canvas.drawPath(_arrowPath, _arrowGlowPaint);

    // Sharp solid arrow tip
    _arrowPaint.color = color;
    canvas.drawPath(_arrowPath, _arrowPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StockGraphPainter oldDelegate) {
    return oldDelegate.progressAnimation != progressAnimation;
  }
}

