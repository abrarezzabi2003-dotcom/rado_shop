import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// زر أسود كلاسيكي بخط ذهبي داخلي، ومعاه خانة للسعر لو موجودة.
class LuxuryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? trailing;
  final double height;
  final VoidCallback? onPressed;

  const LuxuryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 15.5,
      letterSpacing: 0.3,
      color: AppColors.goldHighlight,
    );

    final text = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: AppColors.goldHighlight),
          const SizedBox(width: 10),
        ],
        Text(label, maxLines: 1, style: style),
      ],
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, 12),
            blurRadius: 22,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1D1A15), Color(0xFF0D0C0A)],
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            splashColor: AppColors.champagne.withValues(alpha: 0.18),
            highlightColor: AppColors.champagne.withValues(alpha: 0.08),
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.champagne.withValues(alpha: 0.6),
                ),
              ),
              child: trailing == null
                  ? Center(
                      widthFactor: 1,
                      child: FittedBox(fit: BoxFit.scaleDown, child: text),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: KeyedSubtree(
                                  key: ValueKey(label),
                                  child: text,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppColors.champagne.withValues(alpha: 0.5),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 18, right: 6),
                          child: Text(trailing!, maxLines: 1, style: style),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
