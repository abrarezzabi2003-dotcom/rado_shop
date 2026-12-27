/// قسم الساعة: رجالي أو نسائي.
enum WatchCollection {
  men('Men', 'assets/images/collection_men.jpg'),
  women('Women', 'assets/images/collection_women.jpg');

  final String label;
  final String photo;
  const WatchCollection(this.label, this.photo);
}

/// ساعة واحدة كما هي محفوظة في جدول products.
class Watch {
  final int id;
  final String reference;
  final String name;
  final String details;
  final WatchCollection collection;

  /// السعر بالسنتيم: 230000 تعني 2,300 فرنك. الأعداد الصحيحة تمنع أخطاء الكسور.
  final int priceCents;
  final String image;
  final bool isFeatured;

  /// البطاقة الكبيرة في أول صفحة قسمها.
  final bool isLead;

  /// الأدمن يقدر يخفيها من المتجر بدون حذفها.
  final bool isVisible;

  const Watch({
    required this.id,
    required this.reference,
    required this.name,
    required this.details,
    required this.collection,
    required this.priceCents,
    required this.image,
    required this.isFeatured,
    required this.isLead,
    required this.isVisible,
  });

  factory Watch.fromRow(Map<String, Object?> row) => Watch(
        id: row['id']! as int,
        reference: row['reference']! as String,
        name: row['name']! as String,
        details: row['details']! as String,
        collection: WatchCollection.values.byName(row['collection']! as String),
        priceCents: row['price_cents']! as int,
        image: row['image']! as String,
        isFeatured: row['is_featured'] == 1,
        isLead: row['is_lead'] == 1,
        isVisible: row['is_visible'] == 1,
      );

  /// ملف ظل جاهز لصور التطبيق، أو null للصور اللي ضافها الأدمن.
  String? get shadow => image.startsWith('assets/')
      ? image.replaceFirst('/watches/', '/shadows/')
      : null;

  String get priceLabel => formatPrice(priceCents);
}

/// 230000 -> CHF 2,300
String formatPrice(int cents) {
  final whole = (cents ~/ 100).toString();
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  final rest = cents % 100;
  final tail = rest == 0 ? '' : '.${rest.toString().padLeft(2, '0')}';
  return 'CHF $grouped$tail';
}

/// 230000 -> 2,300
String priceText(int cents) => formatPrice(cents).substring(4);

/// "2,450" أو "2450.50" إلى سنتيم، أو null لو الكتابة غلط.
int? parsePrice(String? text) {
  final match = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$')
      .firstMatch((text ?? '').replaceAll(',', '').trim());
  if (match == null) return null;
  final cents = int.parse(match[1]!) * 100 +
      int.parse((match[2] ?? '').padRight(2, '0'));
  return cents == 0 ? null : cents;
}
