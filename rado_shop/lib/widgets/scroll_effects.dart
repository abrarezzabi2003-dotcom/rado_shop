import 'package:material_ui/material_ui.dart';

/// يتابع مكان العنصر على الشاشة أثناء التمرير.
mixin _ScrollAware<T extends StatefulWidget> on State<T> {
  ScrollPosition? _position;

  /// [top] و [bottom] مكان العنصر على الشاشة.
  void onPosition(double top, double bottom, double screenHeight);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_measure);
    _position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    _position?.addListener(_measure);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    onPosition(top, top + box.size.height, MediaQuery.sizeOf(context).height);
  }

  @override
  void dispose() {
    _position?.removeListener(_measure);
    super.dispose();
  }
}

/// يشغّل حركة الظهور مرة واحدة لما يوصل العنصر للشاشة.
class Reveal extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> animation)
      builder;
  final Duration duration;

  const Reveal({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin, _ScrollAware<Reveal> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown = true;
      _controller.value = 1;
    }
  }

  @override
  void onPosition(double top, double bottom, double screenHeight) {
    if (_shown || top > screenHeight * 0.86) return;
    _shown = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// ظهور ناعم مع حركة خفيفة لفوق.
class FadeUp extends StatelessWidget {
  final Widget child;

  const FadeUp({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Reveal(
      builder: (context, animation) {
        final eased = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: eased,
          child: AnimatedBuilder(
            animation: eased,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 16 * (1 - eased.value)),
              child: child,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// صورة تتحرك داخل إطارها أبطأ من الصفحة فتعطي عمق.
class ParallaxImage extends StatefulWidget {
  final String asset;
  final double height;

  /// الجزء اللي نحافظوا عليه لو الصورة أكبر من الإطار.
  final Alignment focus;

  /// قداش الصورة أطول من الإطار، وهي مسافة الحركة.
  final double travel;

  const ParallaxImage({
    super.key,
    required this.asset,
    required this.height,
    this.focus = Alignment.center,
    this.travel = 0.18,
  });

  @override
  State<ParallaxImage> createState() => _ParallaxImageState();
}

class _ParallaxImageState extends State<ParallaxImage>
    with _ScrollAware<ParallaxImage> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0.5);

  @override
  void onPosition(double top, double bottom, double screenHeight) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final travel = screenHeight + widget.height;
    _progress.value = ((screenHeight - top) / travel).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageHeight = widget.height * (1 + widget.travel);

    return ClipRect(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ValueListenableBuilder<double>(
          valueListenable: _progress,
          builder: (context, value, child) => OverflowBox(
            alignment: Alignment(0, -1 + 2 * value),
            minHeight: imageHeight,
            maxHeight: imageHeight,
            child: child,
          ),
          child: Image.asset(
            widget.asset,
            width: double.infinity,
            height: imageHeight,
            fit: BoxFit.cover,
            alignment: widget.focus,
          ),
        ),
      ),
    );
  }
}
