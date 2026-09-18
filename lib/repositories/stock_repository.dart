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

  static const String _productionApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: '',
  );

  String get _apiBaseUrl {
    // 1. Explicit cloud API URL provided at build time (e.g. --dart-define=API_URL=https://api.sentix.com/api/v1)
    if (_productionApiUrl.isNotEmpty) return _productionApiUrl;

    // 2. Web deployment: automatically resolve relative to the hosting domain / IP
    if (kIsWeb) {
      if (Uri.base.host.isNotEmpty && Uri.base.host != 'localhost' && Uri.base.host != '127.0.0.1') {
        final scheme = Uri.base.scheme.isNotEmpty ? Uri.base.scheme : 'http';
        final port = Uri.base.port == 8000 ? 8000 : 8000;
        return '$scheme://${Uri.base.host}:$port/api/v1';
      }
      return 'http://localhost:8000/api/v1';
    }

    // 3. Android: Physical device via ADB reverse (127.0.0.1:8000) with emulator fallback
    try {
      if (Platform.isAndroid) return 'http://127.0.0.1:8000/api/v1';
    } catch (_) {}

    // 4. Default local development server
    return 'http://localhost:8000/api/v1';
  }

  final http.Client _httpClient = http.Client();
  List<StockModel>? _cachedStockList;
  static List<StockModel>? _staticFallbackStocks;
  String? _activeBaseUrl;
  String? _customServerIp;
  bool _hasLoadedCustomIp = false;
  DateTime? _lastFetchTime;

  /// Cache validity duration: 1 hour (updates at most once per hour)
  static const Duration cacheTtl = Duration(hours: 1);

  /// Returns the timestamp of the last successful live market data fetch
  DateTime? get lastFetchTime => _lastFetchTime;

  /// Returns the base URL currently successfully responding to queries (e.g. for connection indicator)
  String? get activeBaseUrl => _activeBaseUrl;

  /// Returns custom server IP configured by the user (if any)
  String? get customServerIp => _customServerIp;

  /// Loads custom server IP from SharedPreferences
  Future<void> initCustomServerIp() async {
    if (_hasLoadedCustomIp) return;
    _hasLoadedCustomIp = true;
    try {
      if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      _customServerIp = prefs.getString('sentix_custom_server_ip');
    } catch (_) {}
  }

  /// Sets or clears a custom backend server IP/host (e.g., '10.222.68.233' or '192.168.1.10')
  Future<void> setCustomServerIp(String? ip) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (ip == null || ip.trim().isEmpty) {
        _customServerIp = null;
        await prefs.remove('sentix_custom_server_ip');
      } else {
        final clean = ip.trim().replaceAll('http://', '').replaceAll('https://', '').split('/').first;
        _customServerIp = clean;
        await prefs.setString('sentix_custom_server_ip', clean);
      }
    } catch (_) {}
  }

  /// Formats any host, domain, or IP into an authenticated v1 API base URL
  String _formatBaseUrl(String hostOrIp) {
    var raw = hostOrIp.trim();
    if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
      final port = raw.contains(':') ? '' : ':8000';
      raw = 'http://$raw$port';
    }
    return raw.endsWith('/api/v1') ? raw : '$raw/api/v1';
  }

  /// Tests connectivity to a candidate host/IP, returning true if HTTP 200 is reached
  Future<bool> testConnection(String hostOrIp) async {
    try {
      final base = _formatBaseUrl(hostOrIp);
      final response = await _httpClient
          .get(Uri.parse('$base/stocks'))
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Returns cached stocks instantly (0ms) so UI appears immediately without waiting for network
  List<StockModel> get currentCachedStocks =>
      _cachedStockList ?? _fallbackMockStocks();

  /// Fetches real-time stock market quotes from the custom Sentix API.
  /// Enforces a 1-hour cache validity window so quotes are refreshed at most once per hour.
  Future<List<StockModel>> getStockList({bool forceRefresh = false}) async {
    // If cached data is present and less than 1 hour old, return cached data immediately
    if (!forceRefresh &&
        _cachedStockList != null &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!) < cacheTtl) {
      return _cachedStockList!;
    }

    if (!_hasLoadedCustomIp) {
      await initCustomServerIp();
    }

    final candidateBases = <String>[
      // 1. User-configured custom server IP (if saved on phone)
      if (_customServerIp != null && _customServerIp!.isNotEmpty)
        _formatBaseUrl(_customServerIp!),

      // 2. Default target (_apiBaseUrl)
      _apiBaseUrl,

      // 3. Android phone Wi-Fi LAN IP fallback when on the same network
      if (!kIsWeb &&
          Platform.isAndroid &&
          !Platform.environment.containsKey('FLUTTER_TEST'))
        'http://10.222.68.233:8000/api/v1',

      // 4. Android Emulator host loopback
      if (!kIsWeb && Platform.isAndroid && !_apiBaseUrl.contains('10.0.2.2'))
        'http://10.0.2.2:8000/api/v1',
    ];

    for (final base in candidateBases) {
      try {
        final url = forceRefresh ? '$base/stocks?refresh=true' : '$base/stocks';
        final response = await _httpClient
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200) {
          final List<dynamic> jsonList = jsonDecode(response.body);
          if (jsonList.isNotEmpty) {
            final liveStocks = jsonList
                .map((json) => StockModel.fromJson(
                      json as Map<String, dynamic>,
                      baseUrl: base,
                    ))
                .toList();
            _cachedStockList = liveStocks;
            _lastFetchTime = DateTime.now();
            _activeBaseUrl = base;
            return liveStocks;
          }
        }
      } catch (_) {
        // Try next candidate base URL
      }
    }

    _activeBaseUrl = null;
    return _cachedStockList ?? _fallbackMockStocks();
  }

  List<StockModel> _fallbackMockStocks() {
    if (_staticFallbackStocks != null) return _staticFallbackStocks!;

    final List<Map<String, dynamic>> mockData = [
      {
        'ticker': 'GOOGL',
        'companyName': 'Alphabet (Google)',
        'currentPrice': 349.39,
        'dailyChange': 10.89,
        'dailyChangePercent': 3.22,
        'change5D': 10.93,
        'changePercent5D': 3.23,
        'change7D': 10.93,
        'changePercent7D': 3.23,
        'sentimentScore': 0.5,
        'sentimentScore5D': 0.43,
        'sentimentScore7D': 0.43,
        'timeframeSparklines': {
          '1D': [335.6,335.39,336.07,345.46,344.4,342.55,344.14,345.31,346.64,348.99,346.94,349.25,348.35,347.85,347.4,347.47],
          '5D': [338.46,338.46,338.36,330.65,332.6,338.5,349.39,349.39],
          '7D': [338.46,338.46,338.36,330.65,332.6,338.5,349.39,349.39],
        },
      },
      {
        'ticker': 'AMZN',
        'companyName': 'Amazon',
        'currentPrice': 253.54,
        'dailyChange': -3.24,
        'dailyChangePercent': -1.26,
        'change5D': -4.97,
        'changePercent5D': -1.92,
        'change7D': -4.97,
        'changePercent7D': -1.92,
        'sentimentScore': -0.01,
        'sentimentScore5D': -0.17,
        'sentimentScore7D': -0.17,
        'timeframeSparklines': {
          '1D': [253.88,253.05,253.16,255.45,255.26,253.12,251.92,253.44,253.49,255.55,255.12,253.42,253.54,253.84,253.75,253.64],
          '5D': [258.51,258.51,256.97,252.4,251.89,256.78,253.54,253.54],
          '7D': [258.51,258.51,256.97,252.4,251.89,256.78,253.54,253.54],
        },
      },
      {
        'ticker': 'AMD',
        'companyName': 'AMD',
        'currentPrice': 493.41,
        'dailyChange': -22.72,
        'dailyChangePercent': -4.4,
        'change5D': 15.84,
        'changePercent5D': 3.32,
        'change7D': 15.84,
        'changePercent7D': 3.32,
        'sentimentScore': -0.25,
        'sentimentScore5D': 0.3,
        'sentimentScore7D': 0.3,
        'timeframeSparklines': {
          '1D': [489.82,489.61,487.95,488.37,487.49,487.8,487.38,489.65,492.73,494.08,496.73,496.33,493.41,493.99,493.9,493.78],
          '5D': [477.57,477.57,505.74,521.1,503.6,516.13,493.41,493.41],
          '7D': [477.57,477.57,505.74,521.1,503.6,516.13,493.41,493.41],
        },
      },
      {
        'ticker': 'AAPL',
        'companyName': 'Apple',
        'currentPrice': 333.08,
        'dailyChange': 0.81,
        'dailyChangePercent': 0.24,
        'change5D': 13.11,
        'changePercent5D': 4.1,
        'change7D': 13.11,
        'changePercent7D': 4.1,
        'sentimentScore': -0.06,
        'sentimentScore5D': 0.42,
        'sentimentScore7D': 0.42,
        'timeframeSparklines': {
          '1D': [331.46,330.55,331.26,333.31,332.56,334.41,333.2,334.21,334.74,334.65,334.53,333.87,332.91,332.76,332.44,332.23],
          '5D': [319.97,319.97,316.22,315.34,326.57,332.27,333.08,333.08],
          '7D': [319.97,319.97,316.22,315.34,326.57,332.27,333.08,333.08],
        },
      },
      {
        'ticker': 'ASML',
        'companyName': 'ASML',
        'currentPrice': 1575.15,
        'dailyChange': -123.15,
        'dailyChangePercent': -7.25,
        'change5D': -139.73,
        'changePercent5D': -8.15,
        'change7D': -139.73,
        'changePercent7D': -8.15,
        'sentimentScore': -0.23,
        'sentimentScore5D': -0.55,
        'sentimentScore7D': -0.55,
        'timeframeSparklines': {
          '1D': [1624.45,1615.47,1607.42,1606.48,1601.98,1600.6,1602.58,1600.57,1590.89,1591.73,1591.45,1580.67,1575.15,1585.49,1589,1589.93],
          '5D': [1714.88,1714.88,1764.85,1729.52,1687.43,1698.3,1575.15,1575.15],
          '7D': [1714.88,1714.88,1764.85,1729.52,1687.43,1698.3,1575.15,1575.15],
        },
      },
      {
        'ticker': 'BRK-B',
        'companyName': 'Berkshire Hathaway',
        'currentPrice': 514.95,
        'dailyChange': 4.58,
        'dailyChangePercent': 0.9,
        'change5D': 8.92,
        'changePercent5D': 1.76,
        'change7D': 8.92,
        'changePercent7D': 1.76,
        'sentimentScore': 0.35,
        'sentimentScore5D': 0.27,
        'sentimentScore7D': 0.27,
        'timeframeSparklines': {
          '1D': [511.49,512.6,512.15,512.21,511.87,515.95,514.16,514.55,514.43,513.37,514.42,514.77,514.91,514.98,515.18,515.39],
          '5D': [506.03,506.03,505.83,506.72,507,510.37,514.95,514.95],
          '7D': [506.03,506.03,505.83,506.72,507,510.37,514.95,514.95],
        },
      },
      {
        'ticker': 'AVGO',
        'companyName': 'Broadcom',
        'currentPrice': 344.72,
        'dailyChange': -17.27,
        'dailyChangePercent': -4.77,
        'change5D': -13.18,
        'changePercent5D': -3.68,
        'change7D': -13.18,
        'changePercent7D': -3.68,
        'sentimentScore': -0.26,
        'sentimentScore5D': -0.37,
        'sentimentScore7D': -0.37,
        'timeframeSparklines': {
          '1D': [350.8,350.6,350.58,350.3,348.07,347.36,345.98,346.86,346.06,346.71,346.22,344.68,345.52,345.69,346.27,346.22],
          '5D': [357.9,357.9,368.56,364.38,360.83,361.99,344.72,344.72],
          '7D': [357.9,357.9,368.56,364.38,360.83,361.99,344.72,344.72],
        },
      },
      {
        'ticker': 'KO',
        'companyName': 'Coca-Cola',
        'currentPrice': 89.35,
        'dailyChange': 1.06,
        'dailyChangePercent': 1.2,
        'change5D': 1.28,
        'changePercent5D': 1.45,
        'change7D': 1.28,
        'changePercent7D': 1.45,
        'sentimentScore': 0.24,
        'sentimentScore5D': 0.19,
        'sentimentScore7D': 0.19,
        'timeframeSparklines': {
          '1D': [89,89.45,89.37,89.33,89.4,89.83,89.35,89.14,89.07,89,89.11,89.25,89.22,89.32,89.35,89.4],
          '5D': [88.07,88.07,88.36,87.55,87.83,88.29,89.35,89.35],
          '7D': [88.07,88.07,88.36,87.55,87.83,88.29,89.35,89.35],
        },
      },
      {
        'ticker': 'LLY',
        'companyName': 'Eli Lilly',
        'currentPrice': 1138.28,
        'dailyChange': 22.58,
        'dailyChangePercent': 2.02,
        'change5D': -11.08,
        'changePercent5D': -0.96,
        'change7D': -11.08,
        'changePercent7D': -0.96,
        'sentimentScore': 0.51,
        'sentimentScore5D': 0.03,
        'sentimentScore7D': 0.03,
        'timeframeSparklines': {
          '1D': [1129,1126,1127,1128.53,1128.77,1136.05,1138.97,1147.3,1147.5,1145,1143.46,1141.31,1139.83,1138.9,1140,1138.12],
          '5D': [1149.36,1149.36,1123.91,1124.21,1123,1115.7,1138.28,1138.28],
          '7D': [1149.36,1149.36,1123.91,1124.21,1123,1115.7,1138.28,1138.28],
        },
      },
      {
        'ticker': 'INTC',
        'companyName': 'Intel',
        'currentPrice': 97.19,
        'dailyChange': -5.75,
        'dailyChangePercent': -5.59,
        'change5D': 1.39,
        'changePercent5D': 1.45,
        'change7D': 1.39,
        'changePercent7D': 1.45,
        'sentimentScore': -0.33,
        'sentimentScore5D': 0.12,
        'sentimentScore7D': 0.12,
        'timeframeSparklines': {
          '1D': [97.1,96.98,96.74,96.99,96.12,96.1,96.95,97.96,97.96,98.33,98.61,97.63,97.66,97.49,97.64,97.59],
          '5D': [95.8,95.8,104.47,106.24,100.32,102.94,97.19,97.19],
          '7D': [95.8,95.8,104.47,106.24,100.32,102.94,97.19,97.19],
        },
      },
      {
        'ticker': 'JNJ',
        'companyName': 'Johnson & Johnson',
        'currentPrice': 266.32,
        'dailyChange': 0.74,
        'dailyChangePercent': 0.28,
        'change5D': -8.91,
        'changePercent5D': -3.24,
        'change7D': -8.91,
        'changePercent7D': -3.24,
        'sentimentScore': 0.17,
        'sentimentScore5D': -0.25,
        'sentimentScore7D': -0.25,
        'timeframeSparklines': {
          '1D': [268.63,268.68,269.29,269.45,269.05,268.23,268.55,267.99,267.5,267.58,267.6,267.79,267.28,266.34,266.32,266.71],
          '5D': [275.23,275.23,269.12,267.08,266.35,265.58,266.32,266.32],
          '7D': [275.23,275.23,269.12,267.08,266.35,265.58,266.32,266.32],
        },
      },
      {
        'ticker': 'JPM',
        'companyName': 'JPMorgan Chase',
        'currentPrice': 350.13,
        'dailyChange': -6.1,
        'dailyChangePercent': -1.71,
        'change5D': -8.51,
        'changePercent5D': -2.37,
        'change7D': -8.51,
        'changePercent7D': -2.37,
        'sentimentScore': -0.2,
        'sentimentScore5D': -0.21,
        'sentimentScore7D': -0.21,
        'timeframeSparklines': {
          '1D': [356.63,357.53,355.49,354.55,353.64,352.68,351.21,351.54,352.72,349.21,349.67,350.25,350.13,350.2,350.13,350.8],
          '5D': [358.64,358.64,353.51,354.71,353.56,356.23,350.13,350.13],
          '7D': [358.64,358.64,353.51,354.71,353.56,356.23,350.13,350.13],
        },
      },
      {
        'ticker': 'META',
        'companyName': 'Meta Platforms',
        'currentPrice': 665.6,
        'dailyChange': 17.57,
        'dailyChangePercent': 2.71,
        'change5D': 48.83,
        'changePercent5D': 7.92,
        'change7D': 48.83,
        'changePercent7D': 7.92,
        'sentimentScore': 0.41,
        'sentimentScore5D': 0.57,
        'sentimentScore7D': 0.57,
        'timeframeSparklines': {
          '1D': [640.47,638.93,640.57,653.18,661.01,654,653.15,657.5,660.9,664.79,666.35,666.76,664.08,664.45,664.38,664.88],
          '5D': [616.77,616.77,613.48,653.69,644.38,648.03,665.6,665.6],
          '7D': [616.77,616.77,613.48,653.69,644.38,648.03,665.6,665.6],
        },
      },
      {
        'ticker': 'MU',
        'companyName': 'Micron Technology',
        'currentPrice': 924.03,
        'dailyChange': -51.23,
        'dailyChangePercent': -5.25,
        'change5D': -92.56,
        'changePercent5D': -9.1,
        'change7D': -92.56,
        'changePercent7D': -9.1,
        'sentimentScore': -0.24,
        'sentimentScore5D': -0.53,
        'sentimentScore7D': -0.53,
        'timeframeSparklines': {
          '1D': [928.5,928.94,924.38,922.3,917.58,915.14,918.01,925.39,919.06,926,929.52,929.49,927,926.5,926.64,931.94],
          '5D': [1016.59,1016.59,1000.26,1027.77,977.41,975.26,924.03,924.03],
          '7D': [1016.59,1016.59,1000.26,1027.77,977.41,975.26,924.03,924.03],
        },
      },
      {
        'ticker': 'MSFT',
        'companyName': 'Microsoft',
        'currentPrice': 505.41,
        'dailyChange': 9.78,
        'dailyChangePercent': 1.97,
        'change5D': 5.71,
        'changePercent5D': 1.14,
        'change7D': 5.71,
        'changePercent7D': 1.14,
        'sentimentScore': 0.35,
        'sentimentScore5D': 0.23,
        'sentimentScore7D': 0.23,
        'timeframeSparklines': {
          '1D': [492.65,491.49,492.8,496.91,499,497.86,499.55,504.62,505.46,509.36,507.14,506.66,505.41,504.83,504.16,504],
          '5D': [499.7,499.7,493.95,491.65,492.44,495.63,505.41,505.41],
          '7D': [499.7,499.7,493.95,491.65,492.44,495.63,505.41,505.41],
        },
      },
      {
        'ticker': 'NVDA',
        'companyName': 'NVIDIA',
        'currentPrice': 210.96,
        'dailyChange': -7.33,
        'dailyChangePercent': -3.36,
        'change5D': -19.4,
        'changePercent5D': -8.42,
        'change7D': -19.4,
        'changePercent7D': -8.42,
        'sentimentScore': -0.24,
        'sentimentScore5D': -0.53,
        'sentimentScore7D': -0.53,
        'timeframeSparklines': {
          '1D': [213.75,212.21,211.73,212.19,213.11,212.47,210.46,211.89,211.68,212.47,212.4,212.07,212.61,212.4,212.39,212.04],
          '5D': [230.36,230.36,225.73,223.67,218.36,218.29,210.96,210.96],
          '7D': [230.36,230.36,225.73,223.67,218.36,218.29,210.96,210.96],
        },
      },
      {
        'ticker': 'ORCL',
        'companyName': 'Oracle',
        'currentPrice': 144.79,
        'dailyChange': -5.49,
        'dailyChangePercent': -3.65,
        'change5D': -13.99,
        'changePercent5D': -8.81,
        'change7D': -13.99,
        'changePercent7D': -8.81,
        'sentimentScore': -0.29,
        'sentimentScore5D': -0.57,
        'sentimentScore7D': -0.57,
        'timeframeSparklines': {
          '1D': [146.36,145.06,145.31,144.54,143,142.99,143.63,144.49,143.9,143.75,143.75,143.67,144.79,144.42,144.2,144.37],
          '5D': [158.78,158.78,162.52,161.63,152.94,150.28,144.79,144.79],
          '7D': [158.78,158.78,162.52,161.63,152.94,150.28,144.79,144.79],
        },
      },
      {
        'ticker': 'SSNLF',
        'companyName': 'Samsung Electronics',
        'currentPrice': 65.21,
        'dailyChange': 0,
        'dailyChangePercent': 0,
        'change5D': 0,
        'changePercent5D': 0,
        'change7D': 0,
        'changePercent7D': 0,
        'sentimentScore': 0.18,
        'sentimentScore5D': 0.04,
        'sentimentScore7D': 0.04,
        'timeframeSparklines': {
          '1D': [65.21,65.21],
          '5D': [65.21,65.21,65.21,65.21,65.21,65.21,65.21],
          '7D': [65.21,65.21,65.21,65.21,65.21,65.21,65.21],
        },
      },
      {
        'ticker': '2222.SR',
        'companyName': 'Saudi Aramco',
        'currentPrice': 25.66,
        'dailyChange': -0.06,
        'dailyChangePercent': -0.23,
        'change5D': -0.3,
        'changePercent5D': -1.16,
        'change7D': -0.3,
        'changePercent7D': -1.16,
        'sentimentScore': 0,
        'sentimentScore5D': -0.08,
        'sentimentScore7D': -0.08,
        'timeframeSparklines': {
          '1D': [25.74,25.68,25.56,25.6,25.6,25.68,25.68,25.68,25.74,25.68,25.66,25.68,25.72,25.74,25.72,25.7],
          '5D': [25.96,25.96,26.06,26.04,26.14,25.72,25.66],
          '7D': [25.96,25.96,26.06,26.04,26.14,25.72,25.66],
        },
      },
      {
        'ticker': 'SKHY',
        'companyName': 'SK Hynix',
        'currentPrice': 175.63,
        'dailyChange': -14.44,
        'dailyChangePercent': -7.6,
        'change5D': -1.37,
        'changePercent5D': -0.77,
        'change7D': -1.37,
        'changePercent7D': -0.77,
        'sentimentScore': -0.16,
        'sentimentScore5D': -0.08,
        'sentimentScore7D': -0.08,
        'timeframeSparklines': {
          '1D': [177.73,177.47,176.64,176.4,176,175.25,178.15,176.43,175.93,176.81,176.74,175.69,176.47,176.43,176.65,177.4],
          '5D': [177,177,185.55,198.63,188.3,190.07,175.63,175.63],
          '7D': [177,177,185.55,198.63,188.3,190.07,175.63,175.63],
        },
      },
      {
        'ticker': 'SPCX',
        'companyName': 'SpaceX',
        'currentPrice': 148.15,
        'dailyChange': -3.06,
        'dailyChangePercent': -2.02,
        'change5D': 0.2,
        'changePercent5D': 0.14,
        'change7D': 0.2,
        'changePercent7D': 0.14,
        'sentimentScore': -0.18,
        'sentimentScore5D': 0,
        'sentimentScore7D': 0,
        'timeframeSparklines': {
          '1D': [147.31,147.94,147.93,148.25,147.53,147.81,148.65,150.6,151.58,151.92,150.65,149.06,148.38,148.48,148.58,148.63],
          '5D': [147.95,147.95,153.47,147.55,148.18,151.21,148.15,148.15],
          '7D': [147.95,147.95,153.47,147.55,148.18,151.21,148.15,148.15],
        },
      },
      {
        'ticker': 'TCEHY',
        'companyName': 'Tencent',
        'currentPrice': 55.2,
        'dailyChange': 0.65,
        'dailyChangePercent': 1.19,
        'change5D': -1.4,
        'changePercent5D': -2.47,
        'change7D': -1.4,
        'changePercent7D': -2.47,
        'sentimentScore': 0.48,
        'sentimentScore5D': -0.11,
        'sentimentScore7D': -0.11,
        'timeframeSparklines': {
          '1D': [54.55,54.9,54.83,54.87,54.99,55.08,55.07,55.19,55.31,55.27,55.32,55.3,55.29,55.29,55.24,55.2],
          '5D': [56.6,56.6,55.25,54.69,53.79,54.44,55.2,55.2],
          '7D': [56.6,56.6,55.25,54.69,53.79,54.44,55.2,55.2],
        },
      },
      {
        'ticker': 'TSLA',
        'companyName': 'Tesla',
        'currentPrice': 358.97,
        'dailyChange': -6.47,
        'dailyChangePercent': -1.77,
        'change5D': 4.89,
        'changePercent5D': 1.38,
        'change7D': 4.89,
        'changePercent7D': 1.38,
        'sentimentScore': -0.13,
        'sentimentScore5D': 0.09,
        'sentimentScore7D': 0.09,
        'timeframeSparklines': {
          '1D': [358.46,358.66,358.62,359.51,358.86,358.62,358.34,362.15,362.93,362.87,360.89,360.18,359.58,359.49,359.8,359.89],
          '5D': [354.08,354.08,368.16,367.81,363.56,365.44,358.97,358.97],
          '7D': [354.08,354.08,368.16,367.81,363.56,365.44,358.97,358.97],
        },
      },
      {
        'ticker': 'TSM',
        'companyName': 'TSMC',
        'currentPrice': 418.01,
        'dailyChange': -15.23,
        'dailyChangePercent': -3.52,
        'change5D': -10.9,
        'changePercent5D': -2.54,
        'change7D': -10.9,
        'changePercent7D': -2.54,
        'sentimentScore': -0.25,
        'sentimentScore5D': -0.23,
        'sentimentScore7D': -0.23,
        'timeframeSparklines': {
          '1D': [420.07,418.68,419,419.5,418.5,416.34,421.75,419.86,419.59,421.33,422.49,420.99,419.55,419.94,419.59,419.48],
          '5D': [428.91,428.91,439,435.36,428.03,433.24,418.01,418.01],
          '7D': [428.91,428.91,439,435.36,428.03,433.24,418.01,418.01],
        },
      },
      {
        'ticker': 'WMT',
        'companyName': 'Walmart',
        'currentPrice': 109.08,
        'dailyChange': 1.93,
        'dailyChangePercent': 1.8,
        'change5D': 1.94,
        'changePercent5D': 1.81,
        'change7D': 1.94,
        'changePercent7D': 1.81,
        'sentimentScore': 0.46,
        'sentimentScore5D': 0.22,
        'sentimentScore7D': 0.22,
        'timeframeSparklines': {
          '1D': [107.75,107.56,108.02,107.85,108.05,108.49,109.11,108.96,109.43,109.3,109.48,109.54,109.09,109.1,109.14,109.08],
          '5D': [107.14,107.14,106.05,105.83,105.73,107.15,109.08,109.08],
          '7D': [107.14,107.14,106.05,105.83,105.73,107.15,109.08,109.08],
        },
      },
    ];


    _staticFallbackStocks = mockData.map((json) => StockModel.fromJson(json)).toList();
    return _staticFallbackStocks!;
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
