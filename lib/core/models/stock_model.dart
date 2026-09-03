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
  final double change7D;
  final double changePercent7D;
  final double sentimentScore;
  final double sentimentScore7D;
  final IconData logoIcon;
  final Map<String, List<double>> timeframeSparklines;

  const StockModel({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.dailyChange,
    required this.dailyChangePercent,
    this.change7D = 0.0,
    this.changePercent7D = 0.0,
    required this.sentimentScore,
    this.sentimentScore7D = 0.0,
    required this.logoIcon,
    required this.timeframeSparklines,
  });

  /// Factory constructor to construct a [StockModel] from JSON / API responses
  factory StockModel.fromJson(Map<String, dynamic> json) {
    final double changePct = (json['dailyChangePercent'] as num?)?.toDouble() ??
        (json['changePercent'] as num?)?.toDouble() ??
        0.0;
    final double change7D = (json['change7D'] as num?)?.toDouble() ??
        (json['weeklyChange'] as num?)?.toDouble() ??
        ((json['dailyChange'] as num?)?.toDouble() ?? 0.0);
    final double changePercent7D =
        (json['changePercent7D'] as num?)?.toDouble() ??
            (json['weeklyChangePercent'] as num?)?.toDouble() ??
            changePct;
    final double sentiment =
        (json['sentimentScore'] as num?)?.toDouble() ?? 0.0;
    final double sentiment7D =
        (json['sentimentScore7D'] as num?)?.toDouble() ??
            (json['weeklySentimentScore'] as num?)?.toDouble() ??
            sentiment;

    final Map<String, dynamic> sparklinesJson =
        json['timeframeSparklines'] as Map<String, dynamic>? ?? {};

    final Map<String, List<double>> sparklines = sparklinesJson.map(
      (key, value) => MapEntry(
        key,
        (value as List).map((e) => (e as num).toDouble()).toList(),
      ),
    );

    return StockModel(
      ticker: (json['ticker'] as String?) ?? '--',
      companyName: (json['companyName'] as String?) ?? '--',
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      dailyChange: (json['dailyChange'] as num?)?.toDouble() ??
          (json['valueChange'] as num?)?.toDouble() ??
          0.0,
      dailyChangePercent: changePct,
      change7D: change7D,
      changePercent7D: changePercent7D,
      sentimentScore: sentiment,
      sentimentScore7D: sentiment7D,
      logoIcon: json['ticker'] == 'AAPL'
          ? Icons.apple
          : json['ticker'] == 'GOOGL'
              ? Icons.g_mobiledata_rounded
              : json['ticker'] == 'MSFT'
                  ? Icons.window_rounded
                  : Icons.show_chart_rounded,
      timeframeSparklines: sparklines,
    );
  }

  /// Converts model instance to JSON map for API sending or persistence
  Map<String, dynamic> toJson() {
    return {
      'ticker': ticker,
      'companyName': companyName,
      'currentPrice': currentPrice,
      'dailyChange': dailyChange,
      'dailyChangePercent': dailyChangePercent,
      'change7D': change7D,
      'changePercent7D': changePercent7D,
      'sentimentScore': sentimentScore,
      'sentimentScore7D': sentimentScore7D,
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
    double? change7D,
    double? changePercent7D,
    double? sentimentScore,
    double? sentimentScore7D,
    IconData? logoIcon,
    Map<String, List<double>>? timeframeSparklines,
  }) {
    return StockModel(
      ticker: ticker ?? this.ticker,
      companyName: companyName ?? this.companyName,
      currentPrice: currentPrice ?? this.currentPrice,
      dailyChange: dailyChange ?? this.dailyChange,
      dailyChangePercent: dailyChangePercent ?? this.dailyChangePercent,
      change7D: change7D ?? this.change7D,
      changePercent7D: changePercent7D ?? this.changePercent7D,
      sentimentScore: sentimentScore ?? this.sentimentScore,
      sentimentScore7D: sentimentScore7D ?? this.sentimentScore7D,
      logoIcon: logoIcon ?? this.logoIcon,
      timeframeSparklines: timeframeSparklines ?? this.timeframeSparklines,
    );
  }

  /// Single-share Price Format: '$189.84' (Strictly NO space between $ and amount)
  String get formattedCurrentPrice {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(currentPrice);
  }

  /// Change format for specific timeframe ('1D' or '7D')
  String formattedChangeFor(String timeframe) {
    final val =
        (timeframe == '7D' || timeframe == '1W') ? change7D : dailyChange;
    final absVal = val.abs();
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final sign = val > 0 ? '+' : (val < 0 ? '-' : '');
    return '$sign${formatter.format(absVal)}';
  }

  /// Change percent format for specific timeframe ('1D' or '7D')
  String formattedChangePercentFor(String timeframe) {
    final val = (timeframe == '7D' || timeframe == '1W')
        ? changePercent7D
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

  /// Sentiment Tag string for specific timeframe ('1D' or '7D')
  String formattedSentimentTextFor(String timeframe) {
    final score = (timeframe == '7D' || timeframe == '1W')
        ? sentimentScore7D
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
    final val =
        (timeframe == '7D' || timeframe == '1W') ? change7D : dailyChange;
    if (val > 0) return StockTrend.bullish;
    if (val < 0) return StockTrend.bearish;
    return StockTrend.neutral;
  }

  StockTrend get trend => trendFor('1D');

  bool isPositiveFor(String timeframe) {
    if (timeframe == '7D' || timeframe == '1W') {
      return change7D >= 0;
    }
    return dailyChange >= 0;
  }

  bool get isPositive => isPositiveFor('1D');
}
