import 'package:flutter/material.dart';
import '../../utils/app_color_locker.dart';

/// Home tab view with AutomaticKeepAliveClientMixin for 100% state preservation
class HomeScreen extends StatefulWidget {
  final String? userName;

  const HomeScreen({
    super.key,
    this.userName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final String greeting =
        (widget.userName != null && widget.userName!.trim().isNotEmpty)
            ? 'Welcome back, ${widget.userName!.trim()}'
            : 'Luxury Stock Sentiment Tracker';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            const SizedBox(height: 12),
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
          ],
        ),
      ),
    );
  }
}
