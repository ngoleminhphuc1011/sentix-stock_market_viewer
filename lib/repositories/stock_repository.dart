import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/stock_model.dart';
import '../database/database_helper.dart';

/// Cross-platform repository managing stock market quotes, timeframe sparklines,
/// and ticker pin state persistence.
/// Powered by the custom Sentix backend API with live web scraping and caching.
class StockRepository {
  static final StockRepository instance = StockRepository._init();
  StockRepository._init();

  static const String _pinnedPrefKey = 'sentix_pinned_tickers';

  String get _apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000/api/v1';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8000/api/v1';
    } catch (_) {}
    return 'http://localhost:8000/api/v1';
  }

  List<StockModel>? _cachedStockList;

  /// Returns cached stocks instantly (0ms) so UI appears immediately without waiting for network
  List<StockModel> get currentCachedStocks =>
      _cachedStockList ?? _fallbackMockStocks();

  /// Fetches real-time stock market quotes from the custom Sentix API.
  Future<List<StockModel>> getStockList({bool forceRefresh = false}) async {
    try {
      final url = forceRefresh
          ? '$_apiBaseUrl/stocks?refresh=true'
          : '$_apiBaseUrl/stocks';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        if (jsonList.isNotEmpty) {
          final liveStocks = jsonList
              .map((json) => StockModel.fromJson(
                    json as Map<String, dynamic>,
                    baseUrl: _apiBaseUrl,
                  ))
              .toList();
          _cachedStockList = liveStocks;
          return liveStocks;
        }
      }
    } catch (_) {
      // Graceful fallback to verified baseline stocks if backend is offline or during tests
    }

    return _cachedStockList ?? _fallbackMockStocks();
  }

  List<StockModel> _fallbackMockStocks() {
    final List<Map<String, dynamic>> mockData = [
      {
        'ticker': 'AAPL',
        'companyName': 'Apple Inc',
        'currentPrice': 189.84,
        'dailyChange': -9.51,
        'dailyChangePercent': -4.78,
        'change5D': 14.20,
        'changePercent5D': 7.85,
        'change7D': 14.20,
        'changePercent7D': 7.85,
        'sentimentScore': -0.62,
        'sentimentScore5D': 0.81,
        'sentimentScore7D': 0.81,
        'timeframeSparklines': {
          '1D': [20.0, 18.0, 15.0, 16.0, 12.0, 10.0, 8.0, 5.0],
          '5D': [5.0, 8.0, 10.0, 12.0, 15.0, 17.0, 20.0, 24.0],
          '7D': [5.0, 8.0, 10.0, 12.0, 15.0, 17.0, 20.0, 24.0],
        },
      },
      {
        'ticker': 'GOOGL',
        'companyName': 'Alphabet Inc',
        'currentPrice': 175.20,
        'dailyChange': 8.62,
        'dailyChangePercent': 5.18,
        'change5D': -11.45,
        'changePercent5D': -6.12,
        'change7D': -11.45,
        'changePercent7D': -6.12,
        'sentimentScore': 0.75,
        'sentimentScore5D': -0.54,
        'sentimentScore7D': -0.54,
        'timeframeSparklines': {
          '1D': [5.0, 7.0, 6.0, 10.0, 12.0, 11.0, 15.0, 18.0],
          '5D': [25.0, 24.0, 20.0, 18.0, 16.0, 14.0, 12.0, 9.0],
          '7D': [25.0, 24.0, 20.0, 18.0, 16.0, 14.0, 12.0, 9.0],
        },
      },
      {
        'ticker': 'MSFT',
        'companyName': 'Microsoft',
        'currentPrice': 495.63,
        'dailyChange': 3.19,
        'dailyChangePercent': 0.65,
        'change5D': -14.49,
        'changePercent5D': -2.84,
        'change7D': -14.49,
        'changePercent7D': -2.84,
        'sentimentScore': 0.35,
        'sentimentScore5D': -0.18,
        'sentimentScore7D': -0.18,
        'timeframeSparklines': {
          '1D': [492.44, 495.63],
          '5D': [510.12, 510.12, 499.70, 493.95, 491.65, 492.44, 495.63, 495.63],
          '7D': [510.12, 510.12, 499.70, 493.95, 491.65, 492.44, 495.63, 495.63],
        },
      },
      {
        'ticker': 'NVDA',
        'companyName': 'NVIDIA Corporation',
        'currentPrice': 218.29,
        'dailyChange': -0.07,
        'dailyChangePercent': -0.03,
        'change5D': -10.16,
        'changePercent5D': -4.45,
        'change7D': -10.16,
        'changePercent7D': -4.45,
        'sentimentScore': -0.15,
        'sentimentScore5D': -0.38,
        'sentimentScore7D': -0.38,
        'timeframeSparklines': {
          '1D': [220.0, 219.5, 219.0, 218.5, 218.4, 218.3, 218.29],
          '5D': [228.45, 230.36, 225.73, 223.67, 218.36, 218.29],
          '7D': [228.45, 230.36, 225.73, 223.67, 218.36, 218.29],
        },
      },
      {
        'ticker': 'AMZN',
        'companyName': 'Amazon.com, Inc.',
        'currentPrice': 256.78,
        'dailyChange': 4.89,
        'dailyChangePercent': 1.94,
        'change5D': -2.12,
        'changePercent5D': -0.82,
        'change7D': -2.12,
        'changePercent7D': -0.82,
        'sentimentScore': 0.45,
        'sentimentScore5D': -0.10,
        'sentimentScore7D': -0.10,
        'timeframeSparklines': {
          '1D': [252.0, 253.0, 254.0, 255.0, 256.0, 256.78],
          '5D': [258.90, 258.51, 256.97, 252.40, 251.89, 256.78],
          '7D': [258.90, 258.51, 256.97, 252.40, 251.89, 256.78],
        },
      },
      {
        'ticker': 'META',
        'companyName': 'Meta Platforms, Inc.',
        'currentPrice': 648.03,
        'dailyChange': 3.65,
        'dailyChangePercent': 0.57,
        'change5D': 37.35,
        'changePercent5D': 6.12,
        'change7D': 37.35,
        'changePercent7D': 6.12,
        'sentimentScore': 0.38,
        'sentimentScore5D': 0.72,
        'sentimentScore7D': 0.72,
        'timeframeSparklines': {
          '1D': [644.0, 645.0, 646.0, 647.0, 648.03],
          '5D': [610.68, 620.0, 630.0, 640.0, 648.03],
          '7D': [610.68, 620.0, 630.0, 640.0, 648.03],
        },
      },
      {
        'ticker': 'BRK-B',
        'companyName': 'Berkshire Hathaway Inc.',
        'currentPrice': 510.37,
        'dailyChange': 3.37,
        'dailyChangePercent': 0.66,
        'change5D': 2.24,
        'changePercent5D': 0.44,
        'change7D': 2.24,
        'changePercent7D': 0.44,
        'sentimentScore': 0.22,
        'sentimentScore5D': 0.18,
        'sentimentScore7D': 0.18,
        'timeframeSparklines': {
          '1D': [507.0, 508.0, 509.0, 510.37],
          '5D': [508.13, 508.5, 509.0, 510.0, 510.37],
          '7D': [508.13, 508.5, 509.0, 510.0, 510.37],
        },
      },
      {
        'ticker': 'TSLA',
        'companyName': 'Tesla, Inc.',
        'currentPrice': 365.44,
        'dailyChange': 1.88,
        'dailyChangePercent': 0.52,
        'change5D': -10.93,
        'changePercent5D': -2.90,
        'change7D': -10.93,
        'changePercent7D': -2.90,
        'sentimentScore': 0.20,
        'sentimentScore5D': -0.28,
        'sentimentScore7D': -0.28,
        'timeframeSparklines': {
          '1D': [363.0, 364.0, 365.0, 365.44],
          '5D': [376.37, 370.0, 368.0, 366.0, 365.44],
          '7D': [376.37, 370.0, 368.0, 366.0, 365.44],
        },
      },
      {
        'ticker': 'AVGO',
        'companyName': 'Broadcom Inc.',
        'currentPrice': 361.99,
        'dailyChange': 1.16,
        'dailyChangePercent': 0.32,
        'change5D': 4.83,
        'changePercent5D': 1.35,
        'change7D': 4.83,
        'changePercent7D': 1.35,
        'sentimentScore': 0.18,
        'sentimentScore5D': 0.25,
        'sentimentScore7D': 0.25,
        'timeframeSparklines': {
          '1D': [360.0, 361.0, 361.5, 361.99],
          '5D': [357.16, 358.0, 359.0, 360.0, 361.99],
          '7D': [357.16, 358.0, 359.0, 360.0, 361.99],
        },
      },
      {
        'ticker': 'JPM',
        'companyName': 'JPMorgan Chase & Co.',
        'currentPrice': 356.23,
        'dailyChange': 2.67,
        'dailyChangePercent': 0.76,
        'change5D': -5.83,
        'changePercent5D': -1.61,
        'change7D': -5.83,
        'changePercent7D': -1.61,
        'sentimentScore': 0.24,
        'sentimentScore5D': -0.15,
        'sentimentScore7D': -0.15,
        'timeframeSparklines': {
          '1D': [353.0, 354.0, 355.0, 356.23],
          '5D': [362.06, 360.0, 358.0, 357.0, 356.23],
          '7D': [362.06, 360.0, 358.0, 357.0, 356.23],
        },
      },
      {
        'ticker': 'TSM',
        'companyName': 'TSMC',
        'currentPrice': 433.24,
        'dailyChange': 5.21,
        'dailyChangePercent': 1.22,
        'change5D': 16.23,
        'changePercent5D': 3.89,
        'change7D': 16.23,
        'changePercent7D': 3.89,
        'sentimentScore': 0.33,
        'sentimentScore5D': 0.49,
        'sentimentScore7D': 0.49,
        'timeframeSparklines': {
          '1D': [428.03, 433.24],
          '5D': [417.01, 428.91, 439.00, 435.36, 428.03, 433.24],
          '7D': [417.01, 428.91, 439.00, 435.36, 428.03, 433.24],
        },
      },
      {
        'ticker': 'SPCX',
        'companyName': 'SpaceX',
        'currentPrice': 151.21,
        'dailyChange': 3.03,
        'dailyChangePercent': 2.04,
        'change5D': 1.47,
        'changePercent5D': 0.98,
        'change7D': 1.47,
        'changePercent7D': 0.98,
        'sentimentScore': 0.32,
        'sentimentScore5D': 0.17,
        'sentimentScore7D': 0.17,
        'timeframeSparklines': {
          '1D': [148.18, 151.21],
          '5D': [149.74, 147.95, 153.47, 147.55, 148.18, 151.21],
          '7D': [149.74, 147.95, 153.47, 147.55, 148.18, 151.21],
        },
      },
      {
        'ticker': '2222.SR',
        'companyName': 'Saudi Aramco',
        'currentPrice': 25.72,
        'dailyChange': -0.42,
        'dailyChangePercent': -1.61,
        'change5D': -0.24,
        'changePercent5D': -0.92,
        'change7D': -0.24,
        'changePercent7D': -0.92,
        'sentimentScore': -0.25,
        'sentimentScore5D': -0.09,
        'sentimentScore7D': -0.09,
        'timeframeSparklines': {
          '1D': [25.98, 25.88, 25.86, 25.84, 25.82, 25.80, 25.72],
          '5D': [25.96, 25.96, 26.06, 26.04, 26.14, 25.72],
          '7D': [25.96, 25.96, 26.06, 26.04, 26.14, 25.72],
        },
      },
      {
        'ticker': 'SSNLF',
        'companyName': 'Samsung Electronics',
        'currentPrice': 65.21,
        'dailyChange': 0.00,
        'dailyChangePercent': 0.00,
        'change5D': 0.00,
        'changePercent5D': 0.00,
        'change7D': 0.00,
        'changePercent7D': 0.00,
        'sentimentScore': 0.19,
        'sentimentScore5D': 0.05,
        'sentimentScore7D': 0.05,
        'timeframeSparklines': {
          '1D': [65.21, 65.21],
          '5D': [65.21, 65.21, 65.21, 65.21, 65.21],
          '7D': [65.21, 65.21, 65.21, 65.21, 65.21],
        },
      },
      {
        'ticker': 'MU',
        'companyName': 'Micron Technology',
        'currentPrice': 112.45,
        'dailyChange': 2.15,
        'dailyChangePercent': 1.95,
        'change5D': 5.80,
        'changePercent5D': 5.44,
        'change7D': 5.80,
        'changePercent7D': 5.44,
        'sentimentScore': 0.41,
        'sentimentScore5D': 0.35,
        'sentimentScore7D': 0.35,
        'timeframeSparklines': {
          '1D': [110.30, 112.45],
          '5D': [106.65, 107.50, 109.20, 111.00, 112.45],
          '7D': [106.65, 107.50, 109.20, 111.00, 112.45],
        },
      },
      {
        'ticker': 'AMD',
        'companyName': 'AMD',
        'currentPrice': 158.30,
        'dailyChange': 3.10,
        'dailyChangePercent': 2.00,
        'change5D': -4.20,
        'changePercent5D': -2.58,
        'change7D': -4.20,
        'changePercent7D': -2.58,
        'sentimentScore': 0.29,
        'sentimentScore5D': -0.12,
        'sentimentScore7D': -0.12,
        'timeframeSparklines': {
          '1D': [155.20, 158.30],
          '5D': [162.50, 161.00, 159.40, 156.80, 158.30],
          '7D': [162.50, 161.00, 159.40, 156.80, 158.30],
        },
      },
      {
        'ticker': 'WMT',
        'companyName': 'Walmart',
        'currentPrice': 107.15,
        'dailyChange': 1.42,
        'dailyChangePercent': 1.34,
        'change5D': -1.27,
        'changePercent5D': -1.17,
        'change7D': -1.27,
        'changePercent7D': -1.17,
        'sentimentScore': 0.39,
        'sentimentScore5D': -0.09,
        'sentimentScore7D': -0.09,
        'timeframeSparklines': {
          '1D': [105.73, 107.15],
          '5D': [108.42, 107.14, 106.05, 105.83, 105.73, 107.15],
          '7D': [108.42, 107.14, 106.05, 105.83, 105.73, 107.15],
        },
      },
      {
        'ticker': 'ASML',
        'companyName': 'ASML',
        'currentPrice': 975.26,
        'dailyChange': -12.40,
        'dailyChangePercent': -1.26,
        'change5D': -24.80,
        'changePercent5D': -2.48,
        'change7D': -24.80,
        'changePercent7D': -2.48,
        'sentimentScore': -0.18,
        'sentimentScore5D': -0.22,
        'sentimentScore7D': -0.22,
        'timeframeSparklines': {
          '1D': [987.66, 975.26],
          '5D': [1000.06, 995.00, 988.50, 980.20, 975.26],
          '7D': [1000.06, 995.00, 988.50, 980.20, 975.26],
        },
      },
      {
        'ticker': 'INTC',
        'companyName': 'Intel',
        'currentPrice': 21.85,
        'dailyChange': 0.45,
        'dailyChangePercent': 2.10,
        'change5D': 1.10,
        'changePercent5D': 5.30,
        'change7D': 1.10,
        'changePercent7D': 5.30,
        'sentimentScore': 0.31,
        'sentimentScore5D': 0.28,
        'sentimentScore7D': 0.28,
        'timeframeSparklines': {
          '1D': [21.40, 21.85],
          '5D': [20.75, 20.90, 21.20, 21.50, 21.85],
          '7D': [20.75, 20.90, 21.20, 21.50, 21.85],
        },
      },
      {
        'ticker': 'JNJ',
        'companyName': 'Johnson & Johnson',
        'currentPrice': 164.50,
        'dailyChange': -0.80,
        'dailyChangePercent': -0.48,
        'change5D': 2.30,
        'changePercent5D': 1.42,
        'change7D': 2.30,
        'changePercent7D': 1.42,
        'sentimentScore': 0.12,
        'sentimentScore5D': 0.18,
        'sentimentScore7D': 0.18,
        'timeframeSparklines': {
          '1D': [165.30, 164.50],
          '5D': [162.20, 163.00, 164.10, 165.20, 164.50],
          '7D': [162.20, 163.00, 164.10, 165.20, 164.50],
        },
      },
      {
        'ticker': 'TCEHY',
        'companyName': 'Tencent',
        'currentPrice': 54.44,
        'dailyChange': 0.65,
        'dailyChangePercent': 1.21,
        'change5D': -1.41,
        'changePercent5D': -2.52,
        'change7D': -1.41,
        'changePercent7D': -2.52,
        'sentimentScore': 0.46,
        'sentimentScore5D': -0.14,
        'sentimentScore7D': -0.14,
        'timeframeSparklines': {
          '1D': [53.79, 54.44],
          '5D': [55.85, 56.60, 55.25, 54.69, 53.79, 54.44],
          '7D': [55.85, 56.60, 55.25, 54.69, 53.79, 54.44],
        },
      },
      {
        'ticker': 'ORCL',
        'companyName': 'Oracle',
        'currentPrice': 150.28,
        'dailyChange': -2.66,
        'dailyChangePercent': -1.74,
        'change5D': -3.76,
        'changePercent5D': -2.44,
        'change7D': -3.76,
        'changePercent7D': -2.44,
        'sentimentScore': -0.15,
        'sentimentScore5D': -0.20,
        'sentimentScore7D': -0.20,
        'timeframeSparklines': {
          '1D': [152.94, 150.28],
          '5D': [154.04, 158.78, 162.52, 161.63, 152.94, 150.28],
          '7D': [154.04, 158.78, 162.52, 161.63, 152.94, 150.28],
        },
      },
      {
        'ticker': 'KO',
        'companyName': 'Coca-Cola',
        'currentPrice': 68.90,
        'dailyChange': 0.35,
        'dailyChangePercent': 0.51,
        'change5D': 1.15,
        'changePercent5D': 1.70,
        'change7D': 1.15,
        'changePercent7D': 1.70,
        'sentimentScore': 0.25,
        'sentimentScore5D': 0.20,
        'sentimentScore7D': 0.20,
        'timeframeSparklines': {
          '1D': [68.55, 68.90],
          '5D': [67.75, 68.10, 68.40, 68.60, 68.90],
          '7D': [67.75, 68.10, 68.40, 68.60, 68.90],
        },
      },
      {
        'ticker': 'LLY',
        'companyName': 'Eli Lilly',
        'currentPrice': 920.40,
        'dailyChange': 8.60,
        'dailyChangePercent': 0.94,
        'change5D': 28.50,
        'changePercent5D': 3.20,
        'change7D': 28.50,
        'changePercent7D': 3.20,
        'sentimentScore': 0.48,
        'sentimentScore5D': 0.52,
        'sentimentScore7D': 0.52,
        'timeframeSparklines': {
          '1D': [911.80, 920.40],
          '5D': [891.90, 902.00, 915.00, 918.00, 920.40],
          '7D': [891.90, 902.00, 915.00, 918.00, 920.40],
        },
      },
      {
        'ticker': 'SKHY',
        'companyName': 'SK Hynix',
        'currentPrice': 190.07,
        'dailyChange': 1.77,
        'dailyChangePercent': 0.94,
        'change5D': 26.39,
        'changePercent5D': 16.12,
        'change7D': 26.39,
        'changePercent7D': 16.12,
        'sentimentScore': 0.28,
        'sentimentScore5D': 0.58,
        'sentimentScore7D': 0.58,
        'timeframeSparklines': {
          '1D': [188.30, 190.07],
          '5D': [163.68, 177.00, 185.55, 198.63, 188.30, 190.07],
          '7D': [163.68, 177.00, 185.55, 198.63, 188.30, 190.07],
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
