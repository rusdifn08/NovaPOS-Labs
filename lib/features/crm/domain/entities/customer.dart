/// PRD Modul 4 — CRM: Customer Tiering & Offline Points Loyalty.
enum CustomerTier { reguler, silver, vip, reseller }

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.tier = CustomerTier.reguler,
    this.points = 0,
    this.totalSpend = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final CustomerTier tier;
  final int points;
  final int totalSpend;

  /// Diskon otomatis berdasarkan tier (Dynamic Pricing System).
  double get tierDiscount => switch (tier) {
        CustomerTier.reguler => 0,
        CustomerTier.silver => 0.02,
        CustomerTier.vip => 0.05,
        CustomerTier.reseller => 0.10,
      };

  String get tierLabel => switch (tier) {
        CustomerTier.reguler => 'Reguler',
        CustomerTier.silver => 'Silver',
        CustomerTier.vip => 'VIP',
        CustomerTier.reseller => 'Reseller',
      };

  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'tier': tier.name,
        'points': points,
        'total_spend': totalSpend,
        'created_at': DateTime.now().toIso8601String(),
      };

  factory Customer.fromRow(Map<String, Object?> r) => Customer(
        id: r['id'] as String,
        name: r['name'] as String,
        phone: (r['phone'] as String?) ?? '',
        email: (r['email'] as String?) ?? '',
        tier: CustomerTier.values.firstWhere(
          (t) => t.name == r['tier'],
          orElse: () => CustomerTier.reguler,
        ),
        points: (r['points'] as int?) ?? 0,
        totalSpend: (r['total_spend'] as int?) ?? 0,
      );

  Customer copyWith({int? points, int? totalSpend, CustomerTier? tier}) =>
      Customer(
        id: id,
        name: name,
        phone: phone,
        email: email,
        tier: tier ?? this.tier,
        points: points ?? this.points,
        totalSpend: totalSpend ?? this.totalSpend,
      );
}
