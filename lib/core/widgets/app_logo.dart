import 'package:flutter/material.dart';

/// 导航和访客头像使用透明底的小电视，启动图标另带天空背景。
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/mark.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
    );
  }
}
