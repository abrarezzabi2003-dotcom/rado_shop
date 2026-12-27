import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// تبويبات بخط ذهبي يتحرك تحت المختار.
class LineTabs extends StatelessWidget {
  final List<String> labels;
  final int current;
  final ValueChanged<int> onChanged;

  const LineTabs({
    super.key,
    required this.labels,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < labels.length; i++) Expanded(child: _tab(i)),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                alignment: Alignment(
                  labels.length < 2 ? 0 : -1 + 2 * current / (labels.length - 1),
                  1,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / labels.length,
                  child: Container(height: 2, color: AppColors.gold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(int index) {
    final selected = index == current;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onChanged(index),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 3),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              labels[index],
              maxLines: 1,
              style: TextStyle(
                fontSize: 15.5,
                color: AppColors.ink.withValues(alpha: selected ? 1 : 0.62),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
