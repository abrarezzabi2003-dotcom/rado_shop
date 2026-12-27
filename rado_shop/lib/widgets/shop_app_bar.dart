import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../pages/app_navigation.dart';
import 'cart_button.dart';
import 'brand_title.dart';

/// الشريط العلوي العاجي لكل الصفحات الداخلية.
class ShopAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// مكان السلة، باش الساعة تطير ليها.
  final GlobalKey? cartKey;
  final VoidCallback? onCart;

  const ShopAppBar({super.key, this.cartKey, this.onCart});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      leading: const BackChevron(),
      title: const BrandTitle(),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: CartButton(
            key: cartKey,
            onPressed: onCart ?? () => AppNavigation.openCart(context),
          ),
        ),
      ],
    );
  }
}

/// سهم الرجوع بشكل الآيفون.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: () => Navigator.maybePop(context),
      icon: const Icon(CupertinoIcons.back),
    );
  }
}
