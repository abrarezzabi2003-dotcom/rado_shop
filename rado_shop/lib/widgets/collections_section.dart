import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import 'collection_photo.dart';
import 'scroll_effects.dart';
import 'section_title.dart';

/// صورتان متداخلتان: الرجال تبدأ من حافة الشاشة، والنساء تركب على زاويتها.
class CollectionsSection extends StatelessWidget {
  final ValueChanged<WatchCollection> onOpen;

  const CollectionsSection({super.key, required this.onOpen});

  static String heroTag(WatchCollection collection) =>
      'home-${collection.name}';

  static const Color _paper = Color(0xFFF7F2EB);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: _paper,
      child: Padding(
        padding: const EdgeInsets.only(top: 76, bottom: 92),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: SectionTitle(['Collections']),
            ),
            const SizedBox(height: 44),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: LayoutBuilder(builder: _collage),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _collage(BuildContext context, BoxConstraints constraints) {
    // المقاسات مرسومة على عرض 390 وتكبر وتصغر مع الشاشة
    final k = constraints.maxWidth / 390;

    return SizedBox(
      height: 580 * k,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: 238 * k,
            child: _photo(WatchCollection.men, 384 * k, Axis.horizontal),
          ),
          Positioned(
            right: 12 * k,
            top: 288 * k,
            width: 242 * k,
            // إطار بلون الخلفية يفصل بين الصورتين
            child: ColoredBox(
              color: _paper,
              child: Padding(
                padding: EdgeInsets.all(12 * k),
                child: _photo(WatchCollection.women, 260 * k, Axis.vertical),
              ),
            ),
          ),
          Positioned(
            left: 258 * k,
            right: 12,
            top: 62 * k,
            child: _Label(
              collection: WatchCollection.men,
              onTap: () => onOpen(WatchCollection.men),
            ),
          ),
          Positioned(
            left: 24 * k,
            width: 114 * k,
            top: 428 * k,
            child: _Label(
              collection: WatchCollection.women,
              onTap: () => onOpen(WatchCollection.women),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(WatchCollection collection, double height, Axis from) {
    return GestureDetector(
      onTap: () => onOpen(collection),
      child: Reveal(
        duration: const Duration(milliseconds: 1300),
        builder: (context, animation) => ClipRect(
          clipper: _WipeClipper(
            CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic),
            from,
          ),
          child: CollectionPhoto(
            collection: collection,
            height: height,
            heroTag: heroTag(collection),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final WatchCollection collection;
  final VoidCallback onTap;

  const _Label({required this.collection, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final count = ShopScope.of(context).collection(collection).length;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: FadeUp(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  collection.label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontWeight: FontWeight.w500,
                    fontSize: 35,
                    height: 1.1,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                // قبل ما تجهز البيانات نخلوا السطر فاضي بدل ما نكتبوا صفر
                count == 0 ? '' : '$count watches',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14.5,
                  color: AppColors.ink.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 14),
              const UnderlinedLink('Explore'),
            ],
          ),
        ),
      ),
    );
  }
}

/// كلمة ذهبية وتحتها خط رفيع.
class UnderlinedLink extends StatelessWidget {
  final String text;

  const UnderlinedLink(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 2),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.gold)),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14.5,
          color: AppColors.deepGold,
        ),
      ),
    );
  }
}

/// يكشف الصورة تدريجياً من اليسار أو من فوق.
class _WipeClipper extends CustomClipper<Rect> {
  final Animation<double> progress;
  final Axis axis;

  _WipeClipper(this.progress, this.axis) : super(reclip: progress);

  @override
  Rect getClip(Size size) => axis == Axis.horizontal
      ? Rect.fromLTWH(0, 0, size.width * progress.value, size.height)
      : Rect.fromLTWH(0, 0, size.width, size.height * progress.value);

  @override
  bool shouldReclip(_WipeClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.axis != axis;
}
