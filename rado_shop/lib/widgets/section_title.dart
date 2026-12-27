import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import 'scroll_effects.dart';

/// عنوان كلاسيكي في المنتصف وتحته خط ذهبي مزدوج.
class SectionTitle extends StatelessWidget {
  final List<String> lines;
  final Color color;
  final double fontSize;

  const SectionTitle(
    this.lines, {
    super.key,
    this.color = AppColors.ink,
    this.fontSize = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: lines.join(' '),
      excludeSemantics: true,
      child: Reveal(
        duration: const Duration(milliseconds: 1200),
        builder: (context, animation) => Column(
          children: [
            for (var i = 0; i < lines.length; i++)
              _Line(
                text: lines[i],
                color: color,
                fontSize: fontSize,
                animation: CurvedAnimation(
                  parent: animation,
                  curve: Interval(
                    0.10 * i,
                    0.80 + 0.10 * i,
                    curve: Curves.easeOutQuart,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            GoldRule(
              animation: CurvedAnimation(
                parent: animation,
                curve: const Interval(0.4, 1, curve: Curves.easeOutCubic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String text;
  final Color color;
  final double fontSize;
  final Animation<double> animation;

  const _Line({
    required this.text,
    required this.color,
    required this.fontSize,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => FractionalTranslation(
          translation: Offset(0, 1.05 * (1 - animation.value)),
          child: child,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppFonts.serif,
              fontWeight: FontWeight.w500,
              fontSize: fontSize,
              height: 1.2,
              leadingDistribution: TextLeadingDistribution.even,
              letterSpacing: -0.4,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class GoldRule extends StatelessWidget {
  final Animation<double> animation;

  const GoldRule({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Container(
        width: 54 * animation.value,
        height: 4,
        decoration: const BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: AppColors.gold),
          ),
        ),
      ),
    );
  }
}

/// نص بتدرج ذهبي معدني.
class GoldText extends StatelessWidget {
  final String text;
  final TextStyle style;

  /// أربع درجات من فوق لتحت.
  final List<Color> colors;

  const GoldText(
    this.text, {
    super.key,
    required this.style,
    this.colors = const [
      AppColors.goldHighlight,
      AppColors.champagne,
      AppColors.gold,
      AppColors.goldReflection,
    ],
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: const [0.18, 0.45, 0.62, 0.84],
      ).createShader(bounds),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        textScaler: TextScaler.noScaling,
        style: style.copyWith(color: Colors.white),
      ),
    );
  }
}

/// يحدد عرض المحتوى على الشاشات الكبيرة ويضيف الهامش الجانبي.
class SectionBody extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets padding;

  const SectionBody({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.fromLTRB(24, 72, 24, 76),
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: child,
        ),
      ),
    );
    return color == null ? body : ColoredBox(color: color!, child: body);
  }
}
