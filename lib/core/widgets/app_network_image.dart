import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'cover_art.dart';

/// 统一网络图片组件：内部使用 [CachedNetworkImage] 做磁盘与内存缓存，
/// 当链接为空或加载失败时自动展示与视频 ID 绑定的定制矢量风格渐变封面。
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.seed = '',
    this.showPlayOverlay = true,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final String seed;
  final bool showPlayOverlay;

  static const List<List<Color>> _palettes = <List<Color>>[
    <Color>[Color(0xFFFB7299), Color(0xFFE11D48), Color(0xFF9F1239)],
    <Color>[Color(0xFF2563EB), Color(0xFF0891B2), Color(0xFF0F766E)],
    <Color>[Color(0xFF6D28D9), Color(0xFFDB2777), Color(0xFF831843)],
    <Color>[Color(0xFF059669), Color(0xFF0D9488), Color(0xFF115E59)],
    <Color>[Color(0xFFEA580C), Color(0xFFDC2626), Color(0xFF991B1B)],
    <Color>[Color(0xFF4F46E5), Color(0xFF2563EB), Color(0xFF1E3A8A)],
    <Color>[Color(0xFF0284C7), Color(0xFF059669), Color(0xFF065F46)],
  ];

  @override
  Widget build(BuildContext context) {
    // 内置演示数据使用本地矢量封面，避免发起无效的网络请求。
    const prefix = 'artwork:';
    if (url.startsWith(prefix)) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(
          width: width,
          height: height,
          child: CoverArt(url.substring(prefix.length)),
        ),
      );
    }
    final hash = seed.hashCode.abs();
    final palette = _palettes[hash % _palettes.length];
    final placeholder = _ArtisticCoverFallback(
      colors: palette,
      variant: hash % 4,
      width: width,
      height: height,
      showPlayOverlay: showPlayOverlay,
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              width: width,
              height: height,
              fit: fit,
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }
}

/// 圆形网络头像组件：带缓存与错误兜底（失败时回退为文字首字母头像）。
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.url,
    required this.fallbackText,
    this.radius = 20,
    this.backgroundColor = AppColors.primary,
  });

  final String url;
  final String fallbackText;
  final double radius;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[backgroundColor, backgroundColor.withOpacity(0.75)],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        fallbackText,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.65,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => fallback,
                errorWidget: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

class _ArtisticCoverFallback extends StatelessWidget {
  const _ArtisticCoverFallback({
    required this.colors,
    required this.variant,
    required this.showPlayOverlay,
    this.width,
    this.height,
  });

  final List<Color> colors;
  final int variant;
  final bool showPlayOverlay;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(painter: _CoverPatternPainter(variant: variant)),
          if (showPlayOverlay)
            Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.38),
                    width: 1.2,
                  ),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 根据视频 seed 生成不同风格的轻量矢量背景纹样（代码窗、波形、星夜山峦、节点网络）。
class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter({required this.variant});

  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final softWhite = Paint()..color = Colors.white.withOpacity(0.14);
    final softDark = Paint()..color = Colors.black.withOpacity(0.18);
    final strokeWhite = Paint()
      ..color = Colors.white.withOpacity(0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    switch (variant) {
      case 0:
        // 代码窗口与几何光斑
        canvas.drawCircle(Offset(w * 0.85, h * 0.2), h * 0.36, softWhite);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.56, h * 0.6),
            const Radius.circular(8),
          ),
          softDark,
        );
        canvas.drawLine(
          Offset(w * 0.14, h * 0.34),
          Offset(w * 0.44, h * 0.34),
          strokeWhite,
        );
        canvas.drawLine(
          Offset(w * 0.18, h * 0.48),
          Offset(w * 0.56, h * 0.48),
          strokeWhite,
        );
        canvas.drawLine(
          Offset(w * 0.14, h * 0.62),
          Offset(w * 0.38, h * 0.62),
          strokeWhite,
        );
      case 1:
        // 音频/视频双波形曲线
        final wave1 = Path()
          ..moveTo(0, h * 0.62)
          ..quadraticBezierTo(w * 0.25, h * 0.22, w * 0.5, h * 0.52)
          ..quadraticBezierTo(w * 0.75, h * 0.8, w, h * 0.36);
        final wave2 = Path()
          ..moveTo(0, h * 0.74)
          ..quadraticBezierTo(w * 0.3, h * 0.42, w * 0.62, h * 0.68)
          ..quadraticBezierTo(w * 0.85, h * 0.86, w, h * 0.52);
        canvas.drawPath(wave1, strokeWhite);
        canvas.drawPath(
          wave2,
          Paint()
            ..color = Colors.white.withOpacity(0.16)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawCircle(Offset(w * 0.18, h * 0.24), h * 0.16, softWhite);
      case 2:
        // 霓虹城市/山峦剪影
        canvas.drawCircle(Offset(w * 0.78, h * 0.26), h * 0.2, softWhite);
        final hill = Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.3, h * 0.42, w * 0.58, h * 0.68)
          ..quadraticBezierTo(w * 0.8, h * 0.84, w, h * 0.54)
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(hill, softDark);
      default:
        // 并发节点连接图
        final p1 = Offset(w * 0.24, h * 0.48);
        final p2 = Offset(w * 0.76, h * 0.44);
        final p3 = Offset(w * 0.52, h * 0.22);
        canvas.drawLine(p1, p2, strokeWhite);
        canvas.drawLine(p1, p3, strokeWhite);
        canvas.drawLine(p3, p2, strokeWhite);
        canvas.drawCircle(p1, h * 0.18, softWhite);
        canvas.drawCircle(p2, h * 0.22, softWhite);
        canvas.drawCircle(p3, h * 0.12, softWhite);
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
