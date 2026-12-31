import 'package:flutter/material.dart';

/// 仿 B 站语义化配色表，集中维护浅色与深色模式。
abstract final class AppColors {
  /// 品牌主色（B 站珊瑚粉）
  static const Color primary = Color(0xFFFB7299);
  static const Color primaryInk = Color(0xFFCB245D);
  static const Color primaryLight = Color(0xFFFF85A8);
  static const Color primarySoftLight = Color(0xFFFFEFF4);
  static const Color primarySoftDark = Color(0xFF422436);

  // 浅色模式表面与文字色
  static const Color lightBackground = Color(0xFFF5F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInput = Color(0xFFF7F8FB);
  static const Color lightBorder = Color(0xFFE4E6EE);
  static const Color lightTextPrimary = Color(0xFF1C2034);
  static const Color lightTextSecondary = Color(0xFF656A80);
  static const Color lightTextSubtle = Color(0xFF777C8F);

  // 深色模式表面与文字色
  static const Color darkBackground = Color(0xFF10111B);
  static const Color darkSurface = Color(0xFF191C29);
  static const Color darkInput = Color(0xFF232738);
  static const Color darkBorder = Color(0xFF353A4F);
  static const Color darkTextPrimary = Color(0xFFF7F8FB);
  static const Color darkTextSecondary = Color(0xFFB4B9CE);
  static const Color darkTextSubtle = Color(0xFF979DB4);
}

extension AppPalette on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;
  Color get accent => _isDark ? AppColors.primaryLight : AppColors.primaryInk;
  Color get accentSurface =>
      _isDark ? AppColors.primarySoftDark : AppColors.primarySoftLight;
  Color get mutedText =>
      _isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
}
