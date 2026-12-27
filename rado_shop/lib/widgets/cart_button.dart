import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import 'watch_image.dart';

/// أيقونة السلة وفوقها عدد الساعات من قاعدة البيانات.
class CartButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CartButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final count = ShopScope.of(context).cartCount;

    return IconButton(
      tooltip: count == 0 ? 'Cart' : 'Cart, $count items',
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(CupertinoIcons.cart),
          Positioned(
            right: -7,
            top: -7,
            child: AnimatedScale(
              scale: count == 0 ? 0 : 1,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontFamily: AppFonts.sans,
                    fontWeight: FontWeight.w500,
                    fontSize: 11.5,
                    height: 1.1,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// تضيف الساعة للسلة في قاعدة البيانات، ثم تطير صورتها من [from] إلى [cart].
Future<bool> addToCart({
  required BuildContext context,
  required Watch watch,
  required GlobalKey from,
  required GlobalKey cart,
}) async {
  final store = ShopScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final overlay = Overlay.of(context);
  final animate = !MediaQuery.disableAnimationsOf(context);

  final added = await store.addToCart(watch);
  if (!added) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not add the watch. Try again.')),
    );
    return false;
  }

  final start = _centerOf(from);
  final end = _centerOf(cart);
  if (!animate || start == null || end == null || !overlay.mounted) {
    return true;
  }

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _FlyingWatch(
      image: watch.image,
      start: start,
      end: end,
      onDone: () => entry
        ..remove()
        ..dispose(),
    ),
  );
  overlay.insert(entry);
  return true;
}

/// لأي بطاقة فيها زر إضافة: تمنع الضغط المكرر وتبدل نص الزر.
/// حط [watchKey] على صورة الساعة حتى تطير من مكانها.
mixin CartAdder<T extends StatefulWidget> on State<T> {
  final GlobalKey watchKey = GlobalKey();
  Timer? _timer;
  bool _saving = false;
  bool justAdded = false;

  String cartLabel(Watch watch) {
    if (justAdded) return 'Added';
    return ShopScope.of(context).isInCart(watch) ? 'Add another' : 'Add to cart';
  }

  Future<void> addWatch(Watch watch, GlobalKey cart) async {
    if (_saving) return;
    _saving = true;
    final added = await addToCart(
      context: context,
      watch: watch,
      from: watchKey,
      cart: cart,
    );
    _saving = false;
    if (!added || !mounted) return;
    setState(() => justAdded = true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => justAdded = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

Offset? _centerOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(box.size.center(Offset.zero));
}

class _FlyingWatch extends StatelessWidget {
  final String image;
  final Offset start;
  final Offset end;
  final VoidCallback onDone;

  const _FlyingWatch({
    required this.image,
    required this.start,
    required this.end,
    required this.onDone,
  });

  static const double _size = 84;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 850),
      onEnd: onDone,
      builder: (context, t, child) {
        final eased = Curves.easeInOutCubic.transform(t);
        final position = Offset.lerp(start, end, eased)! -
            Offset(0, math.sin(eased * math.pi) * 46);
        return Positioned(
          left: position.dx - _size / 2,
          top: position.dy - _size / 2,
          child: IgnorePointer(
            child: Opacity(
              opacity: t > 0.88 ? (1 - t) / 0.12 : 1,
              child: Transform.scale(
                scale: ui.lerpDouble(1.1, 0.22, eased),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Container(
        width: _size,
        height: _size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
          border: Border.all(color: AppColors.champagne),
        ),
        child: OverflowBox(
          maxWidth: 118,
          maxHeight: 177,
          child: WatchImage(image, width: 118, cacheWidth: 354),
        ),
      ),
    );
  }
}
