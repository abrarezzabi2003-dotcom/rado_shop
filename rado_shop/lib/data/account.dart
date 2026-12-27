/// حساب الزبون كما هو محفوظ في جدول users، بدون كلمة السر.
class Account {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String address;
  final DateTime createdAt;
  final bool isAdmin;

  const Account({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.address,
    required this.createdAt,
    required this.isAdmin,
  });

  factory Account.fromRow(Map<String, Object?> row) => Account(
        id: row['id']! as int,
        fullName: row['full_name']! as String,
        email: row['email']! as String,
        phone: row['phone']! as String,
        city: row['city']! as String,
        address: row['address']! as String,
        createdAt: DateTime.parse(row['created_at']! as String).toLocal(),
        isAdmin: row['role'] == 'admin',
      );
}

enum AuthResult { ok, emailTaken, wrongDetails, failed }
