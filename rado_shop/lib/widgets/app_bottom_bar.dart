import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

typedef AppTab = ({String label, IconData icon});

/// الشريط السفلي الثابت.
class AppBottomBar extends StatelessWidget {
  final int current;
  final ValueChanged<int> onSelect;
  final List<AppTab> tabs;

  const AppBottomBar({
    super.key,
    required this.current,
    required this.onSelect,
    this.tabs = items,
  });

  static const List<AppTab> items = [
    (label: 'Home', icon: CupertinoIcons.house),
    (label: 'Watches', icon: CupertinoIcons.clock),
    (label: 'Favorites', icon: CupertinoIcons.heart),
    (label: 'Cart', icon: CupertinoIcons.cart),
    (label: 'Account', icon: CupertinoIcons.person),
  ];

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
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(child: _item(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int index) {
    final item = tabs[index];
    final selected = index == current;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onSelect(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 2,
              color: selected ? AppColors.gold : Colors.transparent,
            ),
            const SizedBox(height: 10),
            Icon(item.icon, size: 24, color: AppColors.ink),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
