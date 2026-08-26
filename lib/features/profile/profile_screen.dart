import 'package:flutter/material.dart';
import '../../utils/app_color_locker.dart';

/// Profile tab view with AutomaticKeepAliveClientMixin for 100% state preservation
class ProfileScreen extends StatefulWidget {
  final String? userName;

  const ProfileScreen({
    super.key,
    this.userName,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final String displayName =
        (widget.userName != null && widget.userName!.trim().isNotEmpty)
            ? widget.userName!.trim()
            : 'Member Profile';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: AppColorLocker.charcoalGray,
              child: Icon(
                Icons.person_rounded,
                size: 40,
                color: AppColorLocker.imperialGold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColorLocker.pureWhite,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'SENTIX Verified Member',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColorLocker.paleGold,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
