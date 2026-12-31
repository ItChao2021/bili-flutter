import 'package:flutter/material.dart';

/// 仿 B 站语义化配色表，集中维护浅色、深色模式与排行榜奖牌色值。
abstract final class AppColors {
  /// 品牌主色（B 站珊瑚粉）
  static const Color primary = Color(0xFFFB7299);
  static const Color primaryLight = Color(0xFFFF85A8);
  static const Color primarySoftLight = Color(0xFFFFF0F4);
  static const Color primarySoftDark = Color(0xFF331B24);

  // 浅色模式表面与文字色
  static const Color lightBackground = Color(0xFFF2F3F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInput = Color(0xFFF1F2F3);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightTextPrimary = Color(0xFF18191C);
  static const Color lightTextSecondary = Color(0xFF61666D);
  static const Color lightTextSubtle = Color(0xFF9499A0);

  // 深色模式表面与文字色
  static const Color darkBackground = Color(0xFF0F1013);
  static const Color darkSurface = Color(0xFF1A1B1F);
  static const Color darkInput = Color(0xFF262830);
  static const Color darkBorder = Color(0xFF2A2C33);
  static const Color darkTextPrimary = Color(0xFFF1F2F3);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextSubtle = Color(0xFF6B7280);

  // 排行榜前三名金银铜渐变色
  static const Color goldStart = Color(0xFFF59E0B);
  static const Color goldEnd = Color(0xFFFDE047);
  static const Color silverStart = Color(0xFF94A3B8);
  static const Color silverEnd = Color(0xFFE2E8F0);
  static const Color bronzeStart = Color(0xFFB45309);
  static const Color bronzeEnd = Color(0xFFF59E0B);
}
