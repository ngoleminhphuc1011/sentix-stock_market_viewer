import 'package:flutter/material.dart';
import '../../core/models/stock_model.dart';
import '../../repositories/stock_repository.dart';
import '../../utils/app_color_locker.dart';
import 'widgets/stock_card.dart';

/// Home tab view displaying user greeting and dynamic stock cards driven by [StockRepository].
/// Features physics-based sliding pinning animation, graph expansion, and timeframe controls.
class HomeScreen extends StatefulWidget {
  final String? userName;
  final ValueChanged<int>? onNavigateToTab;
  final bool isActive;

  const HomeScreen({
    super.key,
    this.userName,
    this.onNavigateToTab,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<StockModel> _stocks = [];
  Set<String> _pinnedTickers = {};

  // Per-card dynamic UI states (Keyed by ticker)
  final Map<String, bool> _expandedState = {};
  final Map<String, String> _timeframeState = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStockData();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-collapse expanded stock graph cards when user navigates away from Home tab
    if (oldWidget.isActive && !widget.isActive) {
      _collapseAllGraphs();
    }
  }

  Future<void> _loadStockData() async {
    final stocks = await StockRepository.instance.getStockList();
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
    final name = widget.userName ?? 'Trader';
    if (hour < 12) return 'Good Morning, $name';
    if (hour < 17) return 'Good Afternoon, $name';
    return 'Good Evening, $name';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColorLocker.imperialGold,
        ),
      );
    }

    final greeting = _getGreeting();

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

    // Compute sorted order based on pin status (pinned cards positioned at top)
    final List<StockCardData> sortedCards = List.from(allCards);
    sortedCards.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return 0;
    });

    // Calculate dynamic top offsets for smooth sliding physics
    const double cardSpacing = 16.0;
    final Map<String, double> topOffsets = {};
    double currentTop = 0.0;

    for (int i = 0; i < sortedCards.length; i++) {
      final card = sortedCards[i];
      topOffsets[card.ticker] = currentTop;
      final double currentCardHeight = card.isGraphExpanded ? 240.0 : 130.0;
      currentTop += currentCardHeight + cardSpacing;
    }

    final double stackTotalHeight = currentTop;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 100),
      child: Column(
        children: [
          // Greeting Header
          Text(
            greeting,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColorLocker.pureWhite,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Luxury Stock Sentiment Tracker',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColorLocker.paleGold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 24),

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
                    cardData.isGraphExpanded ? 240.0 : 130.0;

                return AnimatedPositioned(
                  key: ValueKey<String>(ticker),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.fastOutSlowIn,
                  top: targetTop,
                  left: 0,
                  right: 0,
                  height: currentCardHeight,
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
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
