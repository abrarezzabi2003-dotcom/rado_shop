import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';
import '../widgets/brand_title.dart';
import 'admin_watches_view.dart';
import 'app_navigation.dart';

/// لوحة الأدمن: إضافة الساعات وتعديلها وحذفها.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await ShopScope.read(context).signOut();
    if (!context.mounted) return;
    if (done) {
      AppNavigation.openHome(context);
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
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
        // يفتح المتجر كما يشوفه الزبون
        leading: IconButton(
          tooltip: 'See the shop',
          onPressed: () => AppNavigation.openHome(context),
          icon: const Icon(CupertinoIcons.house),
        ),
        title: const BrandTitle(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Sign out',
              onPressed: () => _signOut(context),
              icon: const Icon(CupertinoIcons.square_arrow_right),
            ),
          ),
        ],
      ),
      body: const AdminWatchesView(),
    );
  }
}
