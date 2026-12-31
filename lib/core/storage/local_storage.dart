import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over persistent key-value storage (`SharedPreferences`).
class LocalStorage {
  LocalStorage(this._prefs);

  static const String _keyBoardingPass = 'bili_boarding_pass';
  static const String _keyUserName = 'bili_user_name';
  static const String _keyThemeMode = 'bili_theme_mode';

  final SharedPreferences _prefs;

  /// Persisted session token sent via the `boarding-pass` HTTP header.
  String? get boardingPass => _prefs.getString(_keyBoardingPass);

  /// Saves the session token returned by `/user/login`.
  Future<bool> setBoardingPass(String token) =>
      _prefs.setString(_keyBoardingPass, token);

  /// Removes the persisted session token on logout.
  Future<bool> clearBoardingPass() => _prefs.remove(_keyBoardingPass);

  /// Cached display name of the currently signed-in account.
  String? get userName => _prefs.getString(_keyUserName);

  /// Persists the signed-in account name locally.
  Future<bool> setUserName(String name) => _prefs.setString(_keyUserName, name);

  /// Clears the cached account name on logout.
  Future<bool> clearUserName() => _prefs.remove(_keyUserName);

  /// Restores the saved [ThemeMode], defaulting to [ThemeMode.system].
  ThemeMode get themeMode {
    final stored = _prefs.getString(_keyThemeMode);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(_keyThemeMode, value);
  }
}
