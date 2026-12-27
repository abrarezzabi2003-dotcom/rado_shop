import 'package:material_ui/material_ui.dart';

/// انتقال تنفتح فيه الصفحة الجديدة كدائرة من نقطة معينة.
class CircleRevealRoute<T> extends PageRouteBuilder<T> {
  CircleRevealRoute({
    required Offset center,
    required Duration duration,
    required WidgetBuilder builder,
  }) : super(
          transitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) => ClipPath(
            clipper: _CircleClipper(
              center: center,
              progress: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOutCubic,
              ),
            ),
            child: child,
          ),
        );
}

class _CircleClipper extends CustomClipper<Path> {
  final Offset center;
  final Animation<double> progress;

  _CircleClipper({required this.center, required this.progress})
      : super(reclip: progress);

  @override
  Path getClip(Size size) {
    if (progress.value >= 1) return Path()..addRect(Offset.zero & size);
    final reach = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - center).distance).reduce(
          (a, b) => a > b ? a : b,
        );
    return Path()
      ..addOval(
        Rect.fromCircle(center: center, radius: reach * progress.value),
      );
  }

  @override
  bool shouldReclip(_CircleClipper oldClipper) =>
      oldClipper.center != center || oldClipper.progress != progress;
}
