import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// محتوى الصفحة: هامش جانبي وعرض محدود على الشاشات الكبيرة.
class PageBody extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const PageBody({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: padding + const EdgeInsets.symmetric(horizontal: 24),
          child: child,
        ),
      ),
    );
  }
}

/// شريط ثابت تحت فيه الزر الرئيسي للصفحة.
class ActionBar extends StatelessWidget {
  final Widget child;

  /// false لو تحته شريط ثاني يحسب مساحة الهاتف السفلية.
  final bool atBottom;

  const ActionBar({super.key, required this.child, this.atBottom = true});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          bottom: atBottom,
          child: PageBody(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// سطر من جزئين: العنوان على اليسار والقيمة على اليمين.
class InfoLine extends StatelessWidget {
  final String label;
  final String value;
  final bool goldLabel;

  const InfoLine(
    this.label,
    this.value, {
    super.key,
    this.goldLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: goldLabel ? AppColors.deepGold : AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان صغير بخط كلاسيكي داخل الصفحة.
class PartTitle extends StatelessWidget {
  final String text;

  const PartTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: AppFonts.serif,
            fontWeight: FontWeight.w500,
            fontSize: 31,
            height: 1.1,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
