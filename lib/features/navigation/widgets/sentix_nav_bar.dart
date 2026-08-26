import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../utils/app_color_locker.dart';

class SentixNavItem {
  final String label;
  final String iconAsset;

  const SentixNavItem({
    required this.label,
    required this.iconAsset,
  });
}

/// Custom adaptive floating glassmorphic navigation bar
class SentixNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<SentixNavItem> items;

  const SentixNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isCompact = screenWidth < 360;

    final double iconSize = isCompact ? 20.0 : 22.0;
    final double fontSize = isCompact ? 12.0 : 13.5;
    final double activeHorizontalPadding = isCompact ? 16.0 : 22.0;
    final double inactiveHorizontalPadding = isCompact ? 8.0 : 12.0;

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: isCompact ? 12 : 20,
            left: 16,
            right: 16,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  height: 60,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColorLocker.charcoalGray.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: AppColorLocker.pureWhite.withValues(alpha: 0.15),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(items.length, (index) {
                      final isSelected = index == currentIndex;
                      final item = items[index];

                      return GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.fastOutSlowIn,
                          padding: EdgeInsets.symmetric(
                            horizontal: isSelected
                                ? activeHorizontalPadding
                                : inactiveHorizontalPadding,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            // Clean dark gray monochrome capsule fill
                            color: isSelected
                                ? AppColorLocker.pureWhite
                                    .withValues(alpha: 0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Icon Asset (Left Side)
                              Image.asset(
                                item.iconAsset,
                                width: iconSize,
                                height: iconSize,
                                color: isSelected
                                    ? AppColorLocker.pureWhite
                                    : AppColorLocker.pureWhite
                                        .withValues(alpha: 0.45),
                              ),

                              // Text Label (Right Side) with zero overflow protection
                              ClipRect(
                                child: AnimatedSize(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.fastOutSlowIn,
                                  alignment: Alignment.centerLeft,
                                  child: isSelected
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.only(left: 8),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              item.label,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: fontSize,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColorLocker.pureWhite,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
