import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 用逻辑坐标绘制离线封面，列表与播放器共用，放大时保持清晰。
class CoverArt extends StatelessWidget {
  const CoverArt(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    if (name == 'sunset' || name == 'tokyo' || name == 'snow') {
      return CustomPaint(painter: _Skyline(name));
    }
    final (background, ink, icon, title) = switch (name) {
      'audio' => (0xFF363781, 0xFFB5CEFF, Icons.headphones_rounded, ''),
      'flutter' => (0xFFB5E7FF, 0xFF08345F, null, 'Flutter'),
      'player' => (
          0xFF382469,
          0xFFFFACC9,
          Icons.play_arrow_rounded,
          'MediaKit'
        ),
      'isolate' => (0xFF123D46, 0xFF87F6CC, Icons.hub_outlined, 'Isolate'),
      'bug' => (0xFFFFCF6C, 0xFF542A28, Icons.bug_report_rounded, 'Bug!'),
      'desk' => (0xFFB9D4EE, 0xFF293E65, Icons.desktop_mac_outlined, 'Vol. 8'),
      _ => (0xFFDBF2B6, 0xFF1B483D, Icons.data_object, 'OpenAPI'),
    };
    final color = Color(ink);
    return ExcludeSemantics(
      child: ColoredBox(
        color: Color(background),
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 320,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: -30,
                  top: -52,
                  child: Transform.rotate(
                    angle: -0.28,
                    child: Column(
                      children: List.generate(
                        16,
                        (i) => Container(
                          width: 180,
                          height: 6,
                          margin: const EdgeInsets.only(bottom: 10),
                          color: color.withOpacity(0.11),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 24,
                  top: 17,
                  child: Transform.rotate(
                    angle: name == 'flutter' ? 0 : -0.17,
                    child: icon == null
                        ? const FlutterLogo(size: 122)
                        : Icon(icon, color: color, size: 125),
                  ),
                ),
                if (title.isNotEmpty)
                  Positioned(
                    left: 18,
                    width: 150,
                    bottom: 55,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: title.length > 6 ? 37 : 43,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.6,
                          color: color,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 天空、远山、楼群与电线分层绘制，固定随机种子避免滚动时图案变化。
class _Skyline extends CustomPainter {
  const _Skyline(this.name);
  final String name;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final night = name == 'tokyo';
    final snow = name == 'snow';
    final random = math.Random(72);
    final paint = Paint();
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    final sky = night
        ? const [Color(0xFF101343), Color(0xFF5E54AC), Color(0xFFFF63AC)]
        : snow
            ? const [Color(0xFF3059A1), Color(0xFF99E1EF), Color(0xFFFFF2D8)]
            : const [Color(0xFF5854A1), Color(0xFFFF8B99), Color(0xFFFFD493)];
    canvas.drawRect(
      rect,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
          stops: const [0, 0.48, 0.78],
        ).createShader(rect),
    );
    paint.shader = null;
    final sun = Offset(w * (snow ? 0.28 : 0.73), h * 0.41);
    final radius = h * (night ? 0.135 : 0.20);
    for (final scale in [1.55, 1.24, 1.1, 1.0]) {
      canvas.drawCircle(
        sun,
        radius * scale,
        paint
          ..color =
              scale == 1 ? const Color(0xFFFFF2D1) : const Color(0x19FFF0CD),
      );
    }
    for (var i = 0; i < 55; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h * 0.59),
        random.nextDouble() * h * 0.005,
        paint..color = Colors.white70,
      );
    }
    if (!night) {
      for (var i = 0; i < 28; i++) {
        final x = random.nextDouble() * w;
        final y = (0.16 + random.nextDouble() * 0.44) * h;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: random.nextDouble() * w * 0.24,
            height: h * 0.012,
          ),
          paint..color = const Color(0x50FFF0DD),
        );
      }
    }
    for (var layer = 0; layer < 3; layer++) {
      final ridge = Path()..moveTo(0, h);
      for (var i = 0; i <= 60; i++) {
        final y = 0.60 +
            layer * 0.085 +
            math.sin(i * 0.15 + layer) * 0.076 -
            random.nextDouble() * 0.06;
        ridge.lineTo(w * i / 60, h * y);
      }
      ridge.lineTo(w, h);
      canvas.drawPath(
        ridge,
        paint
          ..color = Color(snow ? 0xFF315685 : 0xFF383268)
              .withOpacity(0.24 + 0.21 * layer),
      );
    }
    if (snow) return;

    for (var layer = 0; layer < 2; layer++) {
      for (double x = 0; x < w;) {
        final width = h * (0.035 + 0.085 * random.nextDouble());
        final top = h *
            (0.77 + 0.13 * layer - random.nextDouble() * (night ? 0.45 : 0.25));
        final ink =
            layer == 0 ? const Color(0xFF564578) : const Color(0xFF232448);
        canvas.drawRect(
          Rect.fromLTRB(x, top, x + width + 1, h),
          paint..color = ink,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            x + width * 0.16,
            top - h * 0.025,
            width * 0.45,
            h * 0.03,
          ),
          paint,
        );
        for (double y = top + h * 0.02; y < h; y += h * 0.044) {
          if (random.nextBool()) continue;
          paint.color = night && random.nextBool()
              ? const Color(0xFF56DDEC)
              : const Color(0xFFFFB59E);
          canvas.drawRect(
            Rect.fromLTWH(x + width * 0.15, y, width * 0.42, h * 0.01),
            paint,
          );
        }
        x += width;
      }
    }
    // 前景电线杆和悬线
    final pole = w * 0.89;
    paint
      ..color = const Color(0xFF1E1B40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.017;
    canvas.drawLine(Offset(pole, h * 0.18), Offset(pole, h), paint);
    for (final y in [0.21, 0.31]) {
      paint.strokeWidth = h * 0.012;
      canvas.drawLine(
        Offset(pole - h * 0.085, h * y),
        Offset(pole + h * 0.085, h * y),
        paint,
      );
      for (final dx in [-0.067, 0.057]) {
        final x = pole + h * dx;
        paint.strokeWidth = h * 0.004;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.22, -h * 0.08)
            ..quadraticBezierTo(w * 0.63, h * (y + 0.19 + dx), x, h * y)
            ..lineTo(w, h * (y - 0.1 + dx)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Skyline oldDelegate) => oldDelegate.name != name;
}
