import 'package:material_ui/material_ui.dart';

import '../core/fade_page_route.dart';
import '../data/account.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import 'account_page.dart';
import 'admin_page.dart';
import 'auth_pages.dart';
import 'cart_page.dart';
import 'checkout_page.dart';
import 'collection_page.dart';
import 'favorites_page.dart';

/// التنقل بين الصفحات في مكان واحد. أي واجهة جديدة ترتبط من هنا.
abstract final class AppNavigation {
  static Route<void> _fade(BuildContext context, WidgetBuilder builder) =>
      FadePageRoute<void>(
        animate: !MediaQuery.disableAnimationsOf(context),
        builder: builder,
      );

  static bool _isHome(Route<dynamic> route) => route.isFirst;

  /// أزرار الشريط السفلي. الرئيسية دايماً هي أول صفحة تحت الباقي.
  static void openTab(BuildContext context, int index) {
    final navigator = Navigator.of(context);
    if (index == 0) {
      navigator.popUntil(_isHome);
      return;
    }
    final route = switch (index) {
      1 => CollectionPage.route(
          context,
          collection: WatchCollection.men,
          heroTag: 'tab-men',
        ),
      2 => _fade(context, (context) => const FavoritesPage()),
      3 => _fade(context, (context) => const CartPage()),
      _ => _fade(
          context,
          switch (ShopScope.read(context).account) {
            null => (context) => const SignInPage(next: AfterAuth.account),
            Account(isAdmin: true) => (context) => const AdminPage(),
            _ => (context) => const AccountPage(),
          },
        ),
    };
    navigator.pushAndRemoveUntil(route, _isHome);
  }

  static void openHome(BuildContext context) => openTab(context, 0);

  static void openCart(BuildContext context) => Navigator.push(
        context,
        _fade(context, (context) => const CartPage()),
      );

  /// الشراء لازمله حساب، فاللي ما سجلش يمشي للدخول أول ثم يرجع هنا.
  static void openCheckout(BuildContext context) => Navigator.push(
        context,
        _fade(
          context,
          ShopScope.read(context).account == null
              ? (context) => const SignInPage(next: AfterAuth.checkout)
              : (context) => const CheckoutPage(),
        ),
      );

  static void replaceWithCheckout(BuildContext context) =>
      Navigator.pushReplacement(
        context,
        _fade(context, (context) => const CheckoutPage()),
      );

  /// البحث داخل صفحة الساعات.
  static void openSearch(BuildContext context) => Navigator.push(
        context,
        CollectionPage.route(
          context,
          collection: WatchCollection.men,
          heroTag: 'search-men',
          startSearch: true,
        ),
      );
}
