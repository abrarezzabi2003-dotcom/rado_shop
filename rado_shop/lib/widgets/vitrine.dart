import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// بطاقة بيضاء مرفوعة بثلاث طبقات ظل. [front] من 0 (بعيدة) إلى 1 (قريبة).
class Mat extends StatelessWidget {
  final Widget child;
  final double padding;
  final double front;

  const Mat({
    super.key,
    required this.child,
    this.padding = 9,
    this.front = 1,
  });

  @override
  Widget build(BuildContext context) {
    double mix(double a, double b) => a + (b - a) * front;
    BoxShadow layer(double alpha, double y, double blur, double spread) =>
        BoxShadow(
          color: const Color(0xFF3A2A10).withValues(alpha: alpha),
          offset: Offset(0, y),
          blurRadius: blur,
          spreadRadius: spread,
        );

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          layer(0.12, 1, 2, 0),
          layer(mix(0.12, 0.22), mix(7, 16), mix(14, 30), -10),
          layer(mix(0.14, 0.32), mix(14, 44), mix(26, 70), -20),
        ],
      ),
      child: child,
    );
  }
}

/// تجويف داخل البطاقة: ضوء في الوسط، ظل داخلي من فوق، وخط ذهبي.
class Recess extends StatelessWidget {
  final Widget? child;
  final bool border;

  /// عمق الظل الداخلي. أكبر من 1 لخانات علبة الساعات.
  final double depth;

  const Recess({
    super.key,
    this.child,
    this.border = true,
    this.depth = 1,
  });

  @override
  Widget build(BuildContext context) =>
      CustomPaint(
        painter: _RecessPainter(border: border, depth: depth),
        child: child,
      );
}

class _RecessPainter extends CustomPainter {
  final bool border;
  final double depth;

  const _RecessPainter({required this.border, required this.depth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.2),
          radius: 0.85,
          colors: [Color(0xFFFFFDF8), Color(0xFFF4EBDA), Color(0xFFE2D1AF)],
          stops: [0, 0.52, 1],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRect(rect);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(40))
        ..addRect(rect.translate(0, 5 * depth).inflate(2)),
      Paint()
        ..color = const Color(0xFF5A4016).withValues(alpha: 0.3 * depth)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * depth),
    );
    canvas.restore();
    if (!border) return;

    canvas.drawRect(
      rect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.champagne,
    );
  }

  @override
  bool shouldRepaint(_RecessPainter oldDelegate) =>
      oldDelegate.border != border || oldDelegate.depth != depth;
}

/// إطار صورة بخط ذهبي رفيع وهامش عاجي.
class GoldFrame extends StatelessWidget {
  final Widget child;

  const GoldFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.gold),
        boxShadow: const [
          BoxShadow(
            color: Color(0x553A2A10),
            offset: Offset(0, 18),
            blurRadius: 34,
            spreadRadius: -14,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// حلقة دقائق ذهبية خفيفة على سطح اللوحة خلف الساعة.
class MinuteRingPainter extends CustomPainter {
  final Animation<double> progress;

  /// مكان المركز من الارتفاع، ونصف القطر من العرض.
  final double centerY;
  final double radius;

  MinuteRingPainter(
    this.progress, {
    this.centerY = 0.465,
    this.radius = 0.402,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final center = Offset(size.width / 2, size.height * centerY);
    final r = size.width * radius;
    final paint = Paint()..style = PaintingStyle.stroke;

    canvas.drawCircle(
      center,
      r,
      paint
        ..strokeWidth = 0.8
        ..color = AppColors.gold.withValues(alpha: 0.5 * t),
    );
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final show = ((t - i / 60) * 8).clamp(0.0, 1.0);
      final angle = -math.pi / 2 + i * math.pi / 30;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (r * 1.06),
        center + dir * (r * (major ? 1.15 : 1.11)),
        paint
          ..strokeWidth = major ? 1.4 : 0.8
          ..color = AppColors.gold.withValues(alpha: 0.75 * show),
      );
    }
  }

  @override
  bool shouldRepaint(MinuteRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.centerY != centerY ||
      oldDelegate.radius != radius;
}
