import 'package:flutter/material.dart';

/// Financial stock data model representing asset quote & performance data.
/// Built with JSON parsing support to allow seamless future API integration.
class StockModel {
  final String ticker;
  final String companyName;
  final double currentPrice;
  final double totalValue;
  final double valueChange;
  final double changePercent;
  final bool isPositive;
  final IconData logoIcon;
  final Map<String, List<double>> timeframeSparklines;

  const StockModel({
    required this.ticker,
    required this.companyName,
    required this.currentPrice,
    required this.totalValue,
    required this.valueChange,
    required this.changePercent,
    required this.isPositive,
    required this.logoIcon,
    required this.timeframeSparklines,
  });

  /// Factory constructor to construct a [StockModel] from JSON / API responses
  factory StockModel.fromJson(Map<String, dynamic> json) {
    final double changePct = (json['changePercent'] as num).toDouble();
    final Map<String, dynamic> sparklinesJson =
        json['timeframeSparklines'] as Map<String, dynamic>? ?? {};

    final Map<String, List<double>> sparklines = sparklinesJson.map(
      (key, value) => MapEntry(
        key,
        (value as List).map((e) => (e as num).toDouble()).toList(),
      ),
    );

    return StockModel(
      ticker: json['ticker'] as String,
      companyName: json['companyName'] as String,
      currentPrice: (json['currentPrice'] as num).toDouble(),
      totalValue: (json['totalValue'] as num).toDouble(),
      valueChange: (json['valueChange'] as num).toDouble(),
      changePercent: changePct,
      isPositive: changePct >= 0,
      logoIcon: json['ticker'] == 'AAPL'
          ? Icons.apple
          : json['ticker'] == 'GOOGL'
              ? Icons.g_mobiledata_rounded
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
      'totalValue': totalValue,
      'valueChange': valueChange,
      'changePercent': changePercent,
      'isPositive': isPositive,
      'timeframeSparklines': timeframeSparklines,
    };
  }

  /// Helper getters for clean string formatting in UI
  String get formattedCurrentPrice => '\$ ${currentPrice.toStringAsFixed(2)}';
  String get formattedTotalValue => '\$${totalValue.toStringAsFixed(2)}';
  String get formattedValueChange {
    final prefix = valueChange >= 0 ? '+' : '';
    if (valueChange.abs() >= 1000) {
      return '$prefix${(valueChange / 1000).toStringAsFixed(1)}K';
    }
    return '$prefix${valueChange.toStringAsFixed(2)}';
  }

  String get formattedChangePercent {
    final prefix = changePercent >= 0 ? '+' : '';
    return '$prefix${changePercent.toStringAsFixed(2)}%';
  }
}
