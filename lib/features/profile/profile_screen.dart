import 'dart:ui';
import 'package:flutter/material.dart';
import '../../repositories/stock_repository.dart';
import '../../repositories/user_profile_repository.dart';
import '../../utils/app_color_locker.dart';

/// Data class representing an avatar option with optical sizing calibration
class AvatarOption {
  final String key;
  final String label;
  final String assetPath;
  final double tileIconSize;
  final double profileIconSize;

  const AvatarOption({
    required this.key,
    required this.label,
    required this.assetPath,
    this.tileIconSize = 28.0,
    this.profileIconSize = 50.0,
  });
}

/// Luxury Profile Screen with optically balanced gold-accented avatar and floating edit dialog
class ProfileScreen extends StatefulWidget {
  final String? userName;
  final String? userAvatar;
  final ValueChanged<String>? onNameChanged;
  final ValueChanged<String>? onAvatarChanged;

  const ProfileScreen({
    super.key,
    this.userName,
    this.userAvatar,
    this.onNameChanged,
    this.onAvatarChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  late String _displayName;
  String _selectedAvatarAsset = 'assets/icon/Nav_profile.png';
  bool _isEditingName = false;
  String? _currentServerIp;
  String? _activeHost;

  static const List<AvatarOption> _avatarOptions = [
    AvatarOption(
      key: 'default',
      label: 'Default',
      assetPath: 'assets/icon/Nav_profile.png',
      tileIconSize: 26.0,
      profileIconSize: 46.0,
    ),
    AvatarOption(
      key: 'trader',
      label: 'Trader',
      assetPath: 'assets/icon/Trader.png',
      tileIconSize: 32.0,
      profileIconSize: 54.0,
    ),
    AvatarOption(
      key: 'executive',
      label: 'Executive',
      assetPath: 'assets/icon/Executive.png',
      tileIconSize: 29.0,
      profileIconSize: 50.0,
    ),
    AvatarOption(
      key: 'analyst',
      label: 'Analyst',
      assetPath: 'assets/icon/Analyst.png',
      tileIconSize: 30.5,
      profileIconSize: 52.0,
    ),
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _displayName = (widget.userName != null && widget.userName!.trim().isNotEmpty)
        ? widget.userName!.trim()
        : 'Alexander Vance';
    if (widget.userAvatar != null && widget.userAvatar!.trim().isNotEmpty) {
      _selectedAvatarAsset = widget.userAvatar!.trim();
    }
    _loadPersistedProfile();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userName != null && widget.userName != oldWidget.userName) {
      _displayName = widget.userName!;
    }
    if (widget.userAvatar != null && widget.userAvatar != oldWidget.userAvatar) {
      _selectedAvatarAsset = widget.userAvatar!;
    }
  }

  Future<void> _loadPersistedProfile() async {
    final savedName = await UserProfileRepository.instance.getUserName();
    final savedAvatar = await UserProfileRepository.instance.getUserAvatar();
    await StockRepository.instance.initCustomServerIp();

    if (mounted) {
      setState(() {
        if (savedName != null && savedName.trim().isNotEmpty) {
          _displayName = savedName.trim();
        }
        if (savedAvatar != null && savedAvatar.trim().isNotEmpty) {
          _selectedAvatarAsset = savedAvatar.trim();
        }
        _currentServerIp = StockRepository.instance.customServerIp;
        _activeHost = StockRepository.instance.activeBaseUrl;
      });
    }
  }

  double _getProfileIconSize(String assetPath) {
    for (final opt in _avatarOptions) {
      if (opt.assetPath == assetPath) return opt.profileIconSize;
    }
    return 50.0;
  }

  void _showAvatarPickerSheet() {
    String pendingSelected = _selectedAvatarAsset;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: BoxDecoration(
                color: const Color(0xFF191C22),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                  width: 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColorLocker.pureWhite.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Choose Profile Icon',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColorLocker.pureWhite,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Select an avatar icon for your executive profile',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9EA6B4),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Real Avatar Icons Grid Row (Optically balanced)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _avatarOptions.map((option) {
                      final bool isSelected = pendingSelected == option.assetPath;

                      return _AvatarOptionTile(
                        assetPath: option.assetPath,
                        label: option.label,
                        isSelected: isSelected,
                        iconSize: option.tileIconSize,
                        onTap: () async {
                          final navigator = Navigator.of(ctx);

                          // 1. Instantly turn outline & icon yellow in modal
                          setModalState(() {
                            pendingSelected = option.assetPath;
                          });

                          // 2. Update parent screen state & persist
                          setState(() {
                            _selectedAvatarAsset = option.assetPath;
                          });
                          await UserProfileRepository.instance.saveUserAvatar(option.assetPath);
                          widget.onAvatarChanged?.call(option.assetPath);

                          // 3. Tactile 260ms micro-delay so user sees the yellow outline/icon
                          await Future.delayed(const Duration(milliseconds: 260));

                          // 4. Slide down cleanly
                          navigator.pop();
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showEditNameDialog() async {
    setState(() {
      _isEditingName = true;
    });

    final textController = TextEditingController(text: _displayName);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.70),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: SingleChildScrollView(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 380),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF191C22),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                      width: 1.0,
                    ),
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row: Title & Close Button (No drag handle, no subtitle line)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'EDIT DISPLAY NAME',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColorLocker.pureWhite,
                                letterSpacing: 1.2,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(ctx),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColorLocker.pureWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // High-End Input Field
                        TextFormField(
                          controller: textController,
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColorLocker.pureWhite,
                          ),
                          cursorColor: AppColorLocker.imperialGold,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Name cannot be empty';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'Enter your name',
                            hintStyle: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColorLocker.pureWhite.withValues(alpha: 0.35),
                            ),
                            filled: true,
                            fillColor: const Color(0xFF22262F),
                            prefixIcon: const Icon(
                              Icons.badge_outlined,
                              size: 20,
                              color: AppColorLocker.paleGold,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                                width: 1.0,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                                width: 1.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColorLocker.imperialGold,
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColorLocker.charcoalRed,
                                width: 1.0,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColorLocker.charcoalRed,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Action Buttons Row (CANCEL & SAVE NAME - single line, never wraps!)
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 46,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColorLocker.pureWhite.withValues(alpha: 0.15),
                                      width: 1.0,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text(
                                    'CANCEL',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColorLocker.pureWhite,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    if (formKey.currentState?.validate() ?? false) {
                                      final newName = textController.text.trim();
                                      setState(() {
                                        _displayName = newName;
                                      });
                                      await UserProfileRepository.instance.saveUserName(newName);
                                      widget.onNameChanged?.call(newName);
                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColorLocker.imperialGold,
                                    foregroundColor: AppColorLocker.obsidianBlack,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text(
                                    'SAVE NAME',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (mounted) {
      setState(() {
        _isEditingName = false;
      });
    }
  }

  Future<void> _showServerConfigDialog() async {
    final textController = TextEditingController(
      text: _currentServerIp ?? '10.222.68.233:8000',
    );
    String? testMessage;
    bool isSuccess = false;
    bool isTesting = false;

    await showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.70),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: SingleChildScrollView(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 380),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
                      decoration: BoxDecoration(
                        color: const Color(0xFF191C22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'API SERVER IP',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorLocker.pureWhite,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(ctx),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColorLocker.pureWhite,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Enter your computer\'s Wi-Fi IP so your phone can fetch live stock data over Wi-Fi.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: AppColorLocker.pureWhite.withValues(alpha: 0.60),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: textController,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColorLocker.pureWhite,
                            ),
                            cursorColor: AppColorLocker.imperialGold,
                            decoration: InputDecoration(
                              hintText: 'e.g. 10.222.68.233:8000',
                              hintStyle: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: AppColorLocker.pureWhite.withValues(alpha: 0.35),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF22262F),
                              prefixIcon: const Icon(
                                Icons.dns_rounded,
                                size: 18,
                                color: AppColorLocker.imperialGold,
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColorLocker.pureWhite.withValues(alpha: 0.10),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColorLocker.pureWhite.withValues(alpha: 0.10),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColorLocker.imperialGold,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (testMessage != null) ...[
                            Row(
                              children: [
                                Icon(
                                  isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                                  size: 14,
                                  color: isSuccess ? const Color(0xFF34C759) : const Color(0xFFFF453A),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    testMessage!,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSuccess ? const Color(0xFF34C759) : const Color(0xFFFF453A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: OutlinedButton(
                                    onPressed: isTesting
                                        ? null
                                        : () async {
                                            setModalState(() {
                                              isTesting = true;
                                              testMessage = 'Testing connection...';
                                              isSuccess = false;
                                            });

                                            final ok = await StockRepository.instance.testConnection(
                                              textController.text.trim(),
                                            );

                                            setModalState(() {
                                              isTesting = false;
                                              isSuccess = ok;
                                              testMessage = ok
                                                  ? 'Connected successfully (HTTP 200)'
                                                  : 'Failed to reach server. Check Wi-Fi.';
                                            });
                                          },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColorLocker.pureWhite,
                                      side: BorderSide(
                                        color: AppColorLocker.pureWhite.withValues(alpha: 0.20),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: isTesting
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColorLocker.imperialGold,
                                            ),
                                          )
                                        : const FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              'TEST',
                                              maxLines: 1,
                                              softWrap: false,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.8,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final navigator = Navigator.of(ctx);
                                      final raw = textController.text.trim();
                                      await StockRepository.instance.setCustomServerIp(
                                        raw.isEmpty ? null : raw,
                                      );
                                      await StockRepository.instance.getStockList(forceRefresh: true);

                                      if (mounted) {
                                        setState(() {
                                          _currentServerIp = StockRepository.instance.customServerIp;
                                          _activeHost = StockRepository.instance.activeBaseUrl;
                                        });
                                      }

                                      navigator.pop();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColorLocker.imperialGold,
                                      foregroundColor: AppColorLocker.obsidianBlack,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'APPLY & SAVE',
                                        maxLines: 1,
                                        softWrap: false,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final double mainIconSize = _getProfileIconSize(_selectedAvatarAsset);

    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double topPadding = statusBarHeight + 56.0 + 24.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.only(left: 20, right: 20, top: topPadding, bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Circular Avatar with Yellow Outline + Yellow Icon & '+' Action Badge
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Main Avatar Circle (Clean minimal slate with subtle hairline border)
                Container(
                  width: 100,
                  height: 100,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1E222A),
                    border: Border.all(
                      color: AppColorLocker.pureWhite.withValues(alpha: 0.10),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: Image.asset(
                      _selectedAvatarAsset,
                      width: mainIconSize,
                      height: mainIconSize,
                      color: AppColorLocker.imperialGold,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.person_rounded,
                        size: 48,
                        color: AppColorLocker.imperialGold,
                      ),
                    ),
                  ),
                ),

                // '+' Plus Action Button on Bottom-Right (Moved further out to perimeter)
                Positioned(
                  bottom: -4,
                  right: -4,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _showAvatarPickerSheet,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1E222A),
                          border: Border.all(
                            color: AppColorLocker.imperialGold,
                            width: 1.6,
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: AppColorLocker.imperialGold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Profile Name with Balanced Symmetry (Dead Center relative to avatar)
          Center(
            child: GestureDetector(
              onTap: _showEditNameDialog,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Symmetrical spacer on the left to balance the edit pen icon on the right
                  const SizedBox(width: 26),
                  Text(
                    _displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColorLocker.pureWhite,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.edit_rounded,
                    size: 18,
                    color: _isEditingName
                        ? AppColorLocker.imperialGold
                        : AppColorLocker.pureWhite.withValues(alpha: 0.50),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 3. Status Badge (Outline-only, luxury institutional styling)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColorLocker.imperialGold.withValues(alpha: 0.50),
                width: 0.8,
              ),
            ),
            child: const Text(
              'SENTIX VERIFIED INVESTOR',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppColorLocker.paleGold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 28),

          // 4. Live API Data Feed Connection Card
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF161A22),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColorLocker.pureWhite.withValues(alpha: 0.08),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                // Status Dot indicator
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _activeHost != null
                        ? const Color(0xFF34C759)
                        : const Color(0xFFFF9500),
                    boxShadow: [
                      BoxShadow(
                        color: (_activeHost != null
                                ? const Color(0xFF34C759)
                                : const Color(0xFFFF9500))
                            .withValues(alpha: 0.45),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'LIVE DATA FEED',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColorLocker.paleGold,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _activeHost != null ? 'ONLINE' : 'FALLBACK',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: _activeHost != null
                                  ? const Color(0xFF34C759)
                                  : const Color(0xFFFF9500),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _activeHost != null
                            ? _activeHost!.replaceAll('/api/v1', '')
                            : (_currentServerIp ?? '10.222.68.233:8000 (Wi-Fi)'),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.70),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Configure Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showServerConfigDialog,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColorLocker.pureWhite.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColorLocker.pureWhite.withValues(alpha: 0.12),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.wifi_rounded,
                            size: 13,
                            color: AppColorLocker.imperialGold,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'SERVER',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColorLocker.pureWhite,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper tile widget for avatar options modal
/// Minimalist Luxury design: Optically balanced icon sizing, only outline and icon turn yellow.
class _AvatarOptionTile extends StatelessWidget {
  final String assetPath;
  final String label;
  final bool isSelected;
  final double iconSize;
  final VoidCallback onTap;

  const _AvatarOptionTile({
    required this.assetPath,
    required this.label,
    required this.isSelected,
    this.iconSize = 28.0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          children: [
            // Circular Avatar Option Box
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // Brighter dark slate backdrop so options are clearly visible
                color: const Color(0xFF22262F),
                border: Border.all(
                  // Only outline turns yellow
                  color: isSelected
                      ? AppColorLocker.imperialGold
                      : AppColorLocker.pureWhite.withValues(alpha: 0.14),
                  width: isSelected ? 1.6 : 1.0,
                ),
              ),
              child: Center(
                child: Image.asset(
                  assetPath,
                  width: iconSize,
                  height: iconSize,
                  // Only icon turns yellow
                  color: isSelected
                      ? AppColorLocker.imperialGold
                      : const Color(0xFFB4BAC6),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.person_rounded,
                    size: 26,
                    color: isSelected
                        ? AppColorLocker.imperialGold
                        : const Color(0xFFB4BAC6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Option Label Text
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColorLocker.imperialGold
                    : const Color(0xFFB4BAC6),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
