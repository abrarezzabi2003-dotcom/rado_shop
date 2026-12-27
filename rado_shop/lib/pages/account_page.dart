import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/brand.dart';
import '../core/dates.dart';
import '../data/account.dart';
import '../data/order.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/classic_dial.dart';
import '../widgets/collections_section.dart';
import '../widgets/load_view.dart';
import '../widgets/page_frame.dart';
import '../widgets/scroll_effects.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/vitrine.dart';
import '../widgets/watch_strip.dart';
import 'app_navigation.dart';

/// حسابي: بطاقة العضوية وتحتها الطلبات.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await ShopScope.read(context).signOut();
    if (!done) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Try again.')),
      );
      return;
    }
    if (context.mounted) AppNavigation.openHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final account = store.account;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const ShopAppBar(),
      bottomNavigationBar: AppBottomBar(
        current: 4,
        onSelect: (index) {
          if (index != 4) AppNavigation.openTab(context, index);
        },
      ),
      // أثناء الخروج الحساب يولي فاضي لحظة قبل ما تتسكر الصفحة
      body: account == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              child: PageBody(
                padding: const EdgeInsets.only(top: 34, bottom: 48),
                child: Column(
                  children: [
                    FadeUp(child: _MemberCard(account: account)),
                    const SizedBox(height: 40),
                    const PartTitle('My orders'),
                    const _Orders(),
                    const SizedBox(height: 30),
                    TextButton(
                      onPressed: () => _signOut(context),
                      child: const UnderlinedLink('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// بطاقة العضوية: المينا داخلة في الزاوية العلوية اليمنى، بدون ظل.
class _MemberCard extends StatelessWidget {
  final Account account;

  const _MemberCard({required this.account});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 226,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.champagne),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFDF8), Color(0xFFF1E6CE), Color(0xFFDDCAA0)],
          stops: [0, 0.55, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x553A2A10),
            offset: Offset(0, 22),
            blurRadius: 34,
            spreadRadius: -12,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: CustomPaint(
                painter: ClassicDialPainter(
                  radius: 109,
                  center: Alignment.topRight,
                  shift: Offset(-46, 59),
                  seconds: true,
                ),
              ),
            ),
            const Positioned(
              left: 28,
              top: 27,
              child: Text(
                Brand.name,
                style: TextStyle(
                  fontFamily: AppFonts.serif,
                  fontWeight: FontWeight.w600,
                  fontSize: 23,
                  height: 1,
                  letterSpacing: 6.4,
                  color: AppColors.deepGold,
                ),
              ),
            ),
            Positioned(
              left: 28,
              right: 20,
              bottom: 24,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.15,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      // الاسم الطويل يصغر قبل ما يوصل للساعة
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.52,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          account.fullName,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: AppFonts.serif,
                            fontWeight: FontWeight.w500,
                            fontSize: 32,
                            height: 1.1,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Member since ${monthLabel(account.createdAt)}',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: AppColors.ink.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// طلبات الحساب من قاعدة البيانات.
class _Orders extends StatefulWidget {
  const _Orders();

  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> {
  late Future<List<ShopOrder>> _orders = ShopScope.read(context).orders();

  void _reload() {
    final orders = ShopScope.read(context).orders();
    setState(() {
      _orders = orders;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LoadView(
      future: _orders,
      onRetry: _reload,
      builder: (orders) => orders.isEmpty
          ? Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your orders will be kept here.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.ink.withValues(alpha: 0.7),
                  ),
                ),
              ),
            )
          : Column(
              children: [
                for (final order in orders)
                  Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: FadeUp(child: _OrderCard(order: order)),
                  ),
              ],
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final ShopOrder order;

  const _OrderCard({required this.order});

  static const int _shown = 2;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.ink.withValues(alpha: 0.7);

    return Mat(
      padding: 18,
      front: 0.55,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Order ${order.number}',
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: AppFonts.serif,
                      fontWeight: FontWeight.w500,
                      fontSize: 29,
                      height: 1.1,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatPrice(order.totalCents),
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16.5,
                  color: AppColors.deepGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            dayLabel(order.createdAt),
            style: TextStyle(fontSize: 14.5, color: muted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final image in order.images.take(_shown))
                Padding(
                  padding: const EdgeInsets.only(right: 9),
                  child: WatchThumb(image: image),
                ),
              if (order.images.length > _shown)
                Text(
                  '+${order.images.length - _shown}',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.deepGold,
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Order placed',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      watchCountLabel(order.count),
                      style: TextStyle(fontSize: 14.5, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 13),
          Text(
            'We have your order. We will call you before delivery.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.ink.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
