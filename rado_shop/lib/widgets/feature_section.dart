import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import 'cart_button.dart';
import 'luxury_button.dart';
import 'raised_watch.dart';
import 'scroll_effects.dart';
import 'section_title.dart';
import 'shop_status_view.dart';
import 'vitrine.dart';

/// الساعة المميزة: بطاقة مرفوعة تركب على الفيديو، والساعة بارزة قدامها.
class FeatureSection extends StatelessWidget {
  final GlobalKey cartKey;

  const FeatureSection({super.key, required this.cartKey});

  /// قداش تطلع البطاقة فوق الفيديو.
  static const double _overlap = 66;

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final watch = store.featured;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, -26),
            blurRadius: 50,
            spreadRadius: -10,
          ),
        ],
      ),
      child: watch == null
          ? SizedBox(height: 420, child: ShopStatusView(store: store))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Transform.translate(
                    offset: const Offset(0, -_overlap),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: _FeatureCard(
                        watch: watch,
                        cartKey: cartKey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final Watch watch;
  final GlobalKey cartKey;

  const _FeatureCard({required this.watch, required this.cartKey});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> with CartAdder {
  @override
  Widget build(BuildContext context) {
    return Reveal(
      duration: const Duration(milliseconds: 1400),
      builder: (context, animation) {
        final rise = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
        );
        return AnimatedBuilder(
          animation: rise,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, 44 * (1 - rise.value)),
            child: child,
          ),
          child: Mat(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [_vitrine(rise), _label(animation)],
            ),
          ),
        );
      },
    );
  }

  Widget _vitrine(Animation<double> rise) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final watchWidth = width * 0.926;

        return SizedBox(
          height: width * 1.247,
          child: Recess(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: MinuteRingPainter(rise)),
                ),
                Positioned(
                  left: (width - watchWidth) / 2,
                  top: -width * 0.123,
                  child: RaisedWatch(
                    key: watchKey,
                    watch: widget.watch,
                    width: watchWidth,
                    strength: 1.25,
                    lift: rise,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _label(Animation<double> animation) {
    final watch = widget.watch;
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: fade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 34, 14, 14),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                watch.name,
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: AppFonts.serif,
                  fontWeight: FontWeight.w500,
                  fontSize: 43,
                  height: 1.05,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 14),
            GoldRule(animation: fade),
            const SizedBox(height: 12),
            Text(
              watch.details,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: AppColors.ink.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 22),
            LuxuryButton(
              label: cartLabel(watch),
              icon: justAdded ? CupertinoIcons.check_mark : CupertinoIcons.cart,
              trailing: watch.priceLabel,
              onPressed: () => addWatch(watch, widget.cartKey),
            ),
          ],
        ),
      ),
    );
  }
}
