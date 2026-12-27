import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../core/app_theme.dart';

/// فيديو الواجهة. الصفحة تتحرك فوقه أسرع منه فيعطي إحساس العمق.
class FilmHero extends StatefulWidget {
  final double height;
  final ScrollController scroll;
  final VoidCallback onDiscover;

  const FilmHero({
    super.key,
    required this.height,
    required this.scroll,
    required this.onDiscover,
  });

  @override
  State<FilmHero> createState() => _FilmHeroState();
}

class _FilmHeroState extends State<FilmHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  final VideoPlayerController _film = VideoPlayerController.asset(
    'assets/videos/hero.mp4',
    // لا نوقف موسيقى الزبون لو كان يسمع شيئاً
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );

  bool _started = false;
  bool _reduceMotion = false;
  bool _filmReady = false;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_updatePlayback);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1;
      return;
    }
    unawaited(_intro.forward());
    unawaited(_openFilm());
  }

  Future<void> _openFilm() async {
    try {
      await _film.initialize();
      if (!mounted) return;
      await _film.setVolume(0);
      await _film.setLooping(true);
      if (!mounted) return;
      setState(() => _filmReady = true);
      _updatePlayback();
    } catch (error) {
      // تقعد الصورة الثابتة مكان الفيديو
      debugPrint('Hero film failed: $error');
    }
  }

  /// نوقف الفيديو لما يخرج من الشاشة حتى لا نستهلك البطارية.
  void _updatePlayback() {
    if (!mounted || !_filmReady) return;
    final offset = widget.scroll.hasClients ? widget.scroll.offset : 0.0;
    final visible = offset < widget.height;
    if (visible && !_film.value.isPlaying) {
      unawaited(_film.play());
    } else if (!visible && _film.value.isPlaying) {
      unawaited(_film.pause());
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_updatePlayback);
    _intro.dispose();
    unawaited(_film.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: widget.scroll,
          builder: (context, _) {
            final offset = widget.scroll.hasClients
                ? math.max(0.0, widget.scroll.offset)
                : 0.0;
            return Stack(
              fit: StackFit.expand,
              children: [
                Transform.translate(
                  offset: Offset(0, offset * 0.42),
                  child: _picture(),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xAA111111),
                        Color(0x00111111),
                        Color(0x00111111),
                        Color(0xCC111111),
                        AppColors.ink,
                      ],
                      stops: [0, 0.22, 0.46, 0.78, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 34 - offset * 0.22,
                  child: Opacity(
                    opacity:
                        (1 - offset / (widget.height * 0.55)).clamp(0.0, 1.0),
                    child: _title(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _picture() {
    final size = _film.value.size;
    return Stack(
      fit: StackFit.expand,
      children: [
        // أول لقطة من الفيديو: تمنع ظهور شاشة سوداء أثناء التجهيز
        Image.asset(
          'assets/images/hero_poster.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0.08, -0.2),
          excludeFromSemantics: true,
        ),
        if (_filmReady)
          FittedBox(
            fit: BoxFit.cover,
            alignment: const Alignment(0.08, -0.2),
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: VideoPlayer(_film),
            ),
          ),
      ],
    );
  }

  Widget _title() {
    Widget line(String text, double start) => ClipRect(
          child: AnimatedBuilder(
            animation: _intro,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(0, 1.05 * (1 - _at(start, 0.40))),
              child: child,
            ),
            child: Text(
              text,
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontFamily: AppFonts.serif,
                fontWeight: FontWeight.w500,
                fontSize: 64,
                height: 1.05,
                leadingDistribution: TextLeadingDistribution.even,
                letterSpacing: -0.6,
                color: AppColors.background,
              ),
            ),
          ),
        );

    Widget fade(double start, Widget child) => AnimatedBuilder(
          animation: _intro,
          builder: (context, child) {
            final show = _at(start, 0.28);
            return Opacity(
              opacity: show,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - show)),
                child: child,
              ),
            );
          },
          child: child,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          label: 'Captain Cook',
          excludeSemantics: true,
          child: Column(
            children: [line('Captain', 0.34), line('Cook', 0.39)],
          ),
        ),
        const SizedBox(height: 12),
        fade(
          0.54,
          const Text(
            'High-tech ceramic. Open to the movement.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Color(0xD9F8F7F3)),
          ),
        ),
        const SizedBox(height: 22),
        fade(0.61, GoldButton('Discover the collection', widget.onDiscover)),
      ],
    );
  }

  double _at(double start, double length) => Curves.easeOutQuart.transform(
        ((_intro.value - start) / length).clamp(0.0, 1.0),
      );
}

/// زر ذهبي معدني.
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const GoldButton(this.label, this.onPressed, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gold,
              AppColors.champagne,
              AppColors.goldHighlight,
              AppColors.champagne,
              AppColors.gold,
            ],
            stops: [0, 0.28, 0.5, 0.72, 1],
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
                letterSpacing: 0.6,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
