import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// صورة ساعة من ملفات التطبيق، أو من هاتف الأدمن لو ضافها هو.
class WatchImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;

  /// عرض فك الصورة بالبكسل، لتوفير الذاكرة.
  final int? cacheWidth;

  /// فاضي يعني للزينة فقط.
  final String? label;

  const WatchImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.cacheWidth,
    this.label,
  });

  static bool isAsset(String path) => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final ImageProvider source =
        isAsset(path) ? AssetImage(path) : FileImage(File(path));

    return Image(
      image: ResizeImage.resizeIfNeeded(cacheWidth, null, source),
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(
          CupertinoIcons.clock,
          size: 40,
          color: AppColors.deepGold,
        ),
      ),
    );
  }
}
