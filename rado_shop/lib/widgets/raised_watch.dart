import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/watch.dart';
import 'watch_image.dart';

/// ساعة مرفوعة عن السطح بظل منفصل. ثابتة، وتتحرك مرة واحدة فقط لما
/// تظهر.
class RaisedWatch extends StatelessWidget {
  final Watch watch;

  /// الارتفاع دائماً مرة ونصف العرض.
  final double width;

  /// بعد الظل: أصغر للبطاقات الصغيرة.
  final double strength;

  /// 0 ملاصقة للسطح و 1 مرفوعة بالكامل.
  final Animation<double> lift;

  /// المسافة اللي تطلعها الساعة وقت الظهور.
  final double rise;

  const RaisedWatch({
    super.key,
    required this.watch,
    required this.width,
    this.strength = 1,
    this.lift = kAlwaysCompleteAnimation,
    this.rise = 22,
  });

  @override
  Widget build(BuildContext context) {
    final height = width * 1.5;
    // نفكوا الصورة بحجم العرض فقط، توفير كبير في الذاكرة
    final pixels =
        (width * MediaQuery.devicePixelRatioOf(context)).ceil().clamp(1, 1000);

    final image = WatchImage(
      watch.image,
      width: width,
      height: height,
      cacheWidth: pixels,
      label: '${watch.name}, ${watch.details}',
    );
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: lift,
          child: image,
          builder: (context, child) {
            final up = lift.value;
            final settle = rise * (1 - up);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // ملف الظل أوسع من الساعة حتى لا تنقطع حوافه الناعمة
                Positioned(
                  left: -width * 0.2 + (9 + up * 7) * strength,
                  top: -height * 0.13333 + (14 + up * 18) * strength + settle,
                  width: width * 1.4,
                  height: height * 1.26667,
                  child: _shadow(up),
                ),
                Positioned(left: 0, top: settle - 6, child: child!),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _shadow(double up) {
    final file = watch.shadow;
    if (file != null) {
      return Image.asset(
        file,
        fit: BoxFit.fill,
        excludeFromSemantics: true,
        opacity: AlwaysStoppedAnimation<double>((up * 0.92).clamp(0.0, 1.0)),
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    }
    // صورة ضافها الأدمن: نرسموا ظلها من شكلها
    return FractionallySizedBox(
      widthFactor: 1 / 1.4,
      heightFactor: 1 / 1.26667,
      child: Opacity(
        opacity: (up * 0.34).clamp(0.0, 1.0),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0xFF3A2A10),
              BlendMode.srcIn,
            ),
            child: WatchImage(watch.image, cacheWidth: 200),
          ),
        ),
      ),
    );
  }
}
