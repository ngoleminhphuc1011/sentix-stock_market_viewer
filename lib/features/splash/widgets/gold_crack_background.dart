import 'package:flutter/material.dart';
import '../../../utils/app_color_locker.dart';

/// A minimalist luxury gold wall crack (Kintsugi) background for SENTIX.
/// Features subtle, compact corner fractures with delicate translucency
/// to keep the center title and animation as the clear focal point.
class GoldCrackBackground extends StatelessWidget {
  const GoldCrackBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: Opacity(
        opacity: 0.92, // Bright, vivid metallic gold presence
        child: CustomPaint(
          painter: LuxuryWallCrackPainter(),
          isComplex: true,
          willChange: false,
        ),
      ),
    );
  }
}

class LuxuryWallCrackPainter extends CustomPainter {
  const LuxuryWallCrackPainter();

  static const List<Color> _topRightGoldColors = [
    AppColorLocker.antiqueGold,
    AppColorLocker.imperialGold,
    AppColorLocker.shimmerGold,
    AppColorLocker.rawGold,
    AppColorLocker.paleGold,
    AppColorLocker.shimmerGold,
  ];

  static const List<double> _topRightStops = [0.0, 0.20, 0.42, 0.65, 0.85, 1.0];

  static const List<Color> _bottomLeftGoldColors = [
    AppColorLocker.antiqueGold,
    AppColorLocker.rawGold,
    AppColorLocker.imperialGold,
    AppColorLocker.shimmerGold,
    AppColorLocker.paleGold,
    AppColorLocker.shimmerGold,
  ];

  static const List<double> _bottomLeftStops = [0.0, 0.20, 0.45, 0.68, 0.88, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    if (w <= 0 || h <= 0) return;

    // --- 1. TOP-RIGHT WALL CRACK (COMPACT & CORNER-NESTLED) ---
    _paintTopRightWallCrack(canvas, size);

    // --- 2. BOTTOM-LEFT WALL CRACK (COMPACT & CORNER-NESTLED) ---
    _paintBottomLeftWallCrack(canvas, size);
  }

  /// Top-Right architectural wall crack (tight in extreme corner)
  void _paintTopRightWallCrack(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Rect bounds = Rect.fromLTWH(w * 0.70, 0, w * 0.30, h * 0.25);
    final Shader goldShader = const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: _topRightGoldColors,
      stops: _topRightStops,
    ).createShader(bounds);

    final Paint fillPaint = Paint()
      ..shader = goldShader
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint glowPaint = Paint()
      ..color = AppColorLocker.imperialGold.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final Paint linePaint = Paint()
      ..shader = goldShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    final Paint hairlinePaint = Paint()
      ..color = AppColorLocker.paleGold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    // Main Tectonic Fracture Ribbon 1 (Compact corner fracture)
    final Path trMainFissure = Path()
      // Left/Inner jagged edge
      ..moveTo(w * 0.905, 0.0)
      ..lineTo(w * 0.900, h * 0.026)
      ..lineTo(w * 0.880, h * 0.046) // 110° crystalline kink
      ..lineTo(w * 0.888, h * 0.070) // Step offset
      ..lineTo(w * 0.858, h * 0.098) // Nodal junction 1
      ..lineTo(w * 0.832, h * 0.112)
      ..lineTo(w * 0.842, h * 0.142) // Angular jog
      ..lineTo(w * 0.802, h * 0.165) // Nodal junction 2
      ..lineTo(w * 0.776, h * 0.174)
      ..lineTo(w * 0.762, h * 0.202) // Stepped fracture
      ..lineTo(w * 0.724, h * 0.212)
      ..lineTo(w * 0.690, h * 0.218) // Terminating needle tip
      ..lineTo(w * 0.686, h * 0.220)
      // Right/Outer edge
      ..lineTo(w * 0.722, h * 0.216)
      ..lineTo(w * 0.758, h * 0.206)
      ..lineTo(w * 0.772, h * 0.180)
      ..lineTo(w * 0.798, h * 0.170)
      ..lineTo(w * 0.836, h * 0.146)
      ..lineTo(w * 0.828, h * 0.116)
      ..lineTo(w * 0.854, h * 0.102)
      ..lineTo(w * 0.882, h * 0.074)
      ..lineTo(w * 0.874, h * 0.050)
      ..lineTo(w * 0.895, h * 0.028)
      ..lineTo(w * 0.912, 0.0)
      ..close();

    canvas.drawPath(trMainFissure, fillPaint);

    // Cross-Fault Ribbon 1: Horizontal shear toward right perimeter
    final Path trCrossFissure1 = Path()
      ..moveTo(w * 0.858, h * 0.098)
      ..lineTo(w * 0.890, h * 0.092)
      ..lineTo(w * 0.918, h * 0.108)
      ..lineTo(w * 0.950, h * 0.102)
      ..lineTo(w * 0.978, h * 0.120)
      ..lineTo(w * 1.000, h * 0.116)
      // Return edge
      ..lineTo(w * 1.000, h * 0.121)
      ..lineTo(w * 0.974, h * 0.125)
      ..lineTo(w * 0.948, h * 0.107)
      ..lineTo(w * 0.916, h * 0.112)
      ..lineTo(w * 0.888, h * 0.096)
      ..lineTo(w * 0.854, h * 0.102)
      ..close();

    canvas.drawPath(trCrossFissure1, fillPaint);

    // Cross-Fault Ribbon 2: Downward vertical shear fault
    final Path trCrossFissure2 = Path()
      ..moveTo(w * 0.802, h * 0.165)
      ..lineTo(w * 0.818, h * 0.198)
      ..lineTo(w * 0.848, h * 0.220)
      ..lineTo(w * 0.872, h * 0.260)
      ..lineTo(w * 0.902, h * 0.282)
      ..lineTo(w * 0.918, h * 0.310)
      // Return edge
      ..lineTo(w * 0.914, h * 0.312)
      ..lineTo(w * 0.896, h * 0.286)
      ..lineTo(w * 0.868, h * 0.264)
      ..lineTo(w * 0.842, h * 0.224)
      ..lineTo(w * 0.814, h * 0.200)
      ..lineTo(w * 0.798, h * 0.170)
      ..close();

    canvas.drawPath(trCrossFissure2, fillPaint);

    // Enclosing Cross-Joint: Connects the two faults to create a fractured stone cell
    final Path trCellConnector = Path()
      ..moveTo(w * 0.918, h * 0.108)
      ..lineTo(w * 0.908, h * 0.158)
      ..lineTo(w * 0.928, h * 0.202)
      ..lineTo(w * 0.872, h * 0.260);

    canvas.drawPath(trCellConnector, glowPaint);
    canvas.drawPath(trCellConnector, linePaint);
    canvas.drawPath(trCellConnector, hairlinePaint);

    // Sharp hairline tension fractures
    final Path trTensionCracks = Path()
      // Upper top corner crack
      ..moveTo(w * 0.900, h * 0.026)
      ..lineTo(w * 0.940, h * 0.020)
      ..lineTo(w * 0.975, h * 0.006)
      // Right edge micro-crack
      ..moveTo(w * 0.950, h * 0.102)
      ..lineTo(w * 0.962, h * 0.145)
      ..lineTo(w * 0.990, h * 0.168)
      // Bottom terminal tension line
      ..moveTo(w * 0.690, h * 0.218)
      ..lineTo(w * 0.655, h * 0.226)
      ..lineTo(w * 0.630, h * 0.222)
      // Stepped crack off lower fault
      ..moveTo(w * 0.848, h * 0.220)
      ..lineTo(w * 0.832, h * 0.258)
      ..lineTo(w * 0.840, h * 0.288);

    canvas.drawPath(trTensionCracks, glowPaint);
    canvas.drawPath(trTensionCracks, linePaint);
    canvas.drawPath(trTensionCracks, hairlinePaint);

    // Angular gold spall flakes
    _paintAngularGoldSpalls(canvas, fillPaint, [
      _Spall(Offset(w * 0.888, h * 0.038), 1.8, 1.0, 0.4),
      _Spall(Offset(w * 0.846, h * 0.088), 1.5, 0.9, -0.6),
      _Spall(Offset(w * 0.905, h * 0.100), 2.0, 1.1, 0.2),
      _Spall(Offset(w * 0.935, h * 0.128), 1.4, 0.8, 0.8),
      _Spall(Offset(w * 0.812, h * 0.182), 1.6, 0.9, -0.3),
      _Spall(Offset(w * 0.860, h * 0.244), 1.5, 0.8, 0.5),
      _Spall(Offset(w * 0.748, h * 0.194), 1.3, 0.7, 0.1),
    ]);
  }

  /// Bottom-Left architectural wall crack (tight in extreme corner)
  void _paintBottomLeftWallCrack(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Rect bounds = Rect.fromLTWH(0, h * 0.75, w * 0.30, h * 0.25);
    final Shader goldShader = const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: _bottomLeftGoldColors,
      stops: _bottomLeftStops,
    ).createShader(bounds);

    final Paint fillPaint = Paint()
      ..shader = goldShader
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint glowPaint = Paint()
      ..color = AppColorLocker.imperialGold.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final Paint linePaint = Paint()
      ..shader = goldShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    final Paint hairlinePaint = Paint()
      ..color = AppColorLocker.paleGold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    // Main Tectonic Fracture Ribbon 2 (Tight in bottom-left corner)
    final Path blMainFissure = Path()
      // Upper jagged fracture contour
      ..moveTo(0.0, h * 0.800)
      ..lineTo(w * 0.035, h * 0.790)
      ..lineTo(w * 0.068, h * 0.810) // 95° shear jog
      ..lineTo(w * 0.104, h * 0.804) // Nodal junction 1
      ..lineTo(w * 0.136, h * 0.835) // Stepped shear drop
      ..lineTo(w * 0.172, h * 0.845) // Nodal junction 2
      ..lineTo(w * 0.188, h * 0.885) // Vertical shear drop
      ..lineTo(w * 0.216, h * 0.908)
      ..lineTo(w * 0.230, h * 0.952) // Vertical fault step
      ..lineTo(w * 0.252, h * 0.974)
      ..lineTo(w * 0.262, h * 1.000)
      // Lower return contour
      ..lineTo(w * 0.257, h * 1.000)
      ..lineTo(w * 0.246, h * 0.976)
      ..lineTo(w * 0.224, h * 0.956)
      ..lineTo(w * 0.211, h * 0.912)
      ..lineTo(w * 0.182, h * 0.890)
      ..lineTo(w * 0.166, h * 0.850)
      ..lineTo(w * 0.131, h * 0.840)
      ..lineTo(w * 0.099, h * 0.809)
      ..lineTo(w * 0.064, h * 0.815)
      ..lineTo(w * 0.031, h * 0.795)
      ..lineTo(0.0, h * 0.805)
      ..close();

    canvas.drawPath(blMainFissure, fillPaint);

    // Cross-Fault Ribbon 1: Ascending branch
    final Path blAscendingFissure = Path()
      ..moveTo(w * 0.104, h * 0.804)
      ..lineTo(w * 0.120, h * 0.765)
      ..lineTo(w * 0.160, h * 0.742)
      ..lineTo(w * 0.188, h * 0.712) // Diagonal tension step
      ..lineTo(w * 0.224, h * 0.696)
      ..lineTo(w * 0.250, h * 0.680)
      // Return edge
      ..lineTo(w * 0.246, h * 0.683)
      ..lineTo(w * 0.219, h * 0.699)
      ..lineTo(w * 0.184, h * 0.716)
      ..lineTo(w * 0.155, h * 0.746)
      ..lineTo(w * 0.115, h * 0.770)
      ..lineTo(w * 0.099, h * 0.809)
      ..close();

    canvas.drawPath(blAscendingFissure, fillPaint);

    // Cross-Fault Ribbon 2: Stepped lower shear fault
    final Path blLowerFissure = Path()
      ..moveTo(w * 0.068, h * 0.810)
      ..lineTo(w * 0.064, h * 0.858)
      ..lineTo(w * 0.088, h * 0.890)
      ..lineTo(w * 0.094, h * 0.935)
      ..lineTo(w * 0.120, h * 0.968)
      ..lineTo(w * 0.136, h * 1.000)
      // Return edge
      ..lineTo(w * 0.131, h * 1.000)
      ..lineTo(w * 0.115, h * 0.971)
      ..lineTo(w * 0.089, h * 0.938)
      ..lineTo(w * 0.083, h * 0.893)
      ..lineTo(w * 0.059, h * 0.861)
      ..lineTo(w * 0.064, h * 0.815)
      ..close();

    canvas.drawPath(blLowerFissure, fillPaint);

    // Enclosing Cross-Joint: Connects ascending fault with main fracture
    final Path blBlockConnector = Path()
      ..moveTo(w * 0.160, h * 0.742)
      ..lineTo(w * 0.179, h * 0.790)
      ..lineTo(w * 0.172, h * 0.845);

    canvas.drawPath(blBlockConnector, glowPaint);
    canvas.drawPath(blBlockConnector, linePaint);
    canvas.drawPath(blBlockConnector, hairlinePaint);

    // Sharp hairline tension micro-cracks
    final Path blTensionCracks = Path()
      // Ascending apex extension
      ..moveTo(w * 0.250, h * 0.680)
      ..lineTo(w * 0.282, h * 0.670)
      ..lineTo(w * 0.305, h * 0.676)
      // Middle plate transverse fissure
      ..moveTo(w * 0.188, h * 0.885)
      ..lineTo(w * 0.220, h * 0.870)
      ..lineTo(w * 0.256, h * 0.886)
      // Left lower wall corner tension crack
      ..moveTo(w * 0.088, h * 0.890)
      ..lineTo(w * 0.052, h * 0.910)
      ..lineTo(w * 0.028, h * 0.942)
      // Main shear branch extension
      ..moveTo(w * 0.188, h * 0.712)
      ..lineTo(w * 0.208, h * 0.668)
      ..lineTo(w * 0.230, h * 0.646);

    canvas.drawPath(blTensionCracks, glowPaint);
    canvas.drawPath(blTensionCracks, linePaint);
    canvas.drawPath(blTensionCracks, hairlinePaint);

    // Angular gold spall flakes
    _paintAngularGoldSpalls(canvas, fillPaint, [
      _Spall(Offset(w * 0.052, h * 0.800), 1.8, 1.0, -0.4),
      _Spall(Offset(w * 0.088, h * 0.794), 1.4, 0.8, 0.7),
      _Spall(Offset(w * 0.148, h * 0.826), 2.0, 1.1, 0.3),
      _Spall(Offset(w * 0.132, h * 0.756), 1.5, 0.9, -0.5),
      _Spall(Offset(w * 0.204, h * 0.704), 1.7, 1.0, 0.6),
      _Spall(Offset(w * 0.074, h * 0.876), 1.3, 0.8, 0.2),
      _Spall(Offset(w * 0.108, h * 0.924), 1.6, 0.9, -0.3),
      _Spall(Offset(w * 0.178, h * 0.868), 1.7, 1.0, 0.4),
    ]);
  }

  /// Draws sharp, faceted angular gold spalls
  void _paintAngularGoldSpalls(Canvas canvas, Paint paint, List<_Spall> spalls) {
    if (spalls.isEmpty) return;
    final Path spallBatch = Path();
    for (final s in spalls) {
      final double x = s.center.dx;
      final double y = s.center.dy;
      final double rx = s.rx;
      final double ry = s.ry;

      spallBatch
        ..moveTo(x - rx, y + ry * 0.2)
        ..lineTo(x - rx * 0.2, y - ry)
        ..lineTo(x + rx * 0.9, y - ry * 0.5)
        ..lineTo(x + rx, y + ry * 0.4)
        ..lineTo(x + rx * 0.1, y + ry)
        ..lineTo(x - rx * 0.8, y + ry * 0.8)
        ..close();
    }
    canvas.drawPath(spallBatch, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Spall {
  final Offset center;
  final double rx;
  final double ry;
  final double angle;

  const _Spall(this.center, this.rx, this.ry, this.angle);
}
