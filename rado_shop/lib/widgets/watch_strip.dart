import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/order.dart';
import '../data/watch.dart';
import 'vitrine.dart';
import 'watch_image.dart';

/// ملخص صغير للطلب: صور الساعات وعددها والإجمالي.
class WatchStrip extends StatelessWidget {
  final List<String> images;
  final int count;
  final int totalCents;

  const WatchStrip({
    super.key,
    required this.images,
    required this.count,
    required this.totalCents,
  });

  static const int _shown = 2;

  @override
  Widget build(BuildContext context) {
    final more = images.length - _shown;

    return Mat(
      padding: 8,
      front: 0.3,
      child: Row(
        children: [
          for (final image in images.take(_shown))
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: WatchThumb(image: image),
            ),
          if (more > 0)
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: Text(
                '+$more',
                style: const TextStyle(
                  fontFamily: AppFonts.serif,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                  color: AppColors.deepGold,
                ),
              ),
            ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  watchCountLabel(count),
                  style: const TextStyle(fontSize: 15, color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatPrice(totalCents),
                    maxLines: 1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 17,
                      color: AppColors.deepGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// صورة ساعة صغيرة في لوحة شمبانيا.
class WatchThumb extends StatelessWidget {
  final String image;

  const WatchThumb({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 86,
      child: Recess(
        child: Center(
          child: WatchImage(image, height: 82, cacheWidth: 220),
        ),
      ),
    );
  }
}
