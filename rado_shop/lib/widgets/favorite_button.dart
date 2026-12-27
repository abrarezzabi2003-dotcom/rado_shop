import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';

/// قلب المفضلة، ويحفظ في قاعدة البيانات مباشرة.
class FavoriteButton extends StatelessWidget {
  final Watch watch;
  final double size;

  const FavoriteButton({super.key, required this.watch, this.size = 24});

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ShopScope.read(context).toggleFavorite(watch);
    if (!saved) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = ShopScope.of(context).isFavorite(watch);

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () => _toggle(context),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
          key: ValueKey(isFavorite),
          size: size,
          color: isFavorite ? AppColors.error : AppColors.ink,
        ),
      ),
    );
  }
}
