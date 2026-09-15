import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../utils/app_color_locker.dart';

/// Dynamic Header for SENTIX
/// - Expanded State (Home top / initial load): Centered 'SENTIX' + Greeting underneath.
/// - Compact State (Scrolled down / other tabs): 'SENTIX' on top-left, User name on top-right.
/// - Zero isolated box / zero rigid AppBar container.
class SentixDynamicHeader extends StatelessWidget {
  final double progress; // 0.0 = Expanded, 1.0 = Compact
  final String userName;
  final String userAvatarAsset;
  final VoidCallback? onProfileTap;

  const SentixDynamicHeader({
    super.key,
    required this.progress,
    required this.userName,
    this.userAvatarAsset = 'assets/icon/Nav_profile.png',
    this.onProfileTap,
  });

  String _getGreetingPhrase() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double clampedProgress = progress.clamp(0.0, 1.0);
    final double smoothEntrance = Curves.easeInOutCubic.transform(clampedProgress);
    final double contentHeight = lerpDouble(88.0, 56.0, smoothEntrance)!;
    final double totalHeight = statusBarHeight + contentHeight;

    // Greeting opacity: Fades out smoothly on transition
    final double greetingOpacity = Curves.easeOut.transform((1.0 - clampedProgress * 1.8).clamp(0.0, 1.0));

    // Right profile pill opacity & smooth slide translation
    final double profileOpacity = ((clampedProgress - 0.15) / 0.85).clamp(0.0, 1.0);
    final double profileSlideX = 24.0 * (1.0 - smoothEntrance);

    // SENTIX font size & alignment interpolation
    final double sentixFontSize = lerpDouble(26.0, 16.0, smoothEntrance)!;
    final double sentixLetterSpacing = lerpDouble(1.4, 1.0, smoothEntrance)!;
    final Alignment sentixAlignment = Alignment.lerp(
      const Alignment(0.0, -0.60),
      const Alignment(-1.0, 0.0),
      smoothEntrance,
    )!;

    final greetingPhrase = _getGreetingPhrase();

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 16.0,
          sigmaY: 16.0,
        ),
        child: Container(
          height: totalHeight,
          width: double.infinity,
          padding: EdgeInsets.only(top: statusBarHeight),
          decoration: BoxDecoration(
            color: AppColorLocker.obsidianBlack.withValues(alpha: 0.94),
            border: Border(
              bottom: BorderSide(
                color: AppColorLocker.pureWhite.withValues(alpha: 0.08),
                width: 0.8,
              ),
            ),
          ),
          child: SizedBox(
            height: contentHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
              // 1. SENTIX Brand Logo (Smoothly glides from Center to Top-Left)
              Align(
                alignment: sentixAlignment,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: lerpDouble(0.0, 20.0, smoothEntrance)!,
                    top: lerpDouble(10.0, 0.0, smoothEntrance)!,
                  ),
                  child: Text(
                    'SENTIX',
                    style: TextStyle(
                      fontFamily: 'MonumentExtended',
                      fontSize: sentixFontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColorLocker.pureWhite,
                      letterSpacing: sentixLetterSpacing,
                    ),
                  ),
                ),
              ),

              // 2. Centered Greeting (Visible only when expanded at initial load)
              if (greetingOpacity > 0.01)
                Align(
                  alignment: const Alignment(0.0, 0.76),
                  child: Opacity(
                    opacity: greetingOpacity,
                    child: Text(
                      '$greetingPhrase, $userName',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: AppColorLocker.pureWhite,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),

              // 3. Compact User Name & Avatar Action Pill (Buttery smooth slide-in from right)
              if (profileOpacity > 0.01)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Opacity(
                      opacity: profileOpacity,
                      child: Transform.translate(
                        offset: Offset(profileSlideX, 0.0),
                        child: GestureDetector(
                          onTap: onProfileTap,
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorLocker.pureWhite,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF1E222A),
                                  border: Border.all(
                                    color: AppColorLocker.imperialGold.withValues(alpha: 0.6),
                                    width: 1.0,
                                  ),
                                ),
                                child: Center(
                                  child: Image.asset(
                                    userAvatarAsset,
                                    width: 14,
                                    height: 14,
                                    color: AppColorLocker.imperialGold,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.person_rounded,
                                      size: 14,
                                      color: AppColorLocker.imperialGold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
