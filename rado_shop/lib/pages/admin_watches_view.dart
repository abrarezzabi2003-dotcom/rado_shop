import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/fade_page_route.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/line_field.dart';
import '../widgets/line_tabs.dart';
import '../widgets/luxury_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_status_view.dart';
import '../widgets/vitrine.dart';
import '../widgets/watch_strip.dart';
import 'admin_watch_form_page.dart';

/// إدارة الساعات: السعر والظهور في المتجر والساعة المميزة.
class AdminWatchesView extends StatefulWidget {
  const AdminWatchesView({super.key});

  @override
  State<AdminWatchesView> createState() => _AdminWatchesViewState();
}

class _AdminWatchesViewState extends State<AdminWatchesView> {
  int _tab = 0;

  /// [watch] فاضي يعني ساعة جديدة.
  Future<void> _openForm([Watch? watch]) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.push<bool>(
      context,
      FadePageRoute<bool>(
        animate: !MediaQuery.disableAnimationsOf(context),
        builder: (context) => AdminWatchFormPage(watch: watch),
      ),
    );
    if (saved ?? false) {
      messenger.showSnackBar(
        SnackBar(content: Text(watch == null ? 'Watch added' : 'Saved')),
      );
    }
  }

  Future<void> _delete(Watch watch) async {
    final messenger = ScaffoldMessenger.of(context);
    final store = ShopScope.read(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteDialog(watch: watch),
    );
    if (!(sure ?? false)) return;
    final deleted = await store.deleteWatch(watch);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? '${watch.name} deleted'
              : 'Could not delete the watch. Try again.',
        ),
      ),
    );
  }

  void _edit(Watch watch) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.gold),
      ),
      builder: (context) => _WatchSheet(
        watch: watch,
        onEditAll: () {
          Navigator.pop(context);
          _openForm(watch);
        },
        onDelete: () {
          Navigator.pop(context);
          _delete(watch);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final all = store.allWatches;
    final groups = [
      all,
      for (final collection in WatchCollection.values)
        all.where((watch) => watch.collection == collection).toList(),
    ];

    return SingleChildScrollView(
      child: PageBody(
        padding: const EdgeInsets.only(top: 36, bottom: 48),
        child: Column(
          children: [
            const SectionTitle(['Watches']),
            const SizedBox(height: 24),
            LineTabs(
              labels: [
                'All ${groups[0].length}',
                for (final collection in WatchCollection.values)
                  '${collection.label} ${groups[collection.index + 1].length}',
              ],
              current: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: LuxuryButton(
                label: 'Add a watch',
                icon: CupertinoIcons.plus,
                onPressed: _openForm,
              ),
            ),
            const SizedBox(height: 8),
            if (all.isEmpty)
              SizedBox(height: 240, child: ShopStatusView(store: store)),
            for (final watch in groups[_tab])
              Padding(
                key: ValueKey(watch.id),
                padding: const EdgeInsets.only(top: 14),
                child: _WatchTile(watch: watch, onEdit: () => _edit(watch)),
              ),
          ],
        ),
      ),
    );
  }
}

class _WatchTile extends StatelessWidget {
  final Watch watch;
  final VoidCallback onEdit;

  const _WatchTile({required this.watch, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEdit,
      child: Mat(
        padding: 7,
        front: 0.2,
        child: Row(
          children: [
            Opacity(
              opacity: watch.isVisible ? 1 : 0.45,
              child: WatchThumb(image: watch.image),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      watch.name,
                      maxLines: 1,
                      style: const TextStyle(
                        fontFamily: AppFonts.serif,
                        fontWeight: FontWeight.w500,
                        fontSize: 24,
                        height: 1.1,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    [
                      watch.reference,
                      if (!watch.isVisible) 'Hidden',
                      if (watch.isFeatured) 'Featured',
                    ].join(', '),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.ink.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    watch.priceLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15.5,
                      color: AppColors.deepGold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit ${watch.name}',
              onPressed: onEdit,
              icon: const Icon(
                CupertinoIcons.pencil,
                size: 21,
                color: AppColors.deepGold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  final Watch watch;

  const _DeleteDialog({required this.watch});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.gold),
      ),
      title: Text(
        'Delete ${watch.name}?',
        style: const TextStyle(
          fontFamily: AppFonts.serif,
          fontWeight: FontWeight.w500,
          fontSize: 30,
          height: 1.1,
          color: AppColors.ink,
        ),
      ),
      content: const Text(
        'It leaves the shop, favorites and carts for good. '
        'Past orders keep it.',
        style: TextStyle(fontSize: 15.5, height: 1.5, color: AppColors.ink),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(
            'Keep it',
            style: TextStyle(fontSize: 15.5, color: AppColors.ink),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Delete',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 15.5,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    );
  }
}

class _WatchSheet extends StatefulWidget {
  final Watch watch;
  final VoidCallback onEditAll;
  final VoidCallback onDelete;

  const _WatchSheet({
    required this.watch,
    required this.onEditAll,
    required this.onDelete,
  });

  @override
  State<_WatchSheet> createState() => _WatchSheetState();
}

class _WatchSheetState extends State<_WatchSheet> {
  final _form = GlobalKey<FormState>();
  late final _price = TextEditingController(
    text: priceText(widget.watch.priceCents),
  );
  late bool _visible = widget.watch.isVisible;
  late bool _featured = widget.watch.isFeatured;
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await ShopScope.read(context).updateWatch(
      widget.watch,
      priceCents: parsePrice(_price.text)!,
      isVisible: _visible,
      // ساعة مخفية ما تكونش هي المميزة
      isFeatured: _featured && _visible,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: PageBody(
          padding: const EdgeInsets.only(top: 30, bottom: 28),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.watch.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontWeight: FontWeight.w500,
                    fontSize: 34,
                    height: 1.1,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.watch.reference,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.ink.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                LineField(
                  label: 'Price, CHF',
                  controller: _price,
                  keyboard:
                      const TextInputType.numberWithOptions(decimal: true),
                  formatters: FieldCheck.priceInput,
                  last: true,
                  validator: FieldCheck.price,
                ),
                const SizedBox(height: 10),
                _switch(
                  'Show in the shop',
                  _visible,
                  (value) => setState(() => _visible = value),
                ),
                const Divider(height: 1, thickness: 1),
                _switch(
                  'Feature on the home page',
                  _featured && _visible,
                  _visible
                      ? (value) => setState(() => _featured = value)
                      : null,
                ),
                if (_failed)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Could not save. Try again.',
                      style: TextStyle(fontSize: 14.5, color: AppColors.error),
                    ),
                  ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: LuxuryButton(
                    label: _saving ? 'Saving' : 'Save changes',
                    onPressed: _saving ? null : _save,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _saving ? null : widget.onEditAll,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.deepGold,
                      ),
                      icon: const Icon(CupertinoIcons.pencil, size: 19),
                      label: const Text('Edit everything'),
                    ),
                    TextButton.icon(
                      onPressed: _saving ? null : widget.onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      icon: const Icon(CupertinoIcons.trash, size: 19),
                      label: const Text('Delete watch'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool>? onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: const TextStyle(fontSize: 17, color: AppColors.ink),
      ),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.gold,
      activeTrackColor: const Color(0xFFF4EBDA),
      inactiveThumbColor: AppColors.gold,
      inactiveTrackColor: AppColors.card,
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.gold),
    );
  }
}
