import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/stock_model.dart';
import '../../repositories/stock_repository.dart';
import '../../utils/app_color_locker.dart';
import 'widgets/market_countdown_clock.dart';
import 'widgets/stock_card.dart';

/// Home tab view displaying user greeting and dynamic stock cards driven by [StockRepository].
/// Features physics-based sliding pinning animation, graph expansion, and timeframe controls.
class HomeScreen extends StatefulWidget {
  final String? userName;
  final ValueChanged<int>? onNavigateToTab;
  final ValueChanged<double>? onScrollProgress;
  final bool isHeaderTransitioned;
  final bool isActive;

  const HomeScreen({
    super.key,
    this.userName,
    this.onNavigateToTab,
    this.onScrollProgress,
    this.isHeaderTransitioned = false,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  List<StockModel> _stocks = [];
  Set<String> _pinnedTickers = {};

  // Per-card dynamic UI states (Keyed by ticker)
  final Map<String, bool> _expandedState = {};
  final Map<String, String> _timeframeState = {};

  bool _isLoading = true;
  Timer? _autoRefreshTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 1. Instant zero-latency display: show pre-cached stocks immediately (0ms)
    final cached = StockRepository.instance.currentCachedStocks;
    _stocks = cached;
    _isLoading = cached.isEmpty;

    // 2. Fetch fresh live quotes in background
    _loadStockData();

    // 3. Auto-refresh live quotes once per hour
    _autoRefreshTimer = Timer.periodic(const Duration(hours: 1), (_) {
      if (mounted && widget.isActive) {
        _loadStockData();
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-collapse expanded stock graph cards when user navigates away from Home tab
    if (oldWidget.isActive && !widget.isActive) {
      _collapseAllGraphs();
    }
  }

  Future<void> _loadStockData({bool forceRefresh = false}) async {
    final stocks =
        await StockRepository.instance.getStockList(forceRefresh: forceRefresh);
    final pinned = await StockRepository.instance.getPinnedTickers();

    if (mounted) {
      setState(() {
        _stocks = stocks;
        _pinnedTickers = pinned;
        _isLoading = false;
      });
    }
  }

  void _collapseAllGraphs() {
    setState(() {
      _expandedState.clear();
      _timeframeState.clear();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    final name = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!.trim()
        : 'Trader';
    if (hour < 12) return 'Good Morning, $name';
    if (hour < 17) return 'Good Afternoon, $name';
    return 'Good Evening, $name';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColorLocker.imperialGold,
        ),
      );
    }

    // Map domain models to UI card representations
    final List<StockCardData> allCards = _stocks.map((stock) {
      final String ticker = stock.ticker;
      final bool isPinned = _pinnedTickers.contains(ticker);
      final bool isExpanded = _expandedState[ticker] ?? false;
      final String timeframe = _timeframeState[ticker] ?? '1D';

      return StockCardData.fromModel(
        stock,
        isPinned: isPinned,
        isGraphExpanded: isExpanded,
        selectedTimeframe: timeframe,
      );
    }).toList();

    // Compute sorted order: pinned cards on top (alphabetical), unpinned cards below (alphabetical)
    final List<StockCardData> sortedCards = List<StockCardData>.of(allCards)
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return a.companyName.compareTo(b.companyName);
      });

    // Calculate dynamic top offsets for smooth sliding physics
    const double cardSpacing = 16.0;
    final Map<String, double> topOffsets = {};
    double currentTop = 0.0;
    for (int i = 0; i < sortedCards.length; i++) {
      final card = sortedCards[i];
      topOffsets[card.ticker] = currentTop;
      final double currentCardHeight = card.isGraphExpanded ? 275.0 : 150.0;
      currentTop += currentCardHeight + cardSpacing;
    }

    final double stackTotalHeight = currentTop;
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double topPadding = statusBarHeight + 56.0 + 16.0;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (widget.onScrollProgress != null &&
            notification.metrics.axis == Axis.vertical) {
          final double offset = notification.metrics.pixels;
          final double progress = (offset / 60.0).clamp(0.0, 1.0);
          widget.onScrollProgress!(progress);
        }
        return false;
      },
      child: RefreshIndicator(
        color: AppColorLocker.imperialGold,
        backgroundColor: AppColorLocker.cardCharcoal,
        onRefresh: () => _loadStockData(forceRefresh: true),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: topPadding,
            bottom: 100,
          ),
          child: Column(
            children: [
              // User Greeting Headline
              Text(
                _getGreeting(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColorLocker.pureWhite,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 14),

              // Luxury Segmented Market Countdown Clock Prototype (Isolated Repaint Layer)
              const RepaintBoundary(
                child: MarketCountdownClock(),
              ),
              const SizedBox(height: 20),

              // Physical AnimatedPositioned Stack handling dynamic height & sliding position
              SizedBox(
                height: stackTotalHeight,
                width: double.infinity,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: allCards.map((cardData) {
                    final String ticker = cardData.ticker;
                    final double targetTop = topOffsets[ticker] ?? 0.0;
                    final double currentCardHeight =
                        cardData.isGraphExpanded ? 275.0 : 150.0;

                    return AnimatedPositioned(
                      key: ValueKey<String>(ticker),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.fastOutSlowIn,
                      top: targetTop,
                      left: 0,
                      right: 0,
                      height: currentCardHeight,
                      child: RepaintBoundary(
                        child: StockCard(
                          data: cardData,
                          onPinTap: () {
                            final bool newPinnedState = !cardData.isPinned;
                            setState(() {
                              if (newPinnedState) {
                                _pinnedTickers.add(ticker);
                              } else {
                                _pinnedTickers.remove(ticker);
                              }
                            });
                            StockRepository.instance.setPinnedStatus(ticker, newPinnedState);
                          },
                          onPredictTap: () {
                            _collapseAllGraphs();
                            widget.onNavigateToTab?.call(1);
                          },
                          onGraphTap: () {
                            setState(() {
                              final bool willExpand = !cardData.isGraphExpanded;
                              _expandedState[ticker] = willExpand;
                              if (!willExpand) {
                                _timeframeState[ticker] = '1D';
                              }
                            });
                          },
                          onTimeframeSelected: (tf) {
                            setState(() {
                              _timeframeState[ticker] = tf;
                            });
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
