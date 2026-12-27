import 'package:material_ui/material_ui.dart';

import '../data/watch.dart';
import 'scroll_effects.dart';

/// صورة القسم. تكبر من مكانها حتى تصير غلاف الصفحة لما يتفتح القسم.
class CollectionPhoto extends StatelessWidget {
  final WatchCollection collection;
  final double height;

  /// لازم يكون نفسه في الصفحتين حتى تتحرك الصورة بينهم.
  final String heroTag;

  const CollectionPhoto({
    super.key,
    required this.collection,
    required this.height,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      flightShuttleBuilder:
          (context, animation, direction, fromContext, toContext) =>
              Image.asset(
        collection.photo,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.69),
      ),
      // الوجه في أعلى الصورة، فنقصوا من تحت
      child: ParallaxImage(
        asset: collection.photo,
        height: height,
        focus: Alignment.topCenter,
        travel: 0.1,
      ),
    );
  }
}
