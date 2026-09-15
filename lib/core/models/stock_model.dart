import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Represents the market direction trend for a stock quote
enum StockTrend { bullish, bearish, neutral }

/// Financial stock data model representing single-share market quotes & daily sentiment.
/// Built with JSON parsing support for real-time market API streams.
class StockModel {
  final String ticker;
  final String companyName;
  final double currentPrice;
  final double dailyChange;
  final double dailyChangePercent;
  final double change5D;
  final double changePercent5D;
  final double change7D;
  final double changePercent7D;
  final double sentimentScore;
  final double sentimentScore5D;
  final double sentimentScore7D;
  final IconData logoIcon;
  final String? logoUrl;
  final Map<String, List<double>> timeframeSparklines;

  const StockModel({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.dailyChange,
    required this.dailyChangePercent,
    this.change5D = 0.0,
    this.changePercent5D = 0.0,
    this.change7D = 0.0,
    this.changePercent7D = 0.0,
    required this.sentimentScore,
    this.sentimentScore5D = 0.0,
    this.sentimentScore7D = 0.0,
    required this.logoIcon,
    this.logoUrl,
    required this.timeframeSparklines,
  });

  /// Factory constructor to construct a [StockModel] from JSON / API responses
  factory StockModel.fromJson(
    Map<String, dynamic> json, {
    String? baseUrl,
  }) {
    final double changePct =
        (json['dailyChangePercent'] as num?)?.toDouble() ??
            (json['percentChange'] as num?)?.toDouble() ??
            0.0;
    final double change5D = (json['change5D'] as num?)?.toDouble() ??
        (json['change7D'] as num?)?.toDouble() ??
        0.0;
    final double changePercent5D =
        (json['changePercent5D'] as num?)?.toDouble() ??
            (json['changePercent7D'] as num?)?.toDouble() ??
            0.0;
    final double sentiment =
        (json['sentimentScore'] as num?)?.toDouble() ?? (changePct / 10.0);
    final double sentiment5D =
        (json['sentimentScore5D'] as num?)?.toDouble() ??
            (changePercent5D / 10.0);

    final Map<String, List<double>> sparklines = {};
    if (json['timeframeSparklines'] != null &&
        json['timeframeSparklines'] is Map) {
      final rawMap = json['timeframeSparklines'] as Map<String, dynamic>;
      rawMap.forEach((key, value) {
        if (value is List) {
          sparklines[key] = value
              .map((e) => (e as num?)?.toDouble() ?? 100.0)
              .toList(growable: false);
        }
      });
    }

    // Ensure both 5D and 7D keys are populated for backwards compatibility
    if (!sparklines.containsKey('5D') && sparklines.containsKey('7D')) {
      sparklines['5D'] = sparklines['7D']!;
    }
    if (!sparklines.containsKey('7D') && sparklines.containsKey('5D')) {
      sparklines['7D'] = sparklines['5D']!;
    }

    final String? rawLogo = json['logoUrl'] as String?;
    final String? resolvedLogo = _resolveLogoUrl(
      rawLogo,
      ticker: json['ticker'] as String?,
      baseUrl: baseUrl,
    );

    return StockModel(
      ticker: (json['ticker'] as String?) ?? '--',
      companyName: (json['companyName'] as String?) ?? '--',
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      dailyChange: (json['dailyChange'] as num?)?.toDouble() ??
          (json['valueChange'] as num?)?.toDouble() ??
          0.0,
      dailyChangePercent: changePct,
      change5D: change5D,
      changePercent5D: changePercent5D,
      change7D: change5D,
      changePercent7D: changePercent5D,
      sentimentScore: sentiment,
      sentimentScore5D: sentiment5D,
      sentimentScore7D: sentiment5D,
      logoIcon: _resolveLogoIcon(json['ticker'] as String?),
      logoUrl: resolvedLogo,
      timeframeSparklines: sparklines,
    );
  }

  static String? _resolveLogoUrl(
    String? rawUrl, {
    String? ticker,
    String? baseUrl,
  }) {
    if (rawUrl != null && rawUrl.startsWith('http') && !rawUrl.contains('localhost:8000')) {
      return rawUrl;
    }

    if (ticker != null && ticker.isNotEmpty) {
      final clean = ticker.toUpperCase();
      if (clean == 'BRK-B' || clean == 'BRK') {
        return 'https://financialmodelingprep.com/image-stock/BRK.B.png';
      }
      if (clean == 'SPCX') {
        return 'https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://spacex.com&size=128';
      }
      if (clean == '2222.SR') {
        return 'https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://aramco.com&size=128';
      }
      return 'https://financialmodelingprep.com/image-stock/$clean.png';
    }

    return rawUrl;
  }

  static IconData _resolveLogoIcon(String? ticker) {
    switch (ticker?.toUpperCase()) {
      case 'AAPL':
        return Icons.apple;
      case 'GOOGL':
      case 'GOOG':
        return Icons.g_mobiledata_rounded;
      case 'MSFT':
        return Icons.window_rounded;
      case 'AMZN':
        return Icons.shopping_bag_rounded;
      case 'NVDA':
        return Icons.memory_rounded;
      case 'TSLA':
        return Icons.electric_car_rounded;
      case 'META':
        return Icons.all_inclusive_rounded;
      case 'BRK-B':
      case 'BRK.B':
      case 'BRK':
        return Icons.account_balance_rounded;
      case 'AVGO':
        return Icons.developer_board_rounded;
      case 'JPM':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.show_chart_rounded;
    }
  }

  /// Converts model instance to JSON map for API sending or persistence
  Map<String, dynamic> toJson() {
    return {
      'ticker': ticker,
      'companyName': companyName,
      'currentPrice': currentPrice,
      'dailyChange': dailyChange,
      'dailyChangePercent': dailyChangePercent,
      'change5D': change5D,
      'changePercent5D': changePercent5D,
      'change7D': change7D,
      'changePercent7D': changePercent7D,
      'sentimentScore': sentimentScore,
      'sentimentScore5D': sentimentScore5D,
      'sentimentScore7D': sentimentScore7D,
      'logoUrl': logoUrl,
      'timeframeSparklines': timeframeSparklines,
    };
  }

  /// Creates an immutable copy of [StockModel] with updated fields (API stream ready)
  StockModel copyWith({
    String? ticker,
    String? companyName,
    double? currentPrice,
    double? dailyChange,
    double? dailyChangePercent,
    double? change5D,
    double? changePercent5D,
    double? change7D,
    double? changePercent7D,
    double? sentimentScore,
    double? sentimentScore5D,
    double? sentimentScore7D,
    IconData? logoIcon,
    String? logoUrl,
    Map<String, List<double>>? timeframeSparklines,
  }) {
    return StockModel(
      ticker: ticker ?? this.ticker,
      companyName: companyName ?? this.companyName,
      currentPrice: currentPrice ?? this.currentPrice,
      dailyChange: dailyChange ?? this.dailyChange,
      dailyChangePercent: dailyChangePercent ?? this.dailyChangePercent,
      change5D: change5D ?? this.change5D,
      changePercent5D: changePercent5D ?? this.changePercent5D,
      change7D: change7D ?? this.change7D,
      changePercent7D: changePercent7D ?? this.changePercent7D,
      sentimentScore: sentimentScore ?? this.sentimentScore,
      sentimentScore5D: sentimentScore5D ?? this.sentimentScore5D,
      sentimentScore7D: sentimentScore7D ?? this.sentimentScore7D,
      logoIcon: logoIcon ?? this.logoIcon,
      logoUrl: logoUrl ?? this.logoUrl,
      timeframeSparklines: timeframeSparklines ?? this.timeframeSparklines,
    );
  }

  /// Single-share Price Format: '$189.84' (Strictly NO space between $ and amount)
  String get formattedCurrentPrice {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(currentPrice);
  }

  /// Change format for specific timeframe ('1D', '5D', or '7D')
  String formattedChangeFor(String timeframe) {
    final val = (timeframe == '5D' || timeframe == '7D' || timeframe == '1W')
        ? change5D
        : dailyChange;
    final absVal = val.abs();
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final sign = val > 0 ? '+' : (val < 0 ? '-' : '');
    return '$sign${formatter.format(absVal)}';
  }

  /// Change percent format for specific timeframe ('1D', '5D', or '7D')
  String formattedChangePercentFor(String timeframe) {
    final val = (timeframe == '5D' || timeframe == '7D' || timeframe == '1W')
        ? changePercent5D
        : dailyChangePercent;
    final absVal = val.abs();
    final sign = val > 0 ? '+' : (val < 0 ? '-' : '');
    return '$sign${absVal.toStringAsFixed(2)}%';
  }

  /// Combined format for specific timeframe: e.g. '-$9.51 (-4.78%)' or '$0.00 (0.00%)'
  String formattedCombinedFor(String timeframe) {
    final changeStr = formattedChangeFor(timeframe);
    final pctStr = formattedChangePercentFor(timeframe);
    return '$changeStr ($pctStr)';
  }

  /// Daily Point Change Format: '-$9.51' or '+$8.62'
  String get formattedDailyChange => formattedChangeFor('1D');

  /// Percentage Change Format: '-4.78%' or '+5.18%'
  String get formattedDailyChangePercent => formattedChangePercentFor('1D');

  /// Combined Sub-data string: '-$9.51 (-4.78%)'
  String get formattedDailyCombined => formattedCombinedFor('1D');

  /// Sentiment Tag string for specific timeframe ('1D', '5D', or '7D')
  String formattedSentimentTextFor(String timeframe) {
    final score = (timeframe == '5D' || timeframe == '7D' || timeframe == '1W')
        ? sentimentScore5D
        : sentimentScore;
    if (score == 0.0) {
      return '0.00 Neutral';
    }
    final sign = score > 0 ? '+' : '';
    final label = score > 0 ? 'Bullish' : 'Bearish';
    return '$sign${score.toStringAsFixed(2)} $label';
  }

  /// Sentiment Tag string for 1D: '-0.62 Bearish' or '+0.75 Bullish'
  String get formattedSentimentText => formattedSentimentTextFor('1D');

  StockTrend trendFor(String timeframe) {
    final val = (timeframe == '5D' || timeframe == '7D' || timeframe == '1W')
        ? change5D
        : dailyChange;
    if (val > 0) return StockTrend.bullish;
    if (val < 0) return StockTrend.bearish;
    return StockTrend.neutral;
  }

  StockTrend get trend => trendFor('1D');

  bool isPositiveFor(String timeframe) {
    if (timeframe == '5D' || timeframe == '7D' || timeframe == '1W') {
      return change5D >= 0;
    }
    return dailyChange >= 0;
  }

  bool get isPositive => isPositiveFor('1D');
}
