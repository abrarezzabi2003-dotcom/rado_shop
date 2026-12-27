import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// نصف مينا طالعة من ورا الخانات في صفحات الدخول والتسجيل. ثابتة.
class DialHeader extends StatelessWidget {
  const DialHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        height: 196,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomCenter,
              radius: 1.1,
              colors: [
                Color(0xFFFFFDF8),
                Color(0xFFF4EBDA),
                Color(0xFFDFCDA8),
              ],
              stops: [0, 0.55, 1],
            ),
          ),
          child: ClipRect(
            child: CustomPaint(
              painter: ClassicDialPainter(
                radius: 142,
                center: Alignment.bottomCenter,
                raised: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// مينا كلاسيكية على 10:09، نفس رسمة شاشة البداية.
class ClassicDialPainter extends CustomPainter {
  final double radius;
  final Alignment center;

  /// إزاحة بالبكسل عن [center].
  final Offset shift;

  /// ظل ناعم تحت المينا.
  final bool raised;
  final bool seconds;

  const ClassicDialPainter({
    required this.radius,
    required this.center,
    this.shift = Offset.zero,
    this.raised = false,
    this.seconds = false,
  });

  static const Color _groove = Color(0xFFC9AE74);

  static Offset _direction(double degrees) {
    final a = (degrees - 90) * math.pi / 180;
    return Offset(math.cos(a), math.sin(a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius;
    final c = center.alongSize(size) + shift;

    if (raised) {
      canvas.drawCircle(
        c + const Offset(3, 8),
        r,
        Paint()
          ..color = const Color(0x4D6B4F1C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          r,
          const [Color(0xFFFFFDF8), Color(0xFFF6EFDF), Color(0xFFE6D8BA)],
          const [0, 0.7, 1],
        ),
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = _groove.withValues(alpha: 0.4);
    for (var a = 0; a < 360; a += 4) {
      final dir = _direction(a.toDouble());
      canvas.drawLine(c + dir * (r * 0.14), c + dir * (r * 0.56), line);
    }
    canvas.drawCircle(
      c,
      r * 0.57,
      line
        ..strokeWidth = 0.8
        ..color = AppColors.champagne,
    );
    canvas.drawCircle(c, r - 6, line..strokeWidth = 0.6);
    canvas.drawCircle(
      c,
      r,
      line
        ..strokeWidth = 2.5
        ..color = AppColors.gold,
    );

    line.strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final dir = _direction(i * 6);
      canvas.drawLine(
        c + dir * (r + 8),
        c + dir * (r + (major ? 19 : 14)),
        line..strokeWidth = major ? 1.7 : 1,
      );
    }

    // علامات الساعات بوجهين: فاتح وغامق
    for (var i = 0; i < 12; i++) {
      final dir = _direction(i * 30);
      final side = Offset(-dir.dy, dir.dx);
      final quarter = i % 3 == 0;
      final width = quarter ? 5.0 : 3.6;
      final inner = c + dir * (r * (quarter ? 0.72 : 0.76));
      final outer = c + dir * (r * 0.89);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..strokeWidth = width
          ..color = AppColors.goldReflection,
      );
      canvas.drawLine(
        inner + side * (width / 4),
        outer + side * (width / 4),
        Paint()
          ..strokeWidth = width / 2
          ..color = AppColors.deepGold,
      );
    }

    _hand(canvas, c, 304.5, 0.52, 5);
    _hand(canvas, c, 54, 0.80, 4);
    if (seconds) {
      final dir = _direction(204);
      canvas.drawLine(
        c - dir * (r * 0.2),
        c + dir * (r * 0.82),
        Paint()
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round
          ..color = AppColors.deepGold,
      );
    }
    canvas.drawCircle(c, 5, Paint()..color = AppColors.gold);
  }

  void _hand(
    Canvas canvas,
    Offset c,
    double degrees,
    double length,
    double width,
  ) {
    final dir = _direction(degrees);
    final side = Offset(-dir.dy, dir.dx) * width;
    final tip = c + dir * (radius * length);
    final tail = c - dir * (radius * 0.12);
    final middle = c + dir * (radius * 0.1);
    canvas.drawPath(
      Path()..addPolygon([tip, middle + side, tail], true),
      Paint()..color = AppColors.deepGold,
    );
    canvas.drawPath(
      Path()..addPolygon([tip, middle - side, tail], true),
      Paint()..color = AppColors.goldReflection,
    );
  }

  @override
  bool shouldRepaint(ClassicDialPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.center != center ||
      oldDelegate.shift != shift ||
      oldDelegate.raised != raised ||
      oldDelegate.seconds != seconds;
}
