import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/fade_page_route.dart';
import '../data/order.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/cart_button.dart';
import '../widgets/collection_photo.dart';
import '../widgets/collections_section.dart';
import '../widgets/favorite_button.dart';
import '../widgets/luxury_button.dart';
import '../widgets/raised_watch.dart';
import '../widgets/scroll_effects.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/shop_status_view.dart';
import '../widgets/vitrine.dart';
import '../widgets/watch_row.dart';
import 'app_navigation.dart';

enum _Sort {
  featured('Featured'),
  price('Price');

  final String label;
  const _Sort(this.label);
}

/// صفحة الرجال وصفحة النساء، ومعاهم البحث في كل الساعات.
class CollectionPage extends StatefulWidget {
  final WatchCollection collection;

  /// علامة الصورة في الصفحة اللي جينا منها.
  final String heroTag;

  /// تتفتح على خانة البحث طول.
  final bool startSearch;

  const CollectionPage({
    super.key,
    required this.collection,
    required this.heroTag,
    this.startSearch = false,
  });

  static Route<void> route(
    BuildContext context, {
    required WatchCollection collection,
    required String heroTag,
    bool startSearch = false,
  }) =>
      FadePageRoute<void>(
        animate: !MediaQuery.disableAnimationsOf(context),
        builder: (context) => CollectionPage(
          collection: collection,
          heroTag: heroTag,
          startSearch: startSearch,
        ),
      );

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey _coverKey = GlobalKey();
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  _Sort _sort = _Sort.featured;

  Timer? _debounce;
  String _query = '';

  /// null لو ما فيش بحث، والصفحة تعرض القسم كالعادة.
  List<Watch>? _results;
  bool _failed = false;

  /// رقم آخر بحث، باش نتيجة قديمة ما تغطيش على الجديدة.
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) _showSearchBar();
    });
    if (widget.startSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showSearchBar(animate: false);
        _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// يطلع خانة البحث لأعلى الشاشة.
  void _showSearchBar({bool animate = true}) {
    final box = _coverKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !_scroll.hasClients) return;
    final top = math.min(box.size.height, _scroll.position.maxScrollExtent);
    if (_scroll.offset >= top) return;
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(top);
      return;
    }
    _scroll.animateTo(
      top,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      _clearSearch();
      return;
    }
    // نستنوا لين يوقف عن الكتابة لحظة بدل بحث مع كل حرف
    _debounce = Timer(
      const Duration(milliseconds: 180),
      () => unawaited(_search(query)),
    );
  }

  Future<void> _search(String query) async {
    final ticket = ++_ticket;
    List<Watch>? results;
    try {
      results = await ShopScope.read(context).search(query);
    } catch (error) {
      debugPrint('Search failed: $error');
    }
    if (!mounted || ticket != _ticket) return;
    setState(() {
      _query = query;
      _failed = results == null;
      _results = results ?? const [];
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _ticket++;
    setState(() {
      _query = '';
      _failed = false;
      _results = null;
    });
  }

  void _openOther(WatchCollection other, String heroTag) {
    // بدون تكديس: الرجوع من القسم الثاني يوصل للرئيسية مباشرة
    Navigator.pushReplacement(
      context,
      CollectionPage.route(context, collection: other, heroTag: heroTag),
    );
  }

  void _onBarTap(int index) {
    if (index != 1) {
      AppNavigation.openTab(context, index);
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final all = store.collection(widget.collection);
    final lead = store.lead(widget.collection);
    final results = _results;
    final watches = [
      for (final watch in all)
        if (watch.id != lead?.id) watch,
    ];
    if (_sort == _Sort.price) {
      // لو تساوى السعر نحافظوا على ترتيب قاعدة البيانات
      final order = {for (var i = 0; i < all.length; i++) all[i].id: i};
      watches.sort((a, b) {
        final byPrice = a.priceCents.compareTo(b.priceCents);
        return byPrice != 0
            ? byPrice
            : order[a.id]!.compareTo(order[b.id]!);
      });
    }
    final other = widget.collection == WatchCollection.men
        ? WatchCollection.women
        : WatchCollection.men;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ShopAppBar(cartKey: _cartKey),
      bottomNavigationBar: AppBottomBar(current: 1, onSelect: _onBarTap),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(
            child: _Cover(
              key: _coverKey,
              collection: widget.collection,
              heroTag: widget.heroTag,
              count: all.length,
            ),
          ),
          if (all.isEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 260,
                child: ShopStatusView(store: store),
              ),
            )
          else ...[
            SliverPersistentHeader(
              pinned: true,
              delegate: _ToolBar(
                sort: _sort,
                onSort: (sort) => setState(() => _sort = sort),
                text: _text,
                focus: _focus,
                onSearch: _onSearchChanged,
                searching: results != null,
                onClear: () {
                  _text.clear();
                  _clearSearch();
                },
              ),
            ),
            if (results != null)
              SliverToBoxAdapter(child: _found(results))
            else ...[
              if (lead != null)
                SliverToBoxAdapter(
                  child: _Body(
                    padding: const EdgeInsets.only(top: 34),
                    child: _LeadCard(
                      watch: lead,
                      cartKey: _cartKey,
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: _Body(
                  padding: const EdgeInsets.only(top: 52),
                  child: _Grid(
                    watches: watches,
                    cartKey: _cartKey,
                  ),
                ),
              ),
            ],
          ],
          if (results == null)
            SliverToBoxAdapter(
              child: _Body(
                padding: const EdgeInsets.only(top: 64, bottom: 40),
                child: _OtherCollection(
                  collection: other,
                  onOpen: (tag) => _openOther(other, tag),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _found(List<Watch> results) {
    final String message;
    if (_failed) {
      message = 'The search did not work. Try again.';
    } else if (results.isEmpty) {
      message = 'No watches match “$_query”.';
    } else {
      message = watchCountLabel(results.length);
    }

    return ConstrainedBox(
      // طول يكفي باش خانة البحث تبقى فوق حتى لو النتائج قليلة
      constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height),
      child: _Body(
        padding: const EdgeInsets.only(top: 24, bottom: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.ink.withValues(alpha: 0.7),
                ),
              ),
            ),
            const SizedBox(height: 6),
            for (final watch in results)
              Padding(
                key: ValueKey(watch.id),
                padding: const EdgeInsets.only(top: 26),
                child: FadeUp(
                  child: _FoundRow(
                    watch: watch,
                    query: _query,
                    cartKey: _cartKey,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// نتيجة بحث، والإضافة للسلة منها مباشرة.
class _FoundRow extends StatefulWidget {
  final Watch watch;
  final String query;
  final GlobalKey cartKey;

  const _FoundRow({
    required this.watch,
    required this.query,
    required this.cartKey,
  });

  @override
  State<_FoundRow> createState() => _FoundRowState();
}

class _FoundRowState extends State<_FoundRow> with CartAdder {
  @override
  Widget build(BuildContext context) {
    final watch = widget.watch;

    return WatchRow(
      watch: watch,
      highlight: widget.query,
      corner: FavoriteButton(watch: watch, size: 22),
      footer: InkWell(
        key: watchKey,
        onTap: () => addWatch(watch, widget.cartKey),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: UnderlinedLink(cartLabel(watch)),
        ),
      ),
    );
  }
}

/// يحدد عرض المحتوى على الشاشات الكبيرة.
class _Body extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;

  const _Body({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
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

/// غلاف الصفحة: صورة القسم ولوحة عاجية فيها الاسم.
class _Cover extends StatelessWidget {
  final WatchCollection collection;
  final String heroTag;
  final int count;

  const _Cover({
    super.key,
    required this.collection,
    required this.heroTag,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = math.min(width * 0.954, 480.0);

        return Stack(
          alignment: Alignment.topCenter,
          children: [
            CollectionPhoto(
              collection: collection,
              height: height,
              heroTag: heroTag,
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              height: height - 24,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.champagne.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: height - 74),
              child: Container(
                width: math.min(width * 0.672, 380),
                color: AppColors.background,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                child: Column(
                  children: [
                    SectionTitle([collection.label], fontSize: 58),
                    const SizedBox(height: 14),
                    Text(
                      count == 0 ? '' : '$count watches in the collection',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.ink.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// خانة البحث وتحتها الترتيب، يثبتوا تحت الشريط العلوي أثناء التمرير.
class _ToolBar extends SliverPersistentHeaderDelegate {
  final _Sort sort;
  final ValueChanged<_Sort> onSort;
  final TextEditingController text;
  final FocusNode focus;
  final ValueChanged<String> onSearch;
  final bool searching;
  final VoidCallback onClear;

  const _ToolBar({
    required this.sort,
    required this.onSort,
    required this.text,
    required this.focus,
    required this.onSearch,
    required this.searching,
    required this.onClear,
  });

  static const double _searchHeight = 58;
  static const double _sortHeight = 52;

  @override
  double get minExtent => _searchHeight + _sortHeight;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Material(
      color: AppColors.background,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: AppColors.border),
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Column(
                children: [
                  SizedBox(height: _searchHeight, child: _field()),
                  SizedBox(height: _sortHeight, child: _sortRow()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field() {
    const style = TextStyle(
      fontFamily: AppFonts.serif,
      fontWeight: FontWeight.w500,
      fontSize: 27,
      height: 1.2,
      color: AppColors.ink,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TextField(
        controller: text,
        focusNode: focus,
        onChanged: onSearch,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        autocorrect: false,
        cursorColor: AppColors.deepGold,
        cursorWidth: 1.5,
        style: style,
        decoration: InputDecoration(
          hintText: 'Search watches',
          hintStyle: style.copyWith(
            color: AppColors.ink.withValues(alpha: 0.45),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.gold, width: 2),
          ),
          suffixIcon: searching
              ? IconButton(
                  tooltip: 'Clear',
                  onPressed: onClear,
                  icon: const Icon(
                    CupertinoIcons.xmark,
                    size: 20,
                    color: AppColors.deepGold,
                  ),
                )
              : const Icon(
                  CupertinoIcons.search,
                  size: 22,
                  color: AppColors.deepGold,
                ),
        ),
      ),
    );
  }

  Widget _sortRow() {
    // الترتيب متاع القسم، فما يظهرش مع نتائج البحث
    if (searching) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'All watches',
            style: TextStyle(fontSize: 15, color: AppColors.ink),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 13),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Sort by',
              style: TextStyle(fontSize: 15, color: AppColors.ink),
            ),
          ),
          for (final value in _Sort.values) _option(value),
        ],
      ),
    );
  }

  Widget _option(_Sort value) {
    final selected = value == sort;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onSort(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            height: _sortHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: selected ? AppColors.gold : Colors.transparent,
                ),
              ),
            ),
            child: Text(
              value.label,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.ink.withValues(alpha: selected ? 1 : 0.62),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_ToolBar oldDelegate) =>
      oldDelegate.sort != sort || oldDelegate.searching != searching;
}

/// البطاقة الكبيرة: ساعة بارزة على اليسار ومعلوماتها على اليمين.
class _LeadCard extends StatefulWidget {
  final Watch watch;
  final GlobalKey cartKey;

  const _LeadCard({required this.watch, required this.cartKey});

  @override
  State<_LeadCard> createState() => _LeadCardState();
}

class _LeadCardState extends State<_LeadCard> with CartAdder {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final recess = width * 0.48;
        final watchWidth = width * 0.678;

        return Reveal(
          duration: const Duration(milliseconds: 1300),
          builder: (context, animation) => Mat(
            child: SizedBox(
              height: width * 0.953,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: recess,
                    child: const Recess(),
                  ),
                  Positioned(
                    left: (recess - watchWidth) / 2,
                    top: -width * 0.07,
                    child: RaisedWatch(
                      key: watchKey,
                      watch: widget.watch,
                      width: watchWidth,
                      lift: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutQuart,
                      ),
                    ),
                  ),
                  Positioned(
                    left: recess + 17,
                    right: 4,
                    top: 0,
                    bottom: 0,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: _info(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _info() {
    final watch = widget.watch;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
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
              fontSize: 27,
              height: 1.1,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          watch.details,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: AppColors.ink.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            watch.priceLabel,
            maxLines: 1,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 18,
              color: AppColors.deepGold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LuxuryButton(
            label: cartLabel(watch),
            height: 48,
            onPressed: () => addWatch(watch, widget.cartKey),
          ),
        ),
      ],
    );
  }
}

/// شبكة من عمودين. لما يتغير الترتيب تتحرك البطاقات لمكانها الجديد.
class _Grid extends StatelessWidget {
  final List<Watch> watches;
  final GlobalKey cartKey;

  const _Grid({required this.watches, required this.cartKey});

  static const int _columns = 2;
  static const double _gap = 14;
  static const double _rowGap = 30;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 620);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        final recess = (width - 12) * 1.342;
        final height = 12 + recess + 76 + 76 * textScale;
        final rows = (watches.length / _columns).ceil();
        // ترتيب ثابت للعناصر، والمكان وحده اللي يتغير
        final places = {
          for (var i = 0; i < watches.length; i++) watches[i].id: i,
        };
        final stable = [...watches]..sort((a, b) => a.id.compareTo(b.id));

        return SizedBox(
          height: math.max(0, rows * height + (rows - 1) * _rowGap),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final watch in stable)
                AnimatedPositioned(
                  key: ValueKey(watch.id),
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  left: (places[watch.id]! % _columns) * (width + _gap),
                  top: (places[watch.id]! ~/ _columns) * (height + _rowGap),
                  width: width,
                  height: height,
                  child: _WatchCard(
                    watch: watch,
                    recessHeight: recess,
                    cartKey: cartKey,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WatchCard extends StatefulWidget {
  final Watch watch;
  final double recessHeight;
  final GlobalKey cartKey;

  const _WatchCard({
    required this.watch,
    required this.recessHeight,
    required this.cartKey,
  });

  @override
  State<_WatchCard> createState() => _WatchCardState();
}

class _WatchCardState extends State<_WatchCard> with CartAdder {
  @override
  Widget build(BuildContext context) {
    final watch = widget.watch;

    return Mat(
      padding: 6,
      front: 0.55,
      child: Column(
        children: [
          SizedBox(height: widget.recessHeight, child: _photo()),
          const SizedBox(height: 17),
          Expanded(child: _info(watch)),
          Container(height: 1, color: AppColors.border),
          _button(watch),
        ],
      ),
    );
  }

  Widget _photo() {
    return Recess(
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: -constraints.maxWidth * 0.145,
              child: Reveal(
                builder: (context, animation) => RaisedWatch(
                  key: watchKey,
                  watch: widget.watch,
                  width: constraints.maxWidth,
                  strength: 0.6,
                  lift: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutQuart,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -2,
              top: -2,
              child: FavoriteButton(watch: widget.watch, size: 21),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(Watch watch) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            watch.name,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: AppFonts.serif,
              fontWeight: FontWeight.w600,
              fontSize: 21,
              height: 1.15,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            watch.details,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.ink.withValues(alpha: 0.7),
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            watch.priceLabel,
            maxLines: 1,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 15.5,
              color: AppColors.deepGold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(Watch watch) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => addWatch(watch, widget.cartKey),
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: FittedBox(
                key: ValueKey(cartLabel(watch)),
                fit: BoxFit.scaleDown,
                child: Text(
                  cartLabel(watch),
                  maxLines: 1,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.5,
                    color: justAdded ? AppColors.deepGold : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// في آخر الصفحة: دعوة للقسم الثاني.
class _OtherCollection extends StatelessWidget {
  final WatchCollection collection;
  final ValueChanged<String> onOpen;

  const _OtherCollection({required this.collection, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final tag = 'banner-${collection.name}';

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onOpen(tag),
        child: FadeUp(
          child: GoldFrame(
            child: Column(
              children: [
                CollectionPhoto(
                  collection: collection,
                  height: 290,
                  heroTag: tag,
                ),
                const SizedBox(height: 16),
                Text(
                  collection.label,
                  style: const TextStyle(
                    fontFamily: AppFonts.serif,
                    fontWeight: FontWeight.w500,
                    fontSize: 38,
                    height: 1.1,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                const UnderlinedLink('Explore the collection'),
                const SizedBox(height: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
