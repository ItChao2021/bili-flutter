import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 账号区域共用的天空。云层跟随容器宽度，星星和行星保持原始比例。
class CloudScene extends StatelessWidget {
  const CloudScene({super.key, this.child, this.soft = false});
  final Widget? child;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: CustomPaint(
        painter: _Sky(Theme.of(context).brightness == Brightness.dark, soft),
        child: child,
      ),
    );
  }
}

class _Sky extends CustomPainter {
  const _Sky(this.dark, this.soft);
  final bool dark;
  final bool soft;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (size.isEmpty) return;
    final u = math.min(w, h * 1.8);
    final bg = dark
        ? const [Color(0xFF18224D), Color(0xFF554681), Color(0xFFBF749D)]
        : const [Color(0xFF93D7FF), Color(0xFFD9D7FF), Color(0xFFFFC3D5)];
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: bg,
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = null;

    void cloud(double x, double y, double radius, Color color) {
      paint.color = color;
      final center = Offset(x * w, y * h);
      for (final (dx, dy, r) in [
        (-1.0, 0.2, 0.58),
        (-0.15, -0.08, 0.86),
        (0.77, 0.14, 0.65),
        (1.35, 0.33, 0.40),
      ]) {
        canvas.drawCircle(
          center + Offset(dx * radius, dy * radius),
          radius * r,
          paint,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center + Offset(0, radius * .48),
            width: radius * 3.3,
            height: radius * .68,
          ),
          Radius.circular(radius * .34),
        ),
        paint,
      );
    }

    final stars = math.Random(45);
    for (var i = 0; i < 36; i++) {
      final center = Offset(w * stars.nextDouble(), h * stars.nextDouble());
      final r = (i % 5 == 0 ? 0.015 : 0.004) * u;
      paint.color = Colors.white.withOpacity(0.48 + stars.nextDouble() * .5);
      if (i % 5 == 0) {
        canvas.drawPath(
          Path()
            ..moveTo(center.dx, center.dy - r * 1.4)
            ..relativeLineTo(r * .27, r)
            ..relativeLineTo(r, .4 * r)
            ..relativeLineTo(-r, .4 * r)
            ..relativeLineTo(-r * .27, r)
            ..relativeLineTo(-r * .27, -r)
            ..relativeLineTo(-r, -.4 * r)
            ..relativeLineTo(r, -.4 * r)
            ..close(),
          paint,
        );
      } else {
        canvas.drawCircle(center, r, paint);
      }
    }

    // 有光环的小行星
    canvas.save();
    canvas.translate(w * .82, h * (h < 230 ? .5 : .30));
    canvas.rotate(-.38);
    final radius = u * .053;
    final planet = Rect.fromCircle(center: Offset.zero, radius: radius);
    paint.color = Colors.white;
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFF3C6), Color(0xFFFFA4AF)],
    ).createShader(planet);
    canvas.drawOval(planet, paint);
    paint
      ..shader = null
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = u * .007;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 3.6,
        height: radius * .85,
      ),
      -.87,
      math.pi + 1.74,
      false,
      paint,
    );
    canvas.restore();
    paint.style = PaintingStyle.fill;
    final distant = dark ? const Color(0xFF74659D) : const Color(0xFFE9EAFF);
    final front = dark ? const Color(0xFF403B71) : const Color(0xFFFFF6FA);
    cloud(.09, .39, u * .065, distant);
    cloud(1, .53, u * .052, distant);
    cloud(.0, .83, u * .16, distant);
    cloud(.94, .84, u * .19, distant);
    cloud(.52, .98, u * .2, distant);
    cloud(.22, 1.04, u * .22, front);
    cloud(.84, 1.05, u * .24, front);
    if (soft) {
      canvas.drawRect(
        rect,
        Paint()
          ..color = dark ? const Color(0xB71D1B32) : const Color(0xAFFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_Sky oldDelegate) =>
      dark != oldDelegate.dark || soft != oldDelegate.soft;
}
