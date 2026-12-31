import 'package:flutter/material.dart';

import '../storage/local_storage.dart';
import '../utils/safe_change_notifier.dart';

/// 主题控制器：管理浅色/深色/跟随系统三种模式，并同步到本地持久化存储。
class ThemeController extends SafeChangeNotifier {
  ThemeController(this._storage) : _themeMode = _storage.themeMode;

  final LocalStorage _storage;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  /// 判断当前上下文实际生效的是否为深色模式（兼容系统跟随模式）。
  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  /// 设置新的主题模式并写入本地缓存。
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.setThemeMode(mode);
  }

  /// 一键在浅色与深色模式之间切换。
  Future<void> toggleDarkMode(BuildContext context) {
    final nextMode = isDark(context) ? ThemeMode.light : ThemeMode.dark;
    return setThemeMode(nextMode);
  }
}
