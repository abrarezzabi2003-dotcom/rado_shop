import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'account.dart';
import 'admin_data.dart';
import 'order.dart';
import 'seed_watches.dart';
import 'watch.dart';

/// قاعدة بيانات المتجر (sqflite). كل أوامر SQL في الملف هذا فقط.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String _fileName = 'rado_shop.db';
  static const int _version = 1;

  Future<Database>? _opening;

  /// تتفتح مرة واحدة، ولو فشلت نقدروا نعاودوا المحاولة.
  Future<Database> get _database => _opening ??= _open().catchError(
        (Object error, StackTrace stackTrace) {
          _opening = null;
          Error.throwWithStackTrace(error, stackTrace);
        },
      );

  Future<Database> _open() async => openDatabase(
        p.join(await getDatabasesPath(), _fileName),
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      );

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reference TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        details TEXT NOT NULL,
        collection TEXT NOT NULL CHECK (collection IN ('men', 'women')),
        price_cents INTEGER NOT NULL CHECK (price_cents > 0),
        image TEXT NOT NULL,
        is_featured INTEGER NOT NULL DEFAULT 0,
        is_lead INTEGER NOT NULL DEFAULT 0,
        is_visible INTEGER NOT NULL DEFAULT 1,
        position INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        product_id INTEGER PRIMARY KEY
          REFERENCES products (id) ON DELETE CASCADE,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE cart_items (
        product_id INTEGER PRIMARY KEY
          REFERENCES products (id) ON DELETE CASCADE,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        created_at TEXT NOT NULL
      )
    ''');
    // نسخة تجريبية: كلمة السر محفوظة كنص عادي
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        city TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT '',
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'customer'
          CHECK (role IN ('customer', 'admin')),
        created_at TEXT NOT NULL
      )
    ''');
    // سطر واحد فقط: الحساب المفتوح توا في الهاتف
    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL
          REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL
          REFERENCES users (id) ON DELETE CASCADE,
        full_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        city TEXT NOT NULL,
        address TEXT NOT NULL,
        total_cents INTEGER NOT NULL CHECK (total_cents >= 0),
        created_at TEXT NOT NULL
      )
    ''');
    // نسخة من الساعة وقت الشراء، فلو تغير سعرها أو انحذفت الطلب يبقى كامل
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL
          REFERENCES orders (id) ON DELETE CASCADE,
        product_id INTEGER
          REFERENCES products (id) ON DELETE SET NULL,
        name TEXT NOT NULL,
        reference TEXT NOT NULL,
        image TEXT NOT NULL,
        price_cents INTEGER NOT NULL,
        quantity INTEGER NOT NULL CHECK (quantity > 0)
      )
    ''');

    final batch = db.batch();
    for (final watch in seedWatches) {
      batch.insert('products', watch);
    }
    // حساب الأدمن التجريبي، يدخل من نفس صفحة الدخول
    batch.insert('users', {
      'full_name': 'Boutique',
      'email': 'admin@rado.test',
      'phone': '091 000 0000',
      'password': 'admin123',
      'role': 'admin',
      'created_at': _now(),
    });
    await batch.commit(noResult: true);
  }

  static String _now() => DateTime.now().toUtc().toIso8601String();

  // ------------------------------ الساعات ------------------------------

  Future<List<Watch>> watches() async {
    final db = await _database;
    final rows = await db.query('products', orderBy: 'position');
    return rows.map(Watch.fromRow).toList();
  }

  /// كل كلمة لازم تكون في الاسم أو الوصف أو الرقم المرجعي أو القسم.
  Future<List<int>> searchIds(String query) async {
    final words = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.isEmpty);
    if (words.isEmpty) return const [];

    final where = <String>[];
    final args = <Object?>[];
    for (final word in words) {
      // % و _ لهم معنى خاص في LIKE، فنعاملوهم كحروف عادية
      final escaped =
          word.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
      final like = '%$escaped%';
      where.add(
        "(name LIKE ? ESCAPE '\\' OR details LIKE ? ESCAPE '\\' "
        "OR reference LIKE ? ESCAPE '\\' OR collection = ?)",
      );
      args.addAll([like, like, like, word]);
    }

    final db = await _database;
    final rows = await db.query(
      'products',
      columns: ['id'],
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'position',
    );
    return [for (final row in rows) row['id']! as int];
  }

  // ------------------------------ المفضلة ------------------------------

  Future<Set<int>> favoriteIds() async {
    final db = await _database;
    final rows = await db.query('favorites', orderBy: 'created_at');
    return {for (final row in rows) row['product_id']! as int};
  }

  Future<void> setFavorite(int productId, {required bool favorite}) async {
    final db = await _database;
    if (favorite) {
      await db.insert(
        'favorites',
        {'product_id': productId, 'created_at': _now()},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'favorites',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    }
  }

  // ------------------------------- السلة -------------------------------

  /// رقم الساعة وكميتها، بترتيب إضافتها.
  Future<Map<int, int>> cart() async {
    final db = await _database;
    final rows = await db.query('cart_items', orderBy: 'created_at');
    return {
      for (final row in rows)
        row['product_id']! as int: row['quantity']! as int,
    };
  }

  /// صفر يعني حذف الساعة من السلة.
  Future<void> setCartQuantity(int productId, int quantity) async {
    final db = await _database;
    if (quantity <= 0) {
      await db.delete(
        'cart_items',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
      return;
    }
    await db.transaction((txn) async {
      final updated = await txn.update(
        'cart_items',
        {'quantity': quantity},
        where: 'product_id = ?',
        whereArgs: [productId],
      );
      if (updated == 0) {
        await txn.insert('cart_items', {
          'product_id': productId,
          'quantity': quantity,
          'created_at': _now(),
        });
      }
    });
  }

  // ------------------------------ الطلبات ------------------------------

  /// تحول السلة لطلب وتفرغها، كلها مع بعض: يا تنجح كاملة يا ما يتغير شيء.
  Future<int> placeOrder({
    required int userId,
    required DeliveryDetails delivery,
    required int deliveryCents,
  }) async {
    final db = await _database;
    return db.transaction((txn) async {
      final lines = await txn.rawQuery(
        'SELECT products.id, products.name, products.reference, '
        'products.image, products.price_cents, cart_items.quantity '
        'FROM cart_items '
        'JOIN products ON products.id = cart_items.product_id '
        'ORDER BY cart_items.created_at',
      );
      if (lines.isEmpty) throw StateError('The cart is empty');

      var total = deliveryCents;
      for (final line in lines) {
        total += (line['price_cents']! as int) * (line['quantity']! as int);
      }

      final orderId = await txn.insert('orders', {
        'user_id': userId,
        'full_name': delivery.fullName,
        'phone': delivery.phone,
        'city': delivery.city,
        'address': delivery.address,
        'total_cents': total,
        'created_at': _now(),
      });
      for (final line in lines) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': line['id'],
          'name': line['name'],
          'reference': line['reference'],
          'image': line['image'],
          'price_cents': line['price_cents'],
          'quantity': line['quantity'],
        });
      }
      // العنوان ينحفظ في الحساب للطلب الجاي
      await txn.update(
        'users',
        {
          'phone': delivery.phone,
          'city': delivery.city,
          'address': delivery.address,
        },
        where: 'id = ?',
        whereArgs: [userId],
      );
      await txn.delete('cart_items');
      return orderId;
    });
  }

  /// طلبات الحساب، الجديد أولاً.
  Future<List<ShopOrder>> orders(int userId) async {
    final db = await _database;
    final rows = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    final itemRows = await db.rawQuery(
      'SELECT order_items.order_id, order_items.image, order_items.quantity '
      'FROM order_items JOIN orders ON orders.id = order_items.order_id '
      'WHERE orders.user_id = ? ORDER BY order_items.id',
      [userId],
    );
    return [
      for (final row in rows)
        _order(row, [
          for (final item in itemRows)
            if (item['order_id'] == row['id']) item,
        ]),
    ];
  }

  static ShopOrder _order(
    Map<String, Object?> row,
    List<Map<String, Object?>> items,
  ) =>
      ShopOrder(
        id: row['id']! as int,
        totalCents: row['total_cents']! as int,
        createdAt: DateTime.parse(row['created_at']! as String).toLocal(),
        images: [for (final item in items) item['image']! as String],
        count: items.fold(0, (sum, item) => sum + (item['quantity']! as int)),
      );

  // ------------------------------- الأدمن -------------------------------

  Future<void> updateWatch(
    int productId, {
    required int priceCents,
    required bool isVisible,
    required bool isFeatured,
  }) async {
    final db = await _database;
    await db.transaction((txn) async {
      if (isFeatured) {
        // ساعة مميزة واحدة فقط في الرئيسية
        await txn.update('products', {'is_featured': 0});
      }
      await txn.update(
        'products',
        {
          'price_cents': priceCents,
          'is_visible': isVisible ? 1 : 0,
          'is_featured': isFeatured ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: [productId],
      );
      if (!isVisible) {
        // ما ينفعش يشري ساعة ما عادش يشوفها
        await txn.delete(
          'cart_items',
          where: 'product_id = ?',
          whereArgs: [productId],
        );
      }
    });
  }

  /// [id] فاضي يعني ساعة جديدة. ترجع false لو الرقم المرجعي مستعمل.
  Future<bool> saveWatch(WatchDraft draft, {int? id}) async {
    final db = await _database;
    return db.transaction((txn) async {
      final same = await txn.query(
        'products',
        columns: ['id'],
        where: 'reference = ? AND id != ?',
        whereArgs: [draft.reference, id ?? 0],
      );
      if (same.isNotEmpty) return false;

      final values = <String, Object?>{
        'name': draft.name,
        'reference': draft.reference,
        'details': draft.details,
        'collection': draft.collection.name,
        'price_cents': draft.priceCents,
        'image': draft.photo,
      };
      if (id != null) {
        await txn.update(
          'products',
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
        return true;
      }
      // الجديدة تطلع أول ساعة
      final first = await txn.rawQuery(
        'SELECT COALESCE(MIN(position), 1) AS first FROM products',
      );
      await txn.insert('products', {
        ...values,
        'position': (first.first['first']! as int) - 1,
      });
      return true;
    });
  }

  /// تنحذف معاها من المفضلة والسلة، والطلبات القديمة تبقى كاملة.
  Future<void> deleteWatch(int id) async {
    final db = await _database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// الصورة ممكن تكون مازالت في طلب قديم.
  Future<bool> isPhotoUsed(String path) async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT EXISTS (SELECT 1 FROM products WHERE image = ?) '
      'OR EXISTS (SELECT 1 FROM order_items WHERE image = ?) AS used',
      [path, path],
    );
    return rows.first['used'] == 1;
  }

  // ------------------------------ الحسابات ------------------------------

  /// الحساب المفتوح في الهاتف، أو null.
  Future<Account?> currentAccount() async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT users.* FROM users JOIN session ON session.user_id = users.id',
    );
    return rows.isEmpty ? null : Account.fromRow(rows.first);
  }

  /// ترجع null لو الإيميل مسجل من قبل.
  Future<Account?> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final db = await _database;
    return db.transaction((txn) async {
      final taken = await txn.query(
        'users',
        columns: ['id'],
        where: 'email = ?',
        whereArgs: [email],
      );
      if (taken.isNotEmpty) return null;

      final id = await txn.insert('users', {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'created_at': _now(),
      });
      await _openSession(txn, id);
      final rows = await txn.query('users', where: 'id = ?', whereArgs: [id]);
      return Account.fromRow(rows.first);
    });
  }

  /// ترجع null لو الإيميل أو كلمة السر غلط.
  Future<Account?> signIn(String email, String password) async {
    final db = await _database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (rows.isEmpty) return null;
    final account = Account.fromRow(rows.first);
    await _openSession(db, account.id);
    return account;
  }

  Future<void> _openSession(DatabaseExecutor db, int userId) => db.insert(
        'session',
        {'id': 1, 'user_id': userId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> signOut() async {
    final db = await _database;
    await db.delete('session');
  }
}
