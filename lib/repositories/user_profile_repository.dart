import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';

/// Cross-platform repository for managing user profile state and persistence.
class UserProfileRepository {
  static final UserProfileRepository instance = UserProfileRepository._init();
  UserProfileRepository._init();

  static const String _userPrefKey = 'sentix_user_name';

  /// Saves the user's name to persistent storage.
  Future<void> saveUserName(String name) async {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userPrefKey, trimmedName);
    } else {
      await DatabaseHelper.instance.saveUserProfile(trimmedName);
    }
  }

  /// Retrieves the saved user name if present.
  Future<String?> getUserName() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_userPrefKey);
    } else {
      return await DatabaseHelper.instance.getUserProfileName();
    }
  }
}

