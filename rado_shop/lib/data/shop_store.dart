import 'package:flutter/widgets.dart';

import '../core/watch_photos.dart';
import 'account.dart';
import 'admin_data.dart';
import 'app_database.dart';
import 'order.dart';
import 'watch.dart';

enum ShopStatus { loading, ready, failed }

/// حالة المتجر. الصفحات تقرا منه، وهو الوحيد اللي يكلم قاعدة البيانات.
class ShopStore extends ChangeNotifier {
  final AppDatabase _db;

  ShopStore([AppDatabase? db]) : _db = db ?? AppDatabase.instance;

  ShopStatus _status = ShopStatus.loading;

  /// كل الساعات، والمتجر يعرض [watches] بس.
  List<Watch> _all = const [];
  List<Watch> _watches = const [];
  Set<int> _favorites = {};
  Map<int, int> _cart = {};
  Account? _account;
  Future<void>? _loading;

  ShopStatus get status => _status;
  List<Watch> get watches => _watches;
  List<Watch> get allWatches => _all;

  /// null لو ما فيش حساب مفتوح.
  Account? get account => _account;

  Watch? get featured {
    for (final watch in _watches) {
      if (watch.isFeatured) return watch;
    }
    return _watches.isEmpty ? null : _watches.first;
  }

  List<Watch> collection(WatchCollection collection) =>
      _watches.where((w) => w.collection == collection).toList();

  /// الساعة المميزة في صفحة القسم.
  Watch? lead(WatchCollection collection) {
    for (final watch in _watches) {
      if (watch.collection == collection && watch.isLead) return watch;
    }
    return null;
  }

  /// بترتيب إضافتها.
  List<Watch> get favorites => _byIds(_favorites);

  List<Watch> _byIds(Iterable<int> ids) {
    final all = {for (final watch in _watches) watch.id: watch};
    return [
      for (final id in ids)
        ?all[id],
    ];
  }

  Future<List<Watch>> search(String query) async =>
      _byIds(await _db.searchIds(query));

  bool isFavorite(Watch watch) => _favorites.contains(watch.id);
  bool isInCart(Watch watch) => _cart.containsKey(watch.id);
  int get cartCount => _cart.values.fold(0, (sum, quantity) => sum + quantity);

  /// سعر التوصيل بالسنتيم. صفر يعني مجاني.
  static const int deliveryCents = 0;

  List<CartLine> get cart => [
        for (final watch in _byIds(_cart.keys))
          CartLine(watch: watch, quantity: _cart[watch.id]!),
      ];

  int get subtotalCents => cart.fold(0, (sum, line) => sum + line.totalCents);
  int get totalCents => subtotalCents + deliveryCents;

  /// آمنة لو انطلبت أكثر من مرة: التحميل يصير مرة واحدة في نفس الوقت.
  Future<void> load() => _loading ??= _load().whenComplete(() {
        _loading = null;
      });

  Future<void> _load() async {
    if (_status != ShopStatus.ready) {
      _status = ShopStatus.loading;
      notifyListeners();
    }
    try {
      final watches = await _db.watches();
      final favorites = await _db.favoriteIds();
      final cart = await _db.cart();
      final account = await _db.currentAccount();
      _account = account;
      _all = watches;
      _watches = watches.where((watch) => watch.isVisible).toList();
      _favorites = favorites;
      _cart = cart;
      _status = ShopStatus.ready;
    } catch (error) {
      debugPrint('Shop load failed: $error');
      _status = ShopStatus.failed;
    }
    notifyListeners();
  }

  /// ترجع false لو ما انحفظش التغيير.
  Future<bool> toggleFavorite(Watch watch) async {
    final favorite = !_favorites.contains(watch.id);
    // نبدلوا الشاشة فوراً، ونرجعوها لو فشل الحفظ
    _applyFavorite(watch.id, favorite);
    try {
      await _db.setFavorite(watch.id, favorite: favorite);
      return true;
    } catch (error) {
      debugPrint('Favorite failed: $error');
      _applyFavorite(watch.id, !favorite);
      return false;
    }
  }

  void _applyFavorite(int id, bool favorite) {
    favorite ? _favorites.add(id) : _favorites.remove(id);
    notifyListeners();
  }

  /// ترجع false لو ما انضافتش الساعة.
  Future<bool> addToCart(Watch watch) =>
      setQuantity(watch, (_cart[watch.id] ?? 0) + 1);

  /// ترجع false لو ما انحفظش التغيير. صفر يحذف الساعة.
  Future<bool> setQuantity(Watch watch, int quantity) async {
    if (quantity <= 0) {
      _cart.remove(watch.id);
    } else {
      _cart[watch.id] = quantity;
    }
    notifyListeners();
    try {
      await _db.setCartQuantity(watch.id, quantity);
      return true;
    } catch (error) {
      debugPrint('Cart update failed: $error');
      // نرجعوا للي محفوظ فعلاً
      await load();
      return false;
    }
  }

  /// ترجع false لو فشل الحفظ، والسلة تبقى زي ما هي. الشراء لازمله حساب.
  Future<bool> placeOrder(DeliveryDetails delivery) async {
    final account = _account;
    if (account == null) return false;
    try {
      await _db.placeOrder(
        userId: account.id,
        delivery: delivery,
        deliveryCents: deliveryCents,
      );
    } catch (error) {
      debugPrint('Place order failed: $error');
      return false;
    }
    // السلة فضت والعنوان الجديد انحفظ في الحساب
    await load();
    return true;
  }

  Future<List<ShopOrder>> orders() async {
    final account = _account;
    return account == null ? const [] : _db.orders(account.id);
  }

  // ------------------------------- الأدمن -------------------------------

  void _requireAdmin() {
    if (_account?.isAdmin != true) throw StateError('Admin only');
  }

  Future<bool> updateWatch(
    Watch watch, {
    required int priceCents,
    required bool isVisible,
    required bool isFeatured,
  }) async {
    try {
      _requireAdmin();
      await _db.updateWatch(
        watch.id,
        priceCents: priceCents,
        isVisible: isVisible,
        isFeatured: isFeatured,
      );
    } catch (error) {
      debugPrint('Update watch failed: $error');
      return false;
    }
    await load();
    return true;
  }

  /// [replacing] فاضي يعني ساعة جديدة.
  Future<SaveWatchResult> saveWatch(
    WatchDraft draft, {
    Watch? replacing,
  }) async {
    final isNewPhoto = draft.photo != replacing?.image;
    String? kept;
    try {
      _requireAdmin();
      if (isNewPhoto) kept = await WatchPhotos.keep(draft.photo);
      final saved = await _db.saveWatch(
        draft.withPhoto(kept ?? draft.photo),
        id: replacing?.id,
      );
      if (!saved) {
        if (kept != null) await _cleanPhoto(kept);
        return SaveWatchResult.referenceTaken;
      }
    } catch (error) {
      debugPrint('Save watch failed: $error');
      if (kept != null) await _cleanPhoto(kept);
      return SaveWatchResult.failed;
    }
    if (isNewPhoto && replacing != null) await _cleanPhoto(replacing.image);
    await load();
    return SaveWatchResult.ok;
  }

  Future<bool> deleteWatch(Watch watch) async {
    try {
      _requireAdmin();
      await _db.deleteWatch(watch.id);
    } catch (error) {
      debugPrint('Delete watch failed: $error');
      return false;
    }
    await _cleanPhoto(watch.image);
    await load();
    return true;
  }

  /// صورة زايدة ما تفشلش العملية.
  Future<void> _cleanPhoto(String path) async {
    try {
      if (!await _db.isPhotoUsed(path)) await WatchPhotos.discard(path);
    } catch (error) {
      debugPrint('Photo cleanup failed: $error');
    }
  }

  // الحروف الكبيرة والمسافات ما تفرقش في الإيميل
  static String _cleanEmail(String email) => email.trim().toLowerCase();

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final account = await _db.register(
        fullName: fullName.trim(),
        email: _cleanEmail(email),
        phone: phone.trim(),
        password: password,
      );
      if (account == null) return AuthResult.emailTaken;
      _useAccount(account);
      return AuthResult.ok;
    } catch (error) {
      debugPrint('Register failed: $error');
      return AuthResult.failed;
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final account = await _db.signIn(_cleanEmail(email), password);
      if (account == null) return AuthResult.wrongDetails;
      _useAccount(account);
      return AuthResult.ok;
    } catch (error) {
      debugPrint('Sign in failed: $error');
      return AuthResult.failed;
    }
  }

  void _useAccount(Account account) {
    _account = account;
    notifyListeners();
  }

  Future<bool> signOut() async {
    try {
      await _db.signOut();
    } catch (error) {
      debugPrint('Sign out failed: $error');
      return false;
    }
    _account = null;
    notifyListeners();
    return true;
  }
}

/// يوصل [ShopStore] لكل الصفحات.
class ShopScope extends InheritedNotifier<ShopStore> {
  const ShopScope({
    super.key,
    required ShopStore store,
    required super.child,
  }) : super(notifier: store);

  /// للبناء: الصفحة تتحدث مع أي تغيير.
  static ShopStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShopScope>()!.notifier!;

  /// للأوامر داخل الأزرار: بدون متابعة التغييرات.
  static ShopStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShopScope>()!.notifier!;
}
