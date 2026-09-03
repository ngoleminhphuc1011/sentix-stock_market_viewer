import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/stock_model.dart';
import '../database/database_helper.dart';

/// Cross-platform repository managing stock market quotes, timeframe sparklines,
/// and ticker pin state persistence.
/// Designed for straightforward replacement with live API HTTP/WebSocket providers.
class StockRepository {
  static final StockRepository instance = StockRepository._init();
  StockRepository._init();

  static const String _pinnedPrefKey = 'sentix_pinned_tickers';

  /// Fetches current stock market quotes.
  /// Replace mock JSON with actual API HTTP response parsing (e.g. `http.get(...)`).
  Future<List<StockModel>> getStockList() async {
    // Simulated remote payload structure (Single-share Market Quotes & Daily Sentiment)
    final List<Map<String, dynamic>> mockData = [
      {
        'ticker': 'AAPL',
        'companyName': 'Apple Inc',
        'currentPrice': 189.84,
        'dailyChange': -9.51,
        'dailyChangePercent': -4.78,
        'change7D': 14.20,
        'changePercent7D': 7.85,
        'sentimentScore': -0.62,
        'sentimentScore7D': 0.81,
        'timeframeSparklines': {
          '1D': [20.0, 18.0, 15.0, 16.0, 12.0, 10.0, 8.0, 5.0],
          '7D': [5.0, 8.0, 10.0, 12.0, 15.0, 17.0, 20.0, 24.0],
          '1W': [5.0, 8.0, 10.0, 12.0, 15.0, 17.0, 20.0, 24.0],
          '1M': [5.0, 8.0, 12.0, 15.0, 18.0, 22.0, 19.0, 14.0],
          '1Y': [15.0, 20.0, 25.0, 30.0, 28.0, 22.0, 18.0, 12.0],
          'ALL': [2.0, 5.0, 10.0, 15.0, 25.0, 40.0, 30.0, 20.0],
        },
      },
      {
        'ticker': 'GOOGL',
        'companyName': 'Alphabet Inc',
        'currentPrice': 175.20,
        'dailyChange': 8.62,
        'dailyChangePercent': 5.18,
        'change7D': -11.45,
        'changePercent7D': -6.12,
        'sentimentScore': 0.75,
        'sentimentScore7D': -0.54,
        'timeframeSparklines': {
          '1D': [5.0, 7.0, 6.0, 10.0, 12.0, 11.0, 15.0, 18.0],
          '7D': [25.0, 24.0, 20.0, 18.0, 16.0, 14.0, 12.0, 9.0],
          '1W': [25.0, 24.0, 20.0, 18.0, 16.0, 14.0, 12.0, 9.0],
          '1M': [8.0, 10.0, 12.0, 15.0, 14.0, 18.0, 22.0, 28.0],
          '1Y': [10.0, 15.0, 18.0, 22.0, 25.0, 30.0, 35.0, 40.0],
          'ALL': [3.0, 8.0, 15.0, 20.0, 35.0, 50.0, 65.0, 80.0],
        },
      },
      {
        'ticker': 'MSFT',
        'companyName': 'Microsoft Corp',
        'currentPrice': 425.50,
        'dailyChange': 0.00,
        'dailyChangePercent': 0.00,
        'change7D': 18.40,
        'changePercent7D': 4.52,
        'sentimentScore': 0.00,
        'sentimentScore7D': 0.65,
        'timeframeSparklines': {
          '1D': [15.0, 15.2, 14.8, 15.1, 15.0, 14.9, 15.0, 15.0],
          '7D': [12.0, 13.0, 14.5, 16.0, 18.0, 19.5, 22.0, 25.0],
          '1W': [12.0, 13.0, 14.5, 16.0, 18.0, 19.5, 22.0, 25.0],
          '1M': [14.0, 14.5, 15.0, 15.2, 14.8, 15.0, 15.1, 15.0],
          '1Y': [12.0, 13.0, 14.0, 15.0, 15.5, 15.0, 14.8, 15.0],
          'ALL': [5.0, 8.0, 10.0, 12.0, 14.0, 15.0, 15.0, 15.0],
        },
      },
    ];

    return mockData.map((json) => StockModel.fromJson(json)).toList();
  }

  /// Helper to fetch sparkline points for a specific timeframe key
  List<double> getSparklineForTimeframe(StockModel stock, String timeframe) {
    return stock.timeframeSparklines[timeframe] ??
        stock.timeframeSparklines['1D'] ??
        const [10.0, 10.0];
  }

  /// Saves the pinned status for a stock ticker.
  Future<void> setPinnedStatus(String ticker, bool isPinned) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final List<String> current = prefs.getStringList(_pinnedPrefKey) ?? [];
      if (isPinned) {
        if (!current.contains(ticker)) current.add(ticker);
      } else {
        current.remove(ticker);
      }
      await prefs.setStringList(_pinnedPrefKey, current);
    } else {
      await DatabaseHelper.instance.setTickerPinned(ticker, isPinned);
    }
  }

  /// Retrieves the set of pinned tickers from storage.
  Future<Set<String>> getPinnedTickers() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? current = prefs.getStringList(_pinnedPrefKey);
      return current != null ? current.toSet() : <String>{};
    } else {
      return await DatabaseHelper.instance.getPinnedTickers();
    }
  }
}
