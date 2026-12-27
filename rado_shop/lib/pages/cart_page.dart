import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/order.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/luxury_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/scroll_effects.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/shop_status_view.dart';
import '../widgets/watch_row.dart';
import 'app_navigation.dart';

/// السلة. كل تغيير في الكمية ينحفظ في قاعدة البيانات في وقته.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _setQuantity(
    BuildContext context,
    Watch watch,
    int quantity,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved =
        await ShopScope.read(context).setQuantity(watch, quantity);
    if (!saved) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not update the cart. Try again.')),
      );
    }
  }

  void _remove(BuildContext context, CartLine line) {
    final store = ShopScope.read(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${line.watch.name} removed'),
          // بدونها ممكن الرسالة تبقى ظاهرة بسبب زر التراجع
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.goldHighlight,
            onPressed: () => store.setQuantity(line.watch, line.quantity),
          ),
        ),
      );
    _setQuantity(context, line.watch, 0);
  }

  void _checkout(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    AppNavigation.openCheckout(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final lines = store.cart;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ShopAppBar(onCart: () {}),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lines.isNotEmpty)
            ActionBar(
              atBottom: false,
              child: LuxuryButton(
                label: 'Checkout',
                trailing: formatPrice(store.totalCents),
                onPressed: () => _checkout(context),
              ),
            ),
          AppBottomBar(
            current: 3,
            onSelect: (index) {
              if (index != 3) AppNavigation.openTab(context, index);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: PageBody(
          padding: const EdgeInsets.only(top: 40, bottom: 48),
          child: Column(
            children: [
              const SectionTitle(['Cart']),
              if (store.status != ShopStatus.ready)
                SizedBox(height: 260, child: ShopStatusView(store: store))
              else if (lines.isEmpty)
                const _EmptyCart()
              else ...[
                const SizedBox(height: 18),
                for (final line in lines)
                  Padding(
                    key: ValueKey(line.watch.id),
                    padding: const EdgeInsets.only(top: 28),
                    child: FadeUp(child: _line(context, line)),
                  ),
                const SizedBox(height: 34),
                InfoLine('Subtotal', formatPrice(store.subtotalCents)),
                InfoLine(
                  'Delivery',
                  ShopStore.deliveryCents == 0
                      ? 'Free'
                      : formatPrice(ShopStore.deliveryCents),
                ),
                _Total(cents: store.totalCents),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, CartLine line) {
    final watch = line.watch;

    return WatchRow(
      watch: watch,
      corner: IconButton(
        tooltip: 'Remove ${watch.name}',
        onPressed: () => _remove(context, line),
        icon: Icon(
          CupertinoIcons.xmark,
          size: 20,
          color: AppColors.ink.withValues(alpha: 0.7),
        ),
      ),
      footer: _Stepper(
        quantity: line.quantity,
        onChanged: (quantity) => _setQuantity(context, watch, quantity),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const _Stepper({required this.quantity, required this.onChanged});

  static const int _max = 10;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      width: 128,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.champagne),
      ),
      child: Row(
        children: [
          _button('Less', CupertinoIcons.minus, quantity > 1, quantity - 1),
          Expanded(
            child: Semantics(
              label: 'Quantity $quantity',
              excludeSemantics: true,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text(
                  '$quantity',
                  key: ValueKey(quantity),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15.5,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
          _button('More', CupertinoIcons.plus, quantity < _max, quantity + 1),
        ],
      ),
    );
  }

  Widget _button(String tooltip, IconData icon, bool enabled, int next) {
    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 42, height: 40),
      onPressed: enabled ? () => onChanged(next) : null,
      icon: Icon(icon, size: 18),
      color: AppColors.deepGold,
      disabledColor: AppColors.border,
    );
  }
}

/// الإجمالي يتحرك من القيمة القديمة للجديدة.
class _Total extends StatelessWidget {
  final int cents;

  const _Total({required this.cents});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: AppFonts.serif,
      fontWeight: FontWeight.w500,
      fontSize: 34,
      height: 1.1,
      color: AppColors.ink,
    );

    return Column(
      children: [
        Container(
          height: 4,
          decoration: const BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: AppColors.gold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('Total', style: style),
            const SizedBox(width: 16),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: cents / 100),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Text(
                    formatPrice(
                      value == cents / 100 ? cents : value.round() * 100,
                    ),
                    maxLines: 1,
                    style: style.copyWith(color: AppColors.deepGold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Text(
            'Your cart is empty.',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.ink.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 26),
          LuxuryButton(
            label: 'See the watches',
            onPressed: () => AppNavigation.openTab(context, 1),
          ),
        ],
      ),
    );
  }
}
