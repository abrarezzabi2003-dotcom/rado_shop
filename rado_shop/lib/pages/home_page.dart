import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/watch.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/cart_button.dart';
import '../widgets/brand_title.dart';
import '../widgets/collections_section.dart';
import '../widgets/feature_section.dart';
import '../widgets/film_hero.dart';
import 'app_navigation.dart';
import 'collection_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey _collectionsKey = GlobalKey();

  double _heroHeight = 0;

  /// الشريط العلوي شفاف فوق الفيديو، وعاجي بعده.
  bool _solidBar = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final solid = _scroll.offset > _heroHeight - 190;
      if (solid != _solidBar) setState(() => _solidBar = solid);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openCollection(WatchCollection collection) {
    Navigator.push(
      context,
      CollectionPage.route(
        context,
        collection: collection,
        heroTag: CollectionsSection.heroTag(collection),
      ),
    );
  }

  void _onBarTap(int index) {
    if (index == 0) {
      _scrollTo(0);
      return;
    }
    if (index == 1) {
      _showCollections();
      return;
    }
    AppNavigation.openTab(context, index);
  }

  /// زر الساعات ينزل لقسم الرجال والنساء.
  void _showCollections() {
    final box = _collectionsKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final bar = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final top = _scroll.offset + box.localToGlobal(Offset.zero).dy - bar;
    _scrollTo(top.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  void _scrollTo(double offset) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(offset);
      return;
    }
    _scroll.animateTo(
      offset,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: _appBar(),
      bottomNavigationBar: AppBottomBar(current: 0, onSelect: _onBarTap),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _heroHeight = math.max(480, constraints.maxHeight);

          return SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                FilmHero(
                  height: _heroHeight,
                  scroll: _scroll,
                  onDiscover: () => _scrollTo(_heroHeight - 180),
                ),
                FeatureSection(cartKey: _cartKey),
                CollectionsSection(
                  key: _collectionsKey,
                  onOpen: _openCollection,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _solidBar ? 1 : 0),
        duration: const Duration(milliseconds: 260),
        builder: (context, solid, _) {
          final color =
              Color.lerp(AppColors.background, AppColors.ink, solid)!;
          final overlay = _solidBar
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light;

          return AppBar(
            automaticallyImplyLeading: false,
            systemOverlayStyle: overlay.copyWith(
              statusBarColor: Colors.transparent,
            ),
            backgroundColor: AppColors.background.withValues(alpha: solid),
            surfaceTintColor: Colors.transparent,
            foregroundColor: color,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            shape: Border(
              bottom: BorderSide(
                color: AppColors.border.withValues(alpha: solid),
              ),
            ),
            leading: IconButton(
              tooltip: 'Search',
              icon: const Icon(CupertinoIcons.search),
              onPressed: () => AppNavigation.openSearch(context),
            ),
            title: BrandTitle(color: color),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CartButton(
                  key: _cartKey,
                  onPressed: () => AppNavigation.openCart(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
