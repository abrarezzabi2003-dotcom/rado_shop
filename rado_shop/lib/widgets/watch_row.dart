import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/watch.dart';
import 'raised_watch.dart';
import 'scroll_effects.dart';
import 'vitrine.dart';

/// بطاقة عرضية: الساعة على اليسار ومعلوماتها على اليمين.
class WatchRow extends StatelessWidget {
  final Watch watch;

  /// زر في الزاوية: القلب أو الحذف.
  final Widget corner;

  /// يظهر تحت السعر، زي عداد الكمية.
  final Widget? footer;

  /// الكلمة اللي نحطوا تحتها خط في الوصف.
  final String highlight;

  const WatchRow({
    super.key,
    required this.watch,
    required this.corner,
    this.footer,
    this.highlight = '',
  });

  @override
  Widget build(BuildContext context) {
    final height = footer == null ? 158.0 : 178.0;

    return Mat(
      padding: 7,
      front: 0.55,
      child: Stack(
        children: [
          Row(
            children: [
              SizedBox(
                width: 126,
                height: height,
                child: Recess(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: -4,
                        top: footer == null ? -22 : -14,
                        child: Reveal(
                          builder: (context, animation) => RaisedWatch(
                            watch: watch,
                            width: 134,
                            strength: 0.6,
                            lift: CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutQuart,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 17),
              Expanded(child: _info()),
            ],
          ),
          Positioned(right: 0, top: 0, child: corner),
        ],
      ),
    );
  }

  Widget _info() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 38),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                watch.name,
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: AppFonts.serif,
                  fontWeight: FontWeight.w500,
                  fontSize: 28,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text.rich(
            TextSpan(children: _highlighted(watch.details)),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: AppColors.ink.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            watch.priceLabel,
            maxLines: 1,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16.5,
              color: AppColors.deepGold,
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 10), footer!],
        ],
      ),
    );
  }

  List<InlineSpan> _highlighted(String text) {
    final words = [
      for (final word in highlight.trim().split(RegExp(r'\s+')))
        if (word.isNotEmpty) RegExp.escape(word),
    ];
    if (words.isEmpty) return [TextSpan(text: text)];

    final spans = <InlineSpan>[];
    var from = 0;
    for (final match
        in RegExp(words.join('|'), caseSensitive: false).allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(from, match.start)))
        ..add(
          TextSpan(
            text: match[0],
            style: const TextStyle(
              color: AppColors.deepGold,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.gold,
            ),
          ),
        );
      from = match.end;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return spans;
  }
}
