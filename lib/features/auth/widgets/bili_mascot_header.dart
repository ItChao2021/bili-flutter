import 'package:flutter/material.dart';

/// 戴耳机的小电视。密码框获得焦点时双手抬起，失焦后放下。
class BiliMascotHeader extends StatelessWidget {
  const BiliMascotHeader({super.key, required this.protectPassword});
  final bool protectPassword;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: protectPassword ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        builder: (_, progress, __) => CustomPaint(
          size: const Size(260, 204),
          painter: _BiliMascotPainter(progress),
        ),
      ),
    );
  }
}

class _BiliMascotPainter extends CustomPainter {
  const _BiliMascotPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 204);
    const pink = Color(0xFFFC5D91);
    const ruby = Color(0xFFBA3266);
    const ink = Color(0xFF302944);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void line(Offset a, Offset b, double thickness, Color color) {
      canvas.drawLine(
        a,
        b,
        paint
          ..color = color
          ..strokeWidth = thickness,
      );
    }

    void tile(Rect rect, double radius, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint..color = color,
      );
    }

    void dot(double x, double y, double r, Color color) {
      canvas.drawCircle(Offset(x, y), r, paint..color = color);
    }

    canvas.drawOval(
      const Rect.fromLTWH(51, 186, 158, 13),
      paint..color = const Color(0x29582F81),
    );
    canvas.translate(130, 110);
    canvas.rotate(-.065 * (1 - progress));
    canvas.translate(-130, -110);

    for (final side in [-1.0, 1.0]) {
      final tip = Offset(130 + side * 39, 17);
      final base = Offset(130 + side * 12, 54);
      line(base, tip, 10, ruby);
      line(base, tip, 7, pink);
      dot(tip.dx, tip.dy, 9, pink);
      dot(tip.dx - 2, tip.dy - 3, 3, Colors.white70);
    }
    // 耳罩与头梁
    const headband = Rect.fromLTWH(27, 31, 206, 176);
    canvas.drawArc(
      headband,
      3.14,
      3.15,
      false,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = ruby,
    );
    canvas.drawArc(
      headband.shift(const Offset(0, -4)),
      3.14,
      3.15,
      false,
      paint
        ..strokeWidth = 12
        ..color = pink,
    );
    paint.style = PaintingStyle.fill;
    for (final x in [15.0, 211.0]) {
      tile(Rect.fromLTWH(x, 90, 34, 67), 15, ruby);
      tile(Rect.fromLTWH(x, 87, 34, 64), 15, pink);
      tile(Rect.fromLTWH(x + 6, 96, 5, 26), 3, const Color(0xFFFFADC9));
    }
    tile(const Rect.fromLTWH(39, 54, 182, 124), 38, const Color(0xFFC9BAE3));
    tile(const Rect.fromLTWH(39, 47, 182, 124), 38, Colors.white);
    tile(const Rect.fromLTWH(53, 61, 154, 95), 28, const Color(0xFFE8E1F5));
    tile(const Rect.fromLTWH(53, 65, 154, 91), 27, const Color(0xFFFFF4F8));

    for (final side in [-1.0, 1.0]) {
      final eye = 130 + side * 32;
      tile(
        Rect.fromCenter(center: Offset(eye, 105), width: 15, height: 23),
        8,
        ink,
      );
      dot(eye + 2, 100, 3, Colors.white);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(130 + side * 52, 123),
          width: 20,
          height: 10,
        ),
        paint..color = const Color(0xFFFFB7CA),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(119, 120)
        ..quadraticBezierTo(123, 129, 130, 121)
        ..quadraticBezierTo(137, 129, 141, 120),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = ink,
    );
    paint.style = PaintingStyle.fill;

    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(130 + side * (52 - 20 * progress), 166 - 61 * progress);
      canvas.rotate(side * (.12 - .32 * progress));
      final paw = Rect.fromCenter(
        center: Offset.zero,
        width: 48,
        height: 33 + 9 * progress,
      );
      tile(paw.inflate(3), 18, Colors.white);
      tile(paw, 16, pink);
      for (final x in [-9.0, 0.0, 9.0]) {
        dot(x, x == 0 ? -7 : -4, 2.8, const Color(0xFFFFD5E4));
      }
      canvas.drawOval(
        const Rect.fromLTWH(-7, 0, 14, 10),
        paint..color = const Color(0xFFFFD5E4),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BiliMascotPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
