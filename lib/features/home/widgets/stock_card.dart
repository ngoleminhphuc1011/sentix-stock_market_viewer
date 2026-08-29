import 'package:flutter/material.dart';
import '../../../core/models/stock_model.dart';
import '../../../utils/app_color_locker.dart';

class StockCardData {
  final String ticker;
  final String companyName;
  final String currentPrice;
  final String totalValue;
  final String valueChange;
  final String changePercent;
  final bool isPositive;
  final IconData logoIcon;
  final List<double> sparklinePoints;
  final bool isPinned;
  final bool isGraphExpanded;
  final String selectedTimeframe;

  const StockCardData({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.totalValue,
    required this.valueChange,
    required this.changePercent,
    required this.isPositive,
    required this.logoIcon,
    required this.sparklinePoints,
    this.isPinned = false,
    this.isGraphExpanded = false,
    this.selectedTimeframe = '1D',
  });

  /// Factory constructor adapting a [StockModel] domain object into UI card data
  factory StockCardData.fromModel(
    StockModel model, {
    bool isPinned = false,
    bool isGraphExpanded = false,
    String selectedTimeframe = '1D',
  }) {
    return StockCardData(
      ticker: model.ticker,
      companyName: model.companyName,
      currentPrice: model.formattedCurrentPrice,
      totalValue: model.formattedTotalValue,
      valueChange: model.formattedValueChange,
      changePercent: model.formattedChangePercent,
      isPositive: model.isPositive,
      logoIcon: model.logoIcon,
      sparklinePoints: model.timeframeSparklines[selectedTimeframe] ??
          model.timeframeSparklines['1D'] ??
          const [10.0, 10.0],
      isPinned: isPinned,
      isGraphExpanded: isGraphExpanded,
      selectedTimeframe: selectedTimeframe,
    );
  }
}

/// Split 3:5 Stock Card Widget featuring 3 core action buttons (Pin, Predict + text, Graph expand/compress)
class StockCard extends StatelessWidget {
  final StockCardData data;
  final VoidCallback? onTap;
  final VoidCallback? onPinTap;
  final VoidCallback? onPredictTap;
  final VoidCallback? onGraphTap;
  final ValueChanged<String>? onTimeframeSelected;

  const StockCard({
    super.key,
    required this.data,
    this.onTap,
    this.onPinTap,
    this.onPredictTap,
    this.onGraphTap,
    this.onTimeframeSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Unique Top-Left to Bottom-Right Gradient Lighting
    final Gradient accentGradient = data.isPositive
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF00C853), // Top-left bright green corner highlight
              Color(0xFF00662A), // Bottom-right deep forest emerald
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEF4444), // Top-left bright crimson corner highlight
              Color(0xFF8B000C), // Bottom-right deep ruby maroon
            ],
          );

    final Color badgeBgColor = data.isPositive
        ? const Color(0xFF003816)
        : const Color(0xFF4A0007);

    final Color badgeTextColor = data.isPositive
        ? const Color(0xFF00FF66)
        : const Color(0xFFFF4D4D);

    final double cardHeight = data.isGraphExpanded ? 210.0 : 124.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: data.isPinned
              ? AppColorLocker.imperialGold.withValues(alpha: 0.6)
              : data.isGraphExpanded
                  ? AppColorLocker.imperialGold.withValues(alpha: 0.4)
                  : AppColorLocker.pureWhite.withValues(alpha: 0.08),
          width: data.isPinned ? 1.5 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Row(
            children: [
              // Left Column: 3:5 ratio with top-left gradient lighting
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: accentGradient,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Circular Logo Badge
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          data.logoIcon,
                          color: AppColorLocker.pureWhite,
                          size: 16,
                        ),
                      ),

                      // Middle Percentage Change
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          data.changePercent,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColorLocker.pureWhite,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),

                      // Bottom Price Per Share
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          data.currentPrice,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColorLocker.pureWhite
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Right Column: 3:5 ratio (5 parts) Dark Charcoal Container
              Expanded(
                flex: 5,
                child: Container(
                  color: const Color(0xFF141718),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Total Value + Price Change Badge
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                data.totalValue,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColorLocker.pureWhite,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Value Change Badge Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBgColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              data.valueChange,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: badgeTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Middle: Subtitle Ticker Pair
                      Text(
                        '${data.companyName} / ${data.ticker}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.55),
                        ),
                      ),

                      // Expanded Mock Graph View (Appears smoothly under stock name when graph icon is active)
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 350),
                        crossFadeState: data.isGraphExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Expanded Stock Graph Canvas
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _ExpandedGraphPainter(
                                    points: data.sparklinePoints,
                                    isPositive: data.isPositive,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Tactile Sliding Timeframe Selector Bar
                              _TimeframeSelectorBar(
                                selectedTimeframe: data.selectedTimeframe,
                                onSelected: (tf) => onTimeframeSelected?.call(tf),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Bottom Row: 3 Action Buttons (1. Pin, 2. Predict Icon + Word next to Pin, 3. Graph)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left Group: Pin + Predict Pill Button
                          Row(
                            children: [
                              // Button 1: Pin to Top
                              GestureDetector(
                                onTap: onPinTap,
                                child: Image.asset(
                                  'assets/icon/Pintotop.png',
                                  width: 20,
                                  height: 20,
                                  color: data.isPinned
                                      ? AppColorLocker.imperialGold
                                      : AppColorLocker.pureWhite
                                          .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Button 2: Predict Icon + Word (next to Pin)
                              GestureDetector(
                                onTap: onPredictTap,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColorLocker.pureWhite
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColorLocker.pureWhite
                                          .withValues(alpha: 0.12),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/icon/Nav_predict.png',
                                        width: 13,
                                        height: 13,
                                        color: AppColorLocker.paleGold,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Predict',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColorLocker.paleGold,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Button 3: Show Graph (Turns yellow when pressed/active)
                          GestureDetector(
                            onTap: onGraphTap,
                            child: Image.asset(
                              'assets/icon/Graph.png',
                              width: 20,
                              height: 20,
                              color: data.isGraphExpanded
                                  ? AppColorLocker.imperialGold
                                  : AppColorLocker.pureWhite
                                      .withValues(alpha: 0.70),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smooth sliding & scaling timeframe selector bar
class _TimeframeSelectorBar extends StatelessWidget {
  final String selectedTimeframe;
  final ValueChanged<String> onSelected;

  static const List<String> _options = ['1D', '1W', '1M', '1Y', 'ALL'];

  const _TimeframeSelectorBar({
    required this.selectedTimeframe,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _options.indexOf(selectedTimeframe);
    final int validIndex = selectedIndex == -1 ? 0 : selectedIndex;

    return SizedBox(
      height: 22,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double totalWidth = constraints.maxWidth;
          final double itemWidth = totalWidth / _options.length;

          return Stack(
            children: [
              // Sliding Solid Yellow Square Background Indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.fastOutSlowIn,
                left: validIndex * itemWidth,
                top: 0,
                width: itemWidth,
                height: 22,
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 140),
                  scale: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColorLocker.imperialGold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              // Timeframe Text Labels
              Row(
                children: _options.map((tf) {
                  final bool isSelected = tf == selectedTimeframe;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(tf),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF141718)
                                : AppColorLocker.pureWhite
                                    .withValues(alpha: 0.50),
                          ),
                          child: Text(tf),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Custom painter rendering smooth gradient-filled stock chart when expanded
class _ExpandedGraphPainter extends CustomPainter {
  final List<double> points;
  final bool isPositive;

  _ExpandedGraphPainter({
    required this.points,
    required this.isPositive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final Color lineColor = isPositive
        ? const Color(0xFF00FF66)
        : const Color(0xFFFF4D4D);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double minY = points.reduce((a, b) => a < b ? a : b);
    final double maxY = points.reduce((a, b) => a > b ? a : b);
    final double rangeY = (maxY - minY) == 0 ? 1.0 : (maxY - minY);

    final path = Path();
    final double stepX = size.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final double x = i * stepX;
      final double normalizedY = (points[i] - minY) / rangeY;
      final double y =
          size.height - (normalizedY * size.height * 0.75 + size.height * 0.1);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw area gradient fill under line
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _ExpandedGraphPainter oldDelegate) {
    return oldDelegate.isPositive != isPositive || oldDelegate.points != points;
  }
}
