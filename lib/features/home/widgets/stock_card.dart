import 'package:flutter/material.dart';
import '../../../core/models/stock_model.dart';
import '../../../utils/app_color_locker.dart';

class StockCardData {
  final String ticker;
  final String companyName;
  final String currentPrice;
  final String dailyChangeFormatted;
  final String dailyChangePercentFormatted;
  final String dailyCombinedFormatted;
  final String sentimentTextFormatted;
  final double dailyChange;
  final double dailyChangePercent;
  final double sentimentScore;
  final bool isPositive;
  final StockTrend trend;
  final IconData logoIcon;
  final List<double> sparklinePoints;
  final bool isPinned;
  final bool isGraphExpanded;
  final String selectedTimeframe;

  const StockCardData({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.dailyChangeFormatted,
    required this.dailyChangePercentFormatted,
    required this.dailyCombinedFormatted,
    required this.sentimentTextFormatted,
    required this.dailyChange,
    required this.dailyChangePercent,
    required this.sentimentScore,
    required this.isPositive,
    this.trend = StockTrend.neutral,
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
    final StockTrend trend = model.trendFor(selectedTimeframe);
    final bool isPositive = model.isPositiveFor(selectedTimeframe);
    final List<double> points = model.timeframeSparklines[selectedTimeframe] ??
        model.timeframeSparklines[selectedTimeframe == '7D' ? '1W' : '1D'] ??
        model.timeframeSparklines['1D'] ??
        const [10.0, 10.0];

    final double score =
        (selectedTimeframe == '7D' || selectedTimeframe == '1W')
            ? model.sentimentScore7D
            : model.sentimentScore;

    return StockCardData(
      ticker: model.ticker,
      companyName: model.companyName,
      currentPrice: model.formattedCurrentPrice,
      dailyChangeFormatted: model.formattedChangeFor(selectedTimeframe),
      dailyChangePercentFormatted:
          model.formattedChangePercentFor(selectedTimeframe),
      dailyCombinedFormatted: model.formattedCombinedFor(selectedTimeframe),
      sentimentTextFormatted:
          model.formattedSentimentTextFor(selectedTimeframe),
      dailyChange: (selectedTimeframe == '7D' || selectedTimeframe == '1W')
          ? model.change7D
          : model.dailyChange,
      dailyChangePercent:
          (selectedTimeframe == '7D' || selectedTimeframe == '1W')
              ? model.changePercent7D
              : model.dailyChangePercent,
      sentimentScore: score,
      isPositive: isPositive,
      trend: trend,
      logoIcon: model.logoIcon,
      sparklinePoints: points,
      isPinned: isPinned,
      isGraphExpanded: isGraphExpanded,
      selectedTimeframe: selectedTimeframe,
    );
  }

  /// Creates a copy of [StockCardData] with given fields updated
  StockCardData copyWith({
    String? ticker,
    String? companyName,
    String? currentPrice,
    String? dailyChangeFormatted,
    String? dailyChangePercentFormatted,
    String? dailyCombinedFormatted,
    String? sentimentTextFormatted,
    double? dailyChange,
    double? dailyChangePercent,
    double? sentimentScore,
    bool? isPositive,
    StockTrend? trend,
    IconData? logoIcon,
    List<double>? sparklinePoints,
    bool? isPinned,
    bool? isGraphExpanded,
    String? selectedTimeframe,
  }) {
    return StockCardData(
      ticker: ticker ?? this.ticker,
      companyName: companyName ?? this.companyName,
      currentPrice: currentPrice ?? this.currentPrice,
      dailyChangeFormatted: dailyChangeFormatted ?? this.dailyChangeFormatted,
      dailyChangePercentFormatted:
          dailyChangePercentFormatted ?? this.dailyChangePercentFormatted,
      dailyCombinedFormatted:
          dailyCombinedFormatted ?? this.dailyCombinedFormatted,
      sentimentTextFormatted:
          sentimentTextFormatted ?? this.sentimentTextFormatted,
      dailyChange: dailyChange ?? this.dailyChange,
      dailyChangePercent: dailyChangePercent ?? this.dailyChangePercent,
      sentimentScore: sentimentScore ?? this.sentimentScore,
      isPositive: isPositive ?? this.isPositive,
      trend: trend ?? this.trend,
      logoIcon: logoIcon ?? this.logoIcon,
      sparklinePoints: sparklinePoints ?? this.sparklinePoints,
      isPinned: isPinned ?? this.isPinned,
      isGraphExpanded: isGraphExpanded ?? this.isGraphExpanded,
      selectedTimeframe: selectedTimeframe ?? this.selectedTimeframe,
    );
  }
}

/// Split 3:5 Stock Card Widget for Market Watchlist & Daily Sentiment Tracking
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
    // Softer, Luxurious Top-Left to Bottom-Right Gradient Lighting for Accent Block
    final Gradient accentGradient = data.trend == StockTrend.bullish
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColorLocker.emeraldHighlight, // Top-left soft emerald highlight
              AppColorLocker.emeraldDeep, // Bottom-right deep muted jade
            ],
          )
        : data.trend == StockTrend.bearish
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColorLocker.wineHighlight, // Top-left soft wine crimson highlight
                  AppColorLocker.wineDeep, // Bottom-right deep muted burgundy
                ],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColorLocker.titaniumHighlight, // Top-left matte titanium slate highlight
                  AppColorLocker.titaniumDeep, // Bottom-right deep titanium charcoal
                ],
              );

    // Subtle Ambient Gradient for Right Charcoal Section
    final Gradient rightColumnGradient = data.trend == StockTrend.bullish
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColorLocker.cardCharcoal,
              AppColorLocker.cardCharcoal,
              AppColorLocker.emeraldHighlight.withValues(alpha: 0.22),
            ],
            stops: const [0.0, 0.45, 1.0],
          )
        : data.trend == StockTrend.bearish
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColorLocker.cardCharcoal,
                  AppColorLocker.cardCharcoal,
                  AppColorLocker.wineHighlight.withValues(alpha: 0.22),
                ],
                stops: const [0.0, 0.45, 1.0],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColorLocker.cardCharcoal,
                  AppColorLocker.cardCharcoal,
                  AppColorLocker.titaniumAmbient.withValues(alpha: 0.22),
                ],
                stops: const [0.0, 0.45, 1.0],
              );

    final double cardHeight = data.isGraphExpanded ? 240.0 : 130.0;
    final Color trendTextColor = data.trend == StockTrend.bullish
        ? AppColorLocker.neonGreen
        : data.trend == StockTrend.bearish
            ? AppColorLocker.charcoalRed
            : AppColorLocker.titaniumGrey;

    final Color sentimentTextColor = data.sentimentScore > 0
        ? AppColorLocker.neonGreen
        : data.sentimentScore < 0
            ? AppColorLocker.charcoalRed
            : AppColorLocker.titaniumGrey;

    final Color graphLineColor = data.trend == StockTrend.bullish
        ? AppColorLocker.emeraldSparkline
        : data.trend == StockTrend.bearish
            ? AppColorLocker.wineSparkline
            : AppColorLocker.titaniumSparkline;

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
              // Left Column: 3:5 ratio accent block (Smooth color morph transition)
              Expanded(
                flex: 3,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    gradient: accentGradient,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Rounded Square Logo Badge (40x40, R12)
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          data.logoIcon,
                          color: AppColorLocker.pureWhite,
                          size: 22,
                        ),
                      ),

                      // Middle Minimalist Luxury Sentiment Tag (Expands dynamically when graph expands)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        width: data.isGraphExpanded ? double.infinity : null,
                        padding: EdgeInsets.symmetric(
                          horizontal: data.isGraphExpanded ? 8 : 6,
                          vertical: data.isGraphExpanded ? 6 : 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(
                              alpha: data.isGraphExpanded ? 0.35 : 0.28),
                          borderRadius: BorderRadius.circular(
                              data.isGraphExpanded ? 8 : 5),
                          border: Border.all(
                            color: Colors.white.withValues(
                                alpha: data.isGraphExpanded ? 0.16 : 0.12),
                            width: 0.8,
                          ),
                        ),
                        child: data.isGraphExpanded
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${data.selectedTimeframe} SENTIMENT',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColorLocker.pureWhite
                                          .withValues(alpha: 0.50),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 350),
                                      curve: Curves.easeInOut,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: sentimentTextColor,
                                        letterSpacing: 0.2,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                      child: Text(data.sentimentTextFormatted),
                                    ),
                                  ),
                                ],
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AnimatedDefaultTextStyle(
                                  duration:
                                      const Duration(milliseconds: 350),
                                  curve: Curves.easeInOut,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: sentimentTextColor,
                                    letterSpacing: 0.2,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                  child: Text(data.sentimentTextFormatted),
                                ),
                              ),
                      ),

                      // Bottom Ticker Symbol (Inter Font)
                      Text(
                        data.ticker,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.95),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Right Column: 3:5 ratio (5 parts) Dark Charcoal Container (Smooth color morph transition)
              Expanded(
                flex: 5,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    gradient: rightColumnGradient,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Primary Quote Area
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero Number: Single-Share Price (e.g. $189.84)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              data.currentPrice.isNotEmpty
                                  ? data.currentPrice
                                  : '\$0.00',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColorLocker.pureWhite,
                                letterSpacing: -0.5,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),

                          // Sub-data Row: Single-Share Point & Percentage Change (Smooth color transition)
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: trendTextColor,
                              letterSpacing: -0.2,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            child: Text(
                              data.dailyCombinedFormatted.isNotEmpty
                                  ? data.dailyCombinedFormatted
                                  : '--',
                            ),
                          ),
                        ],
                      ),

                      // Middle Subtitle: Company Name / Ticker
                      Text(
                        '${data.companyName} / ${data.ticker}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.45),
                        ),
                      ),

                      // Animated Expanded Graph View (50px canvas + 28px timeframe bar)
                      AnimatedCrossFade(
                        firstChild: const SizedBox(height: 0, width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: TweenAnimationBuilder<Color?>(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                  tween: ColorTween(
                                    end: graphLineColor,
                                  ),
                                  builder: (context, color, child) {
                                    return CustomPaint(
                                      painter: _ExpandedGraphPainter(
                                        points: data.sparklinePoints,
                                        lineColor: color ?? graphLineColor,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 6),
                              _TimeframeSelectorBar(
                                selectedTimeframe: data.selectedTimeframe,
                                onSelected: (tf) => onTimeframeSelected?.call(tf),
                              ),
                            ],
                          ),
                        ),
                        crossFadeState: data.isGraphExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 300),
                      ),

                      // Bottom Action Buttons Row (Pin, Predict, Graph Expand grouped together)
                      SizedBox(
                        height: 28,
                        child: Row(
                          children: [
                            // Button 1: Pin / Unpin Button (Diagonal Pintotop.png)
                            GestureDetector(
                              onTap: onPinTap,
                              child: Image.asset(
                                'assets/icon/Pintotop.png',
                                width: 18,
                                height: 18,
                                color: data.isPinned
                                    ? AppColorLocker.imperialGold
                                    : AppColorLocker.pureWhite
                                        .withValues(alpha: 0.55),
                                errorBuilder: (context, error, stackTrace) => Icon(
                                  Icons.push_pin_rounded,
                                  size: 18,
                                  color: data.isPinned
                                      ? AppColorLocker.imperialGold
                                      : AppColorLocker.pureWhite
                                          .withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Button 2: Minimalist Predict Pill Button
                            GestureDetector(
                              onTap: onPredictTap,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/icon/Nav_predict.png',
                                      width: 12,
                                      height: 12,
                                      color: AppColorLocker.paleGold,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(
                                        Icons.auto_graph_rounded,
                                        size: 12,
                                        color: AppColorLocker.paleGold,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Text(
                                      'Forecast',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColorLocker.pureWhite,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Button 3: Graph Expand / Compress Bar Chart Icon (Right next to Predict button)
                            GestureDetector(
                              onTap: onGraphTap,
                              child: Image.asset(
                                'assets/icon/Graph.png',
                                width: 22,
                                height: 22,
                                color: data.isGraphExpanded
                                    ? AppColorLocker.imperialGold
                                    : AppColorLocker.pureWhite
                                        .withValues(alpha: 0.55),
                                errorBuilder: (context, error, stackTrace) => Icon(
                                  Icons.bar_chart_rounded,
                                  size: 22,
                                  color: data.isGraphExpanded
                                      ? AppColorLocker.imperialGold
                                      : AppColorLocker.pureWhite
                                          .withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ],
                        ),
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

/// Tactile Timeframe Selector Bar for expanded graph view
class _TimeframeSelectorBar extends StatelessWidget {
  final String selectedTimeframe;
  final ValueChanged<String> onSelected;

  const _TimeframeSelectorBar({
    required this.selectedTimeframe,
    required this.onSelected,
  });

  static const List<String> _timeframes = ['1D', '7D'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColorLocker.obsidianBlack.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double segmentWidth =
              constraints.maxWidth / _timeframes.length;
          final int rawIndex = _timeframes.indexOf(selectedTimeframe);
          final int selectedIndex = rawIndex >= 0
              ? rawIndex
              : (selectedTimeframe == '1W' ? 1 : 0);

          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 250),
                curve: Curves.fastOutSlowIn,
                left: selectedIndex >= 0 ? selectedIndex * segmentWidth : 0,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColorLocker.imperialGold,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              Row(
                children: _timeframes.map((tf) {
                  final bool isSelected = tf == selectedTimeframe ||
                      (selectedTimeframe == '1W' && tf == '7D');
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(tf),
                      child: Container(
                        color: Colors.transparent,
                        alignment: Alignment.center,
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
                            fontFeatures: const [FontFeature.tabularFigures()],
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
  final Color lineColor;

  _ExpandedGraphPainter({
    required this.points,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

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
        final double prevX = (i - 1) * stepX;
        final double prevNormalizedY = (points[i - 1] - minY) / rangeY;
        final double prevY = size.height -
            (prevNormalizedY * size.height * 0.75 + size.height * 0.1);

        final double controlX1 = prevX + (stepX / 2);
        final double controlY1 = prevY;
        final double controlX2 = prevX + (stepX / 2);
        final double controlY2 = y;

        path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
      }
    }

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
    return oldDelegate.lineColor != lineColor || oldDelegate.points != points;
  }
}
