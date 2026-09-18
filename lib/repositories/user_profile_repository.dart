import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';

/// Cross-platform repository for managing user profile state and persistence.
class UserProfileRepository {
  static final UserProfileRepository instance = UserProfileRepository._init();
  UserProfileRepository._init();

  static const String _userPrefKey = 'sentix_user_name';
  static const String _userAvatarPrefKey = 'sentix_user_avatar';

  String? _cachedUserName;
  String? _cachedUserAvatar;

  bool get _shouldUseSQLite {
    if (kIsWeb) return false;
    try {
      if (Platform.environment.containsKey('FLUTTER_TEST')) return false;
    } catch (_) {}
    return true;
  }

  /// Saves the user's name to persistent storage.
  Future<void> saveUserName(String name) async {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    _cachedUserName = trimmedName;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userPrefKey, trimmedName);

    if (_shouldUseSQLite) {
      try {
        await DatabaseHelper.instance.saveUserProfile(trimmedName);
      } catch (_) {}
    }
  }

  /// Retrieves the saved user name if present.
  Future<String?> getUserName() async {
    if (_cachedUserName != null && _cachedUserName!.trim().isNotEmpty) {
      return _cachedUserName!.trim();
    }

    final prefs = await SharedPreferences.getInstance();
    final prefName = prefs.getString(_userPrefKey);
    if (prefName != null && prefName.trim().isNotEmpty) {
      _cachedUserName = prefName.trim();
      return _cachedUserName;
    }

    if (_shouldUseSQLite) {
      try {
        final dbName = await DatabaseHelper.instance.getUserProfileName();
        if (dbName != null && dbName.trim().isNotEmpty) {
          _cachedUserName = dbName.trim();
          await prefs.setString(_userPrefKey, _cachedUserName!);
          return _cachedUserName;
        }
      } catch (_) {}
    }

    return null;
  }

  /// Saves the user's avatar key/asset to persistent storage.
  Future<void> saveUserAvatar(String avatarKey) async {
    _cachedUserAvatar = avatarKey;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userAvatarPrefKey, avatarKey);

    if (_shouldUseSQLite) {
      try {
        await DatabaseHelper.instance.saveUserAvatar(avatarKey);
      } catch (_) {}
    }
  }

  /// Retrieves the saved user avatar if present.
  Future<String?> getUserAvatar() async {
    if (_cachedUserAvatar != null && _cachedUserAvatar!.trim().isNotEmpty) {
      return _cachedUserAvatar!.trim();
    }

    final prefs = await SharedPreferences.getInstance();
    final prefAvatar = prefs.getString(_userAvatarPrefKey);
    if (prefAvatar != null && prefAvatar.trim().isNotEmpty) {
      _cachedUserAvatar = prefAvatar.trim();
      return _cachedUserAvatar;
    }

    if (_shouldUseSQLite) {
      try {
        final dbAvatar = await DatabaseHelper.instance.getUserAvatar();
        if (dbAvatar != null && dbAvatar.trim().isNotEmpty) {
          _cachedUserAvatar = dbAvatar.trim();
          await prefs.setString(_userAvatarPrefKey, _cachedUserAvatar!);
          return _cachedUserAvatar;
        }
      } catch (_) {}
    }

    return null;
  }
}
