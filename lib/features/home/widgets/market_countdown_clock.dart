import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../utils/app_color_locker.dart';
import '../../../utils/market_session_helper.dart';

/// Minimalist Luxury Market Session Countdown Clock
/// Renders 4 tactile dark-glass tiles (Days, Hours, Minutes, Seconds) with semi-transparent glassmorphism.
class MarketCountdownClock extends StatefulWidget {
  final DateTime? customNow;

  const MarketCountdownClock({
    super.key,
    this.customNow,
  });

  @override
  State<MarketCountdownClock> createState() => _MarketCountdownClockState();
}

class _MarketCountdownClockState extends State<MarketCountdownClock> {
  late MarketCountdownData _countdownData;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _startTicker();
  }

  void _updateTime() {
    _countdownData = MarketSessionHelper.getMarketCountdown(widget.customNow);
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _updateTime();
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: double.infinity,
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColorLocker.charcoalGray.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColorLocker.pureWhite.withValues(alpha: 0.10),
                width: 1.0,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final Widget content = Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left Column: Session State & Action Info
                    Flexible(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Top: Luxury Financial Status Micro-Badge (Transparent Fill, Colored Outline)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: _countdownData.statusColor.withValues(alpha: 0.55),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              _countdownData.statusLabel,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: _countdownData.statusColor,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),

                          // Bottom Row: Action Phrase + Market Tag
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  _countdownData.actionDescription,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColorLocker.pureWhite.withValues(alpha: 0.70),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'NYSE (ET)',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColorLocker.pureWhite.withValues(alpha: 0.35),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Right Row: 4 Minimalist Compact Countdown Tiles (Days, Hours, Minutes, Seconds)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CompactCountdownTile(
                          key: const ValueKey('tile_days'),
                          value: _countdownData.formattedDays,
                          unit: 'D',
                        ),
                        const SizedBox(width: 4),
                        _CompactCountdownTile(
                          key: const ValueKey('tile_hours'),
                          value: _countdownData.formattedHours,
                          unit: 'H',
                        ),
                        const SizedBox(width: 4),
                        _CompactCountdownTile(
                          key: const ValueKey('tile_minutes'),
                          value: _countdownData.formattedMinutes,
                          unit: 'M',
                        ),
                        const SizedBox(width: 4),
                        _CompactCountdownTile(
                          key: const ValueKey('tile_seconds'),
                          value: _countdownData.formattedSeconds,
                          unit: 'S',
                        ),
                      ],
                    ),
                  ],
                );

                // Auto-scale gracefully if available space is narrower than 340px
                if (constraints.maxWidth < 340) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 340,
                      child: content,
                    ),
                  );
                }

                return content;
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact Minimalist Countdown Tile with Mechanical Rolling Digit Animation
class _CompactCountdownTile extends StatelessWidget {
  final String value;
  final String unit;

  const _CompactCountdownTile({
    super.key,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 0.8,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Rigidly sized & clipped window for digits ONLY
          SizedBox(
            height: 18,
            width: 36,
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                  return Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      ...previousChildren,
                      ?currentChild,
                    ],
                  );
                },
                transitionBuilder: (Widget child, Animation<double> animation) {
                  final bool isCurrent = child.key == ValueKey<String>(value);
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: isCurrent ? const Offset(0.0, 1.0) : const Offset(0.0, -1.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
                child: Text(
                  value,
                  key: ValueKey<String>(value),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColorLocker.pureWhite,
                    letterSpacing: -0.3,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 1),

          // Sub-unit label (D, H, M, S) - 100% Static
          Text(
            unit,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 7.5,
              fontWeight: FontWeight.w600,
              color: AppColorLocker.pureWhite.withValues(alpha: 0.40),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
