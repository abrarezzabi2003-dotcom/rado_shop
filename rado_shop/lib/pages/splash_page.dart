import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/brand.dart';
import '../core/circle_reveal_route.dart';

const String _enterLabel = 'TAP TO ENTER';

const Color _deepGold = AppColors.deepGold;
const Color _gold = AppColors.gold;
const Color _champagne = AppColors.champagne;
const String _serif = AppFonts.serif;
const String _sans = AppFonts.sans;

/// مدة المشهد بعد تجهيز البيانات. الضغط للدخول يعمل من أول لحظة ولا ينتظرها.
const Duration _introDuration = Duration(milliseconds: 2400);

/// دورة لمعة الاسم بعد انتهاء المشهد.
const Duration _ambientDuration = Duration(seconds: 12);

const Curve _luxuryOut = Cubic(0.16, 1, 0.3, 1);

/// شاشة البداية: مينا كلاسيكية مرسومة بالكود، حلقتها وعقاربها تتحرك أثناء
/// فتح قاعدة البيانات، ثم يظهر اسم البراند.
class SplashPage extends StatefulWidget {
  /// تجهيز البيانات. الشاشة تكمل حتى لو فشل، والرئيسية تعرض زر إعادة المحاولة.
  final Future<void> Function() prepare;
  final WidgetBuilder homeBuilder;

  const SplashPage({
    super.key,
    required this.prepare,
    required this.homeBuilder,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _loader = AnimationController(vsync: this);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: _introDuration,
  );

  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: _ambientDuration,
  );

  /// عقرب الثواني: لفة كاملة في الدقيقة.
  late final AnimationController _seconds = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );

  late final Listenable _handsClock =
      Listenable.merge([_loader, _intro, _seconds]);
  late final Listenable _brandClock = Listenable.merge([_intro, _ambient]);

  bool _started = false;
  bool _leaving = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_reduceMotion && mounted) {
        _ambient.repeat();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    // نبدوا بعد أول إطار، لأن تجهيز البيانات يحدّث الواجهة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_open());
    });
  }

  Future<void> _open() async {
    final ready = widget.prepare().timeout(const Duration(seconds: 5)).then<void>(
          (_) {},
          onError: (Object error) => debugPrint('Splash prepare: $error'),
        );

    if (_reduceMotion) {
      await ready;
      if (!mounted) return;
      _loader.value = 1;
      _intro.value = 1;
      return;
    }

    // الحلقة تتقدم بهدوء وتنتظر البيانات قبل آخر جزء
    unawaited(
      _loader.animateTo(
        0.82,
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeOutCubic,
      ),
    );
    await ready;
    if (!mounted) return;
    await _loader.animateTo(
      1,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOut,
    );
    if (!mounted) return;
    unawaited(_intro.forward());
    unawaited(_seconds.repeat());
  }

  void _enter(Offset center) {
    if (_leaving) return;
    _leaving = true;
    Navigator.pushReplacement(
      context,
      CircleRevealRoute<void>(
        center: center,
        duration: Duration(milliseconds: _reduceMotion ? 0 : 1000),
        builder: widget.homeBuilder,
      ),
    );
  }

  @override
  void dispose() {
    _loader.dispose();
    _intro.dispose();
    _ambient.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final layout = _SplashLayout.of(constraints.biggest, padding);
            void enter() => _enter(layout.dialCenter);

            return Semantics(
              button: true,
              label: '${Brand.name}. ${Brand.tagline}. $_enterLabel',
              onTap: enter,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enter,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(0, -0.24),
                            radius: 1.15,
                            colors: [
                              Color(0xFFFFFEFB),
                              Color(0xFFF6F1E6),
                              Color(0xFFE9DDC4),
                            ],
                            stops: [0, 0.45, 1],
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _DialPainter(
                            loader: _loader,
                            layout: layout,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _HandsPainter(
                            clock: _handsClock,
                            loader: _loader,
                            intro: _intro,
                            seconds: _seconds,
                            layout: layout,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _BrandPainter(
                            clock: _brandClock,
                            intro: _intro,
                            ambient: _ambient,
                            layout: layout,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// توزيع العناصر حسب حجم الشاشة
// ---------------------------------------------------------------------------

class _SplashLayout {
  final Size size;
  final Offset dialCenter;
  final double radius;
  final double textCenterX;
  final double textWidth;
  final double brandY;
  final double brandSize;
  final double taglineY;
  final double enterY;

  const _SplashLayout({
    required this.size,
    required this.dialCenter,
    required this.radius,
    required this.textCenterX,
    required this.textWidth,
    required this.brandY,
    required this.brandSize,
    required this.taglineY,
    required this.enterY,
  });

  factory _SplashLayout.of(Size size, EdgeInsets padding) {
    final w = size.width;
    final h = size.height;
    final usable = math.max(1.0, h - padding.top - padding.bottom);
    final brandSize = math.min(w * 0.175, usable * 0.088);
    final brandY = padding.top + usable * 0.775;

    return _SplashLayout(
      size: size,
      dialCenter: Offset(w / 2, padding.top + usable * 0.358),
      radius: math.min(w * 0.38, usable * 0.198),
      textCenterX: w / 2,
      textWidth: w * 0.84,
      brandY: brandY,
      brandSize: brandSize,
      taglineY: brandY + brandSize * 0.80,
      enterY: padding.top + usable * 0.94,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _SplashLayout &&
      other.size == size &&
      other.dialCenter == dialCenter &&
      other.enterY == enterY;

  @override
  int get hashCode => Object.hash(size, dialCenter, enterY);
}

/// تقدم مرحلة معينة من المشهد، بين 0 و 1.
double _stage(double t, double startMs, double endMs, Curve curve) {
  final ms = t * _introDuration.inMilliseconds;
  final x = ((ms - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
  return curve.transform(x);
}

// ---------------------------------------------------------------------------
// المينا وحلقة التحميل
// ---------------------------------------------------------------------------

Offset _direction(double degrees) {
  final a = (degrees - 90) * math.pi / 180;
  return Offset(math.cos(a), math.sin(a));
}

/// كل شيء ثابت بعد التحميل: القرص والعلامات والحلقة.
class _DialPainter extends CustomPainter {
  final Animation<double> loader;
  final _SplashLayout layout;

  _DialPainter({required this.loader, required this.layout})
      : super(repaint: loader);

  @override
  void paint(Canvas canvas, Size size) {
    final r = layout.radius;
    if (size.isEmpty || r <= 0) return;

    final progress = loader.value;
    final center = layout.dialCenter;
    final appear = (progress * 5).clamp(0.0, 1.0);
    if (appear <= 0) return;

    _paintDisc(canvas, center, r, appear);
    _paintMinutes(canvas, center, r, progress, appear);
    _paintBatons(canvas, center, r, progress);
    _paintRing(canvas, center, r, progress, appear);
  }

  void _paintDisc(Canvas canvas, Offset center, double r, double appear) {
    canvas.drawCircle(
      center + Offset(r * 0.07, r * 0.2),
      r * 0.98,
      Paint()
        ..color = const Color(0xFF6B4F1C).withValues(alpha: 0.32 * appear)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.14),
    );

    canvas.saveLayer(
      Rect.fromCircle(center: center, radius: r + 1),
      Paint()..color = Color.fromRGBO(0, 0, 0, appear),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(r * 0.16, r * 0.28),
          r * 1.4,
          const [Color(0xFFFFFDF7), Color(0xFFF1E8D5), Color(0xFFDFCFAB)],
          const [0, 0.6, 1],
        ),
    );

    // وسط المينا: خطوط شعاعية محفورة وثلاث حلقات رفيعة
    final inner = r * 0.60;
    canvas.drawCircle(
      center,
      inner,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          inner,
          const [Color(0xFFFFFCF5), Color(0xFFF4ECDB), Color(0xFFE6D8BA)],
          const [0, 0.8, 1],
        ),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = const Color(0xFFC9AE74).withValues(alpha: 0.34);
    for (var i = 0; i < 72; i++) {
      final dir = _direction(i * 5);
      canvas.drawLine(center + dir * (r * 0.16), center + dir * (r * 0.59), line);
    }
    canvas.drawCircle(
      center,
      inner,
      line
        ..strokeWidth = 0.8
        ..color = _champagne,
    );
    for (var i = 1; i < 4; i++) {
      canvas.drawCircle(
        center,
        r * (0.60 + i * 0.022),
        line
          ..strokeWidth = 0.5
          ..color = const Color(0xFFC9AE74).withValues(alpha: 0.45),
      );
    }
    canvas.restore();
  }

  void _paintMinutes(
    Canvas canvas,
    Offset center,
    double r,
    double progress,
    double appear,
  ) {
    final tick = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final lit = ((progress - i / 60) * 12).clamp(0.0, 1.0);
      final dir = _direction(i * 6);
      canvas.drawLine(
        center + dir * (r + 9),
        center + dir * (r + (major ? 20 : 15)),
        tick
          ..strokeWidth = major ? 1.7 : 1
          ..color = Color.lerp(
            _champagne.withValues(alpha: 0.38 * appear),
            _gold.withValues(alpha: appear),
            lit,
          )!,
      );
    }
  }

  /// علامات الساعات: وجه فاتح ووجه غامق وظل صغير، كأنها مركبة على المينا.
  void _paintBatons(Canvas canvas, Offset center, double r, double progress) {
    for (var i = 0; i < 12; i++) {
      final show = Curves.easeOutCubic
          .transform(((progress - i / 14) * 6).clamp(0.0, 1.0));
      if (show <= 0) continue;

      final dir = _direction(i * 30);
      final side = Offset(-dir.dy, dir.dx);
      final quarter = i % 3 == 0;
      final width = quarter ? 5.0 : 3.4;
      final outer = center + dir * (r * 0.88);
      final inner = outer - dir * (r * (quarter ? 0.17 : 0.13) * show);
      final paint = Paint()..strokeWidth = width;

      const drop = Offset(2.5, 4);
      canvas.drawLine(
        inner + drop,
        outer + drop,
        paint..color = const Color(0xFF5A4016).withValues(alpha: 0.22 * show),
      );
      canvas.drawLine(
        inner,
        outer,
        paint..color = AppColors.goldReflection.withValues(alpha: show),
      );
      canvas.drawLine(
        inner + side * (width / 4),
        outer + side * (width / 4),
        paint
          ..strokeWidth = width / 2
          ..color = _deepGold.withValues(alpha: show),
      );
    }
  }

  void _paintRing(
    Canvas canvas,
    Offset center,
    double r,
    double progress,
    double appear,
  ) {
    final circle = Rect.fromCircle(center: center, radius: r);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.border.withValues(alpha: appear);
    canvas.drawCircle(center, r, stroke);
    canvas.drawCircle(
      center,
      r - 7,
      stroke
        ..strokeWidth = 0.7
        ..color = _champagne.withValues(alpha: 0.6 * appear),
    );
    canvas.drawArc(
      circle,
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          circle.topLeft,
          circle.bottomRight,
          const [
            _gold,
            AppColors.goldHighlight,
            _gold,
            _deepGold,
            _champagne,
          ],
          const [0, 0.3, 0.55, 0.8, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) => oldDelegate.layout != layout;
}

/// العقارب: تدور مع التحميل وتوقف على 10:09، والثواني تكمل تدق.
class _HandsPainter extends CustomPainter {
  final Animation<double> loader;
  final Animation<double> intro;
  final Animation<double> seconds;
  final _SplashLayout layout;

  _HandsPainter({
    required Listenable clock,
    required this.loader,
    required this.intro,
    required this.seconds,
    required this.layout,
  }) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final r = layout.radius;
    final progress = loader.value;
    final appear = (progress * 5).clamp(0.0, 1.0);
    if (size.isEmpty || r <= 0 || appear <= 0) return;

    final center = layout.dialCenter;
    final left = 1 - progress;
    _hand(canvas, center, r, 304.5 - left * 30, 0.50, 5.4, 0.14, appear);
    _hand(canvas, center, r, 54 - left * 360, 0.80, 4.2, 0.17, appear);

    // دقة كل ثانية: حركة سريعة ثم سكون
    final show = _stage(intro.value, 0, 700, Curves.easeOut);
    final elapsed = seconds.value * 60;
    final step = Curves.easeOutCubic
        .transform(((elapsed % 1) * 5).clamp(0.0, 1.0));
    final dir = _direction(204 + (elapsed.floorToDouble() + step) * 6);
    canvas.drawLine(
      center - dir * (r * 0.2),
      center + dir * (r * 0.84),
      Paint()
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..color = _deepGold.withValues(alpha: show),
    );

    canvas.drawCircle(
      center,
      5,
      Paint()
        ..shader = ui.Gradient.linear(
          center - const Offset(0, 5),
          center + const Offset(0, 5),
          [
            AppColors.goldHighlight.withValues(alpha: appear),
            _gold.withValues(alpha: appear),
          ],
        ),
    );
    canvas.drawCircle(
      center,
      1.6,
      Paint()..color = _deepGold.withValues(alpha: appear),
    );
  }

  /// عقرب مدبب بوجهين: وجه يواجه الضوء ووجه في الظل.
  void _hand(
    Canvas canvas,
    Offset center,
    double r,
    double degrees,
    double length,
    double width,
    double tail,
    double opacity,
  ) {
    final dir = _direction(degrees);
    final side = Offset(-dir.dy, dir.dx) * width;
    final tip = center + dir * (r * length);
    final end = center - dir * (r * tail);
    final middle = center + dir * (r * 0.10);
    final right = middle + side;
    final left = middle - side;

    canvas.drawPath(
      (Path()..addPolygon([tip, right, end, left], true))
          .shift(const Offset(5, 9)),
      Paint()
        ..color = const Color(0xFF4A3512).withValues(alpha: 0.26 * opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    final lit = math.cos((degrees - 300) * math.pi / 180) > 0;
    final bright = AppColors.goldReflection.withValues(alpha: opacity);
    final dark = _deepGold.withValues(alpha: opacity);
    canvas.drawPath(
      Path()..addPolygon([tip, right, end], true),
      Paint()..color = lit ? dark : bright,
    );
    canvas.drawPath(
      Path()..addPolygon([tip, left, end], true),
      Paint()..color = lit ? bright : dark,
    );
  }

  @override
  bool shouldRepaint(_HandsPainter oldDelegate) =>
      oldDelegate.layout != layout;
}

// ---------------------------------------------------------------------------
// الاسم والعبارة ودعوة الدخول
// ---------------------------------------------------------------------------

class _BrandPainter extends CustomPainter {
  final Animation<double> intro;
  final Animation<double> ambient;
  final _SplashLayout layout;

  late final List<TextPainter> _letters;
  late final List<TextPainter> _words;
  late final TextPainter _enterText;
  late final double _tracking;
  late final double _taglineTracking;

  _BrandPainter({
    required Listenable clock,
    required this.intro,
    required this.ambient,
    required this.layout,
  }) : super(repaint: clock) {
    // نجهز النص مرة واحدة، والحركة بعدها مجرد إزاحة
    var size = layout.brandSize;
    var letters = _layoutLetters(size);
    double width() =>
        letters.fold<double>(0, (sum, p) => sum + p.width) +
        size * 0.30 * (letters.length - 1);
    if (width() > layout.textWidth) {
      size *= layout.textWidth / width();
      letters = _layoutLetters(size);
    }
    _letters = letters;
    _tracking = size * 0.30;

    final small = (layout.brandSize * 0.185).clamp(11.0, 17.0);
    _taglineTracking = small * 0.42;
    _words = [
      for (final word in Brand.tagline.split(' '))
        _text(
          word,
          TextStyle(
            fontFamily: _sans,
            fontFamilyFallback: const ['sans-serif'],
            fontSize: small,
            letterSpacing: _taglineTracking,
            color: _deepGold,
          ),
        ),
    ];

    _enterText = _text(
      _enterLabel,
      TextStyle(
        fontFamily: _sans,
        fontFamilyFallback: const ['sans-serif'],
        fontSize: (layout.brandSize * 0.165).clamp(11.0, 15.0),
        letterSpacing: 3,
        color: AppColors.ink,
      ),
    );
  }

  static TextPainter _text(String value, TextStyle style) => TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  static List<TextPainter> _layoutLetters(double size) => [
        for (final char in Brand.name.characters)
          _text(
            char,
            TextStyle(
              fontFamily: _serif,
              fontFamilyFallback: const ['serif'],
              fontWeight: FontWeight.w600,
              fontSize: size,
              height: 1,
              color: _gold,
            ),
          ),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = intro.value;
    _paintBrand(canvas, t);
    _paintTagline(canvas, t);
    _paintEnter(canvas, t);
  }

  void _paintBrand(Canvas canvas, double t) {
    if (_stage(t, 200, 300, Curves.linear) <= 0) return;

    // المسافات بين الحروف تبدأ واسعة ثم تستقر
    final settle = _stage(t, 200, 1650, _luxuryOut);
    final gap = _tracking * ui.lerpDouble(1.9, 1, settle)!;
    final glyphs = _letters.fold<double>(0, (sum, p) => sum + p.width);
    final total = glyphs + gap * (_letters.length - 1);
    final height = _letters.first.height;
    final top = layout.brandY - height / 2;

    final bounds = Rect.fromLTWH(
      layout.textCenterX - total / 2 - 6,
      top - 6,
      total + 12,
      height + 12,
    );

    canvas.saveLayer(bounds, Paint());

    var x = layout.textCenterX - total / 2;
    for (var i = 0; i < _letters.length; i++) {
      final delay = 200.0 + i * 90;
      final show = _stage(t, delay, delay + 800, Curves.easeOut);
      if (show > 0) {
        final letter = _letters[i];
        if (show < 1) {
          canvas.saveLayer(
            Rect.fromLTWH(x - 6, top - 6, letter.width + 12, height + 12),
            Paint()..color = Color.fromRGBO(0, 0, 0, show),
          );
          letter.paint(canvas, Offset(x, top));
          canvas.restore();
        } else {
          letter.paint(canvas, Offset(x, top));
        }
      }
      x += _letters[i].width + gap;
    }

    // ذهبي معدني: طبقات داكنة وفاتحة، ولمعة تعبر الاسم
    final pass = _stage(t, 850, 2350, Curves.easeInOutSine);
    final shine = ambient.value > 0
        ? (ambient.value * 2.4 - 0.9).clamp(-0.4, 1.4)
        : -0.4 + pass * 1.8;
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcIn
        ..shader = ui.Gradient.linear(
          bounds.topLeft,
          bounds.bottomLeft,
          const [_gold, _champagne, _deepGold, _gold, _deepGold],
          const [0.12, 0.38, 0.54, 0.74, 0.95],
        ),
    );
    final band = Offset(bounds.left + shine * bounds.width, bounds.center.dy);
    final reach = Offset(bounds.width * 0.20, bounds.height * 0.22);
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          band - reach,
          band + reach,
          [
            AppColors.goldHighlight.withValues(alpha: 0),
            AppColors.goldHighlight.withValues(alpha: 0.9),
            AppColors.goldHighlight.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
    canvas.restore();
  }

  void _paintTagline(Canvas canvas, double t) {
    final space = _taglineTracking * 1.7;
    final total = _words.fold<double>(0, (sum, p) => sum + p.width) +
        space * (_words.length - 1) -
        _taglineTracking;
    var x = layout.textCenterX - total / 2;

    for (var i = 0; i < _words.length; i++) {
      final delay = 800.0 + i * 120;
      final show = _stage(t, delay, delay + 700, _luxuryOut);
      _fadeText(
        canvas,
        _words[i],
        Offset(x, layout.taglineY - _words[i].height / 2 + (1 - show) * 8),
        show,
      );
      x += _words[i].width + space;
    }
  }

  void _paintEnter(Canvas canvas, double t) {
    final show = _stage(t, 1250, 1950, _luxuryOut);
    if (show <= 0) return;

    final breathe = 0.86 + 0.14 * math.cos(ambient.value * 6 * math.pi);
    final left = layout.textCenterX - (_enterText.width - 3) / 2;
    _fadeText(
      canvas,
      _enterText,
      Offset(left, layout.enterY - _enterText.height / 2),
      show * breathe,
    );

    // خط ذهبي رفيع يتمدد من المنتصف
    final half = 22 * show;
    final y = layout.enterY + _enterText.height / 2 + 8;
    final a = Offset(layout.textCenterX - half, y);
    final b = Offset(layout.textCenterX + half, y);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          a,
          b,
          const [_deepGold, _champagne, _deepGold],
          const [0, 0.5, 1],
        ),
    );
  }

  void _fadeText(Canvas canvas, TextPainter text, Offset at, double opacity) {
    if (opacity <= 0) return;
    if (opacity >= 0.999) {
      text.paint(canvas, at);
      return;
    }
    canvas.saveLayer(
      (at & text.size).inflate(4),
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
    );
    text.paint(canvas, at);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandPainter oldDelegate) =>
      oldDelegate.layout != layout;
}
