import 'watch.dart';

/// ساعة في السلة وكميتها.
class CartLine {
  final Watch watch;
  final int quantity;

  const CartLine({required this.watch, required this.quantity});

  int get totalCents => watch.priceCents * quantity;
}

/// بيانات التوصيل اللي يكتبها الزبون.
class DeliveryDetails {
  final String fullName;
  final String phone;
  final String city;
  final String address;

  const DeliveryDetails({
    required this.fullName,
    required this.phone,
    required this.city,
    required this.address,
  });
}

/// طلب محفوظ. الأسعار والصور نسخة من وقت الشراء.
class ShopOrder {
  final int id;
  final int totalCents;
  final DateTime createdAt;

  /// صورة لكل ساعة في الطلب.
  final List<String> images;

  /// عدد القطع كلها.
  final int count;

  const ShopOrder({
    required this.id,
    required this.totalCents,
    required this.createdAt,
    required this.images,
    required this.count,
  });

  /// الرقم اللي يشوفه الزبون: أول طلب 1001.
  int get number => 1000 + id;
}

String watchCountLabel(int count) => count == 1 ? '1 watch' : '$count watches';
