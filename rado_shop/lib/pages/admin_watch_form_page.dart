import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/watch_photos.dart';
import '../data/admin_data.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/brand_title.dart';
import '../widgets/line_field.dart';
import '../widgets/line_tabs.dart';
import '../widgets/luxury_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/vitrine.dart';
import '../widgets/watch_image.dart';

/// إضافة ساعة جديدة، أو تعديل كل بيانات ساعة موجودة.
class AdminWatchFormPage extends StatefulWidget {
  /// null يعني ساعة جديدة.
  final Watch? watch;

  const AdminWatchFormPage({super.key, this.watch});

  @override
  State<AdminWatchFormPage> createState() => _AdminWatchFormPageState();
}

class _AdminWatchFormPageState extends State<AdminWatchFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.watch?.name);
  late final _reference = TextEditingController(text: widget.watch?.reference);
  late final _details = TextEditingController(text: widget.watch?.details);
  late final _price = TextEditingController(
    text: widget.watch == null ? '' : priceText(widget.watch!.priceCents),
  );
  late WatchCollection _collection =
      widget.watch?.collection ?? WatchCollection.men;
  late String? _photo = widget.watch?.image;
  bool _photoMissing = false;
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.watch == null;

  @override
  void dispose() {
    _name.dispose();
    _reference.dispose();
    _details.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final path = await WatchPhotos.pick();
      if (path == null || !mounted) return;
      setState(() {
        _photo = path;
        _photoMissing = false;
      });
    } catch (error) {
      debugPrint('Pick photo failed: $error');
      if (mounted) setState(() => _error = 'Could not open your photos.');
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final valid = _form.currentState!.validate();
    setState(() {
      _photoMissing = _photo == null;
      _error = null;
    });
    if (!valid || _photo == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final result = await ShopScope.read(context).saveWatch(
      WatchDraft(
        name: _name.text.trim(),
        reference: _reference.text.trim(),
        details: _details.text.trim(),
        collection: _collection,
        priceCents: parsePrice(_price.text)!,
        photo: _photo!,
      ),
      replacing: widget.watch,
    );
    if (!mounted) return;
    if (result == SaveWatchResult.ok) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _saving = false;
      _error = result == SaveWatchResult.referenceTaken
          ? 'Another watch already has this reference.'
          : 'Could not save the watch. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        leading: const BackChevron(),
        title: const BrandTitle(),
      ),
      bottomNavigationBar: ActionBar(
        child: LuxuryButton(
          label: _saving
              ? 'Saving'
              : _isNew
                  ? 'Add to the shop'
                  : 'Save changes',
          onPressed: _saving ? null : _save,
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: PageBody(
          padding: const EdgeInsets.only(top: 36, bottom: 48),
          child: Form(
            key: _form,
            child: Column(
              children: [
                SectionTitle([_isNew ? 'Add a watch' : 'Edit watch']),
                const SizedBox(height: 26),
                _photoPicker(),
                if (_photoMissing) const _ErrorText('Choose a photo'),
                const SizedBox(height: 14),
                LineTabs(
                  labels: [
                    for (final value in WatchCollection.values) value.label,
                  ],
                  current: _collection.index,
                  onChanged: (index) => setState(
                    () => _collection = WatchCollection.values[index],
                  ),
                ),
                const SizedBox(height: 4),
                LineField(
                  label: 'Name',
                  controller: _name,
                  capitalize: TextCapitalization.words,
                  validator: FieldCheck.filled('Enter the name'),
                ),
                LineField(
                  label: 'Reference',
                  controller: _reference,
                  capitalize: TextCapitalization.characters,
                  validator: FieldCheck.filled('Enter the reference'),
                ),
                LineField(
                  label: 'Short description',
                  controller: _details,
                  capitalize: TextCapitalization.sentences,
                  validator: FieldCheck.filled('Enter a short description'),
                ),
                LineField(
                  label: 'Price, CHF',
                  controller: _price,
                  keyboard:
                      const TextInputType.numberWithOptions(decimal: true),
                  formatters: FieldCheck.priceInput,
                  last: true,
                  validator: FieldCheck.price,
                ),
                if (_error != null) _ErrorText(_error!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoPicker() {
    final photo = _photo;

    return Semantics(
      button: true,
      label: photo == null ? 'Choose a photo' : 'Change the photo',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => unawaited(_pickPhoto()),
        child: Mat(
          child: SizedBox(
            height: 270,
            width: double.infinity,
            child: Recess(
              child: photo == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.photo,
                          size: 34,
                          color: AppColors.deepGold,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Choose a photo',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.deepGold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'A clear background looks best',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.deepGold,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: WatchImage(photo, cacheWidth: 700),
                          ),
                        ),
                        const Positioned(
                          right: 14,
                          bottom: 12,
                          child: Text(
                            'Change',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14.5,
                              color: AppColors.deepGold,
                            ),
                          ),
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

class _ErrorText extends StatelessWidget {
  final String text;

  const _ErrorText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14.5, color: AppColors.error),
      ),
    );
  }
}
