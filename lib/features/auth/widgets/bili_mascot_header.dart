import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// B 站风格探头小电视自定义绘制头部组件：
/// 当 [protectPassword] 为 `true`（密码框聚焦）时抬起双爪捂住眼睛保护密码。
class BiliMascotHeader extends StatelessWidget {
  const BiliMascotHeader({
    super.key,
    required this.protectPassword,
  });

  final bool protectPassword;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
      height: 98,
      child: CustomPaint(
        painter: _BiliMascotPainter(protectPassword: protectPassword),
      ),
    );
  }
}

class _BiliMascotPainter extends CustomPainter {
  const _BiliMascotPainter({required this.protectPassword});

  final bool protectPassword;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200;
    final sy = size.height / 100;
    canvas.scale(sx, sy);

    final antennaPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(74, 24), const Offset(58, 8), antennaPaint);
    canvas.drawLine(const Offset(126, 24), const Offset(142, 8), antennaPaint);

    final tipPaint = Paint()..color = const Color(0xFFFFF0F4);
    canvas.drawCircle(const Offset(57, 7), 3, tipPaint);
    canvas.drawCircle(const Offset(143, 7), 3, tipPaint);

    // TV body
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 22, 112, 72),
      const Radius.circular(22),
    );
    canvas.drawRRect(bodyRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFFFE4EC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Inner screen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(54, 32, 92, 52),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFFFFF5F8),
    );

    // Blush
    final blushPaint = Paint()..color = AppColors.primary.withOpacity(0.26);
    canvas.drawOval(const Rect.fromLTWH(60, 61.5, 12, 7), blushPaint);
    canvas.drawOval(const Rect.fromLTWH(128, 61.5, 12, 7), blushPaint);

    final pinkStroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (protectPassword) {
      // Raised paws covering eyes
      final pawFill = Paint()..color = AppColors.primary;
      final pawStroke = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final leftPaw = RRect.fromRectAndRadius(
        const Rect.fromLTWH(52, 42, 38, 30),
        const Radius.circular(14),
      );
      final rightPaw = RRect.fromRectAndRadius(
        const Rect.fromLTWH(110, 42, 38, 30),
        const Radius.circular(14),
      );

      canvas.drawRRect(leftPaw, pawFill);
      canvas.drawRRect(leftPaw, pawStroke);
      canvas.drawRRect(rightPaw, pawFill);
      canvas.drawRRect(rightPaw, pawStroke);

      final dotPaint = Paint()..color = Colors.white.withOpacity(0.8);
      canvas.drawCircle(const Offset(65, 54), 2.5, dotPaint);
      canvas.drawCircle(const Offset(75, 52), 2.5, dotPaint);
      canvas.drawCircle(const Offset(125, 52), 2.5, dotPaint);
      canvas.drawCircle(const Offset(135, 54), 2.5, dotPaint);

      final mouth = Path()
        ..moveTo(94, 69)
        ..quadraticBezierTo(100, 73, 106, 69);
      canvas.drawPath(mouth, pinkStroke);
    } else {
      // Watching eyes
      final eyePaint = Paint()..color = AppColors.lightTextPrimary;
      canvas.drawCircle(const Offset(80, 53), 6.5, eyePaint);
      canvas.drawCircle(const Offset(120, 53), 6.5, eyePaint);

      final glintPaint = Paint()..color = Colors.white;
      canvas.drawCircle(const Offset(82.5, 50.5), 2.3, glintPaint);
      canvas.drawCircle(const Offset(122.5, 50.5), 2.3, glintPaint);

      final mouth = Path()
        ..moveTo(91, 65)
        ..quadraticBezierTo(95.5, 71, 100, 66)
        ..quadraticBezierTo(104.5, 71, 109, 65);
      canvas.drawPath(mouth, pinkStroke);

      // Resting paws on bottom edge
      final pawFill = Paint()..color = AppColors.primary;
      final pawStroke = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      const leftRest = Rect.fromLTWH(50, 84, 28, 14);
      const rightRest = Rect.fromLTWH(122, 84, 28, 14);
      canvas.drawOval(leftRest, pawFill);
      canvas.drawOval(leftRest, pawStroke);
      canvas.drawOval(rightRest, pawFill);
      canvas.drawOval(rightRest, pawStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _BiliMascotPainter oldDelegate) =>
      oldDelegate.protectPassword != protectPassword;
}
