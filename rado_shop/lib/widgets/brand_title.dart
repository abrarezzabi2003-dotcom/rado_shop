import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/brand.dart';

/// اسم البراند في الشريط العلوي.
class BrandTitle extends StatelessWidget {
  final Color color;

  const BrandTitle({super.key, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // المسافة بعد آخر حرف تزيح الاسم، وهذا يرجعه للمنتصف
      padding: const EdgeInsets.only(left: 7.5),
      child: Text(
        Brand.name,
        style: TextStyle(
          fontFamily: AppFonts.serif,
          fontWeight: FontWeight.w600,
          fontSize: 29,
          letterSpacing: 7.5,
          color: color,
        ),
      ),
    );
  }
}
