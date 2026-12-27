import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/brand.dart';
import '../data/order.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/cart_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/raised_watch.dart';
import '../widgets/scroll_effects.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/shop_status_view.dart';
import '../widgets/vitrine.dart';
import 'app_navigation.dart';

/// المفضلة: علبة ساعات ينفتح غطاها، وكل ساعة في خانتها.
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final GlobalKey _cartKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final watches = store.favorites;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ShopAppBar(cartKey: _cartKey),
      bottomNavigationBar: AppBottomBar(
        current: 2,
        onSelect: (index) {
          if (index != 2) AppNavigation.openTab(context, index);
        },
      ),
      body: SingleChildScrollView(
        child: PageBody(
          padding: const EdgeInsets.only(top: 40, bottom: 72),
          child: Column(
            children: [
              const SectionTitle(['Favorites']),
              const SizedBox(height: 12),
              Text(
                watches.isEmpty
                    ? 'Tap the heart on a watch to keep it here'
                    : watchCountLabel(watches.length),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.ink.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 30),
              if (store.status == ShopStatus.ready)
                _WatchBox(watches: watches, cartKey: _cartKey)
              else
                SizedBox(height: 260, child: ShopStatusView(store: store)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatchBox extends StatelessWidget {
  final List<Watch> watches;
  final GlobalKey cartKey;

  const _WatchBox({required this.watches, required this.cartKey});

  static const double _gap = 11;

  @override
  Widget build(BuildContext context) {
    // دايماً فيه خانة فاضية، والعدد زوجي وأقله أربعة
    final slots = math.max(4, (watches.length + 2) ~/ 2 * 2);

    return Reveal(
      duration: const Duration(milliseconds: 1300),
      builder: (context, animation) => Column(
        children: [
          _Lid(
            animation: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.1, 1, curve: Curves.easeOutQuart),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(_gap),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEFE4CB), Color(0xFFDCC99E)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x663A2A10),
                  offset: Offset(0, 24),
                  blurRadius: 40,
                  spreadRadius: -14,
                ),
                BoxShadow(
                  color: Color(0x593A2A10),
                  offset: Offset(0, 50),
                  blurRadius: 70,
                  spreadRadius: -26,
                ),
              ],
            ),
            child: Column(
              children: [
                for (var row = 0; row < slots; row += 2) ...[
                  if (row > 0) const SizedBox(height: _gap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _slot(context, row)),
                      const SizedBox(width: _gap),
                      Expanded(child: _slot(context, row + 1)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _slot(BuildContext context, int index) {
    if (index >= watches.length) {
      return _EmptySlot(onTap: () => AppNavigation.openTab(context, 1));
    }
    final watch = watches[index];
    return _WatchSlot(key: ValueKey(watch.id), watch: watch, cartKey: cartKey);
  }
}

/// غطاء العلبة ينفتح مرة واحدة لما تتفتح الصفحة.
class _Lid extends StatelessWidget {
  final Animation<double> animation;

  const _Lid({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 1 / 900)
          ..rotateX(-88 * math.pi / 180 * (1 - animation.value)),
        child: child,
      ),
      child: Container(
        height: 92,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE4CB),
          border: Border.all(color: AppColors.gold),
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.5),
            ),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFBDA474),
                Color(0xFFE4D5B2),
                Color(0xFFD9C598),
              ],
              stops: [0, 0.62, 1],
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.only(left: 9),
            child: Text(
              Brand.name,
              style: TextStyle(
                fontFamily: AppFonts.serif,
                fontWeight: FontWeight.w600,
                fontSize: 30,
                height: 1,
                letterSpacing: 9,
                color: AppColors.deepGold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WatchSlot extends StatefulWidget {
  final Watch watch;
  final GlobalKey cartKey;

  const _WatchSlot({super.key, required this.watch, required this.cartKey});

  @override
  State<_WatchSlot> createState() => _WatchSlotState();
}

class _WatchSlotState extends State<_WatchSlot> with CartAdder {
  @override
  Widget build(BuildContext context) {
    final watch = widget.watch;

    return Column(
      children: [
        SizedBox(
          height: _EmptySlot.recessHeight,
          child: Recess(
            depth: 1.7,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(136.0, constraints.maxWidth - 12);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Reveal(
                      builder: (context, animation) => FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: const Interval(0.3, 0.7),
                        ),
                        child: RaisedWatch(
                          key: watchKey,
                          watch: watch,
                          width: width,
                          strength: 0.55,
                          lift: CurvedAnimation(
                            parent: animation,
                            curve: const Interval(
                              0.3,
                              1,
                              curve: Curves.easeOutQuart,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: FavoriteButton(watch: watch, size: 20),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 5),
        Material(
          color: AppColors.card,
          child: Column(
            children: [
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  watch.name,
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontWeight: FontWeight.w600,
                    fontSize: 21,
                    height: 1.1,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                watch.priceLabel,
                maxLines: 1,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.5,
                  color: AppColors.deepGold,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, indent: 8, endIndent: 8),
              InkWell(
                onTap: () => addWatch(watch, widget.cartKey),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  child: Text(
                    cartLabel(watch),
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: justAdded ? AppColors.deepGold : AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptySlot extends StatelessWidget {
  static const double recessHeight = 216;

  final VoidCallback onTap;

  const _EmptySlot({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: const SizedBox(
          height: recessHeight,
          width: double.infinity,
          child: Recess(
            depth: 1.7,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.plus, size: 26, color: AppColors.deepGold),
                SizedBox(height: 8),
                Text(
                  'Add a watch',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.5, color: AppColors.deepGold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
