import 'package:material_ui/material_ui.dart';

/// انتقال هادي بين الصفحات، تتحرك فوقه صورة القسم.
class FadePageRoute<T> extends PageRouteBuilder<T> {
  FadePageRoute({required WidgetBuilder builder, bool animate = true})
      : super(
          transitionDuration: Duration(milliseconds: animate ? 800 : 0),
          reverseTransitionDuration:
              Duration(milliseconds: animate ? 520 : 0),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) =>
                  FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.15, 0.7, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
}
