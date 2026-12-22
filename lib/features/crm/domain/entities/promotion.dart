/// PRD Modul 4 — Mix & Match Promotions / Happy Hour.
enum PromoType { percentage, nominal, buyXGetY }

class Promotion {
  const Promotion({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    this.minPurchase = 0,
    this.active = true,
    this.startsAt,
    this.endsAt,
  });

  final String id;
  final String name;
  final PromoType type;
  final int value; // persen (0-100), nominal rupiah, atau jumlah gratis
  final int minPurchase;
  final bool active;
  final DateTime? startsAt;
  final DateTime? endsAt;

  bool get isLive {
    if (!active) return false;
    final now = DateTime.now();
    if (startsAt != null && now.isBefore(startsAt!)) return false;
    if (endsAt != null && now.isAfter(endsAt!)) return false;
    return true;
  }

  /// Hitung diskon rupiah untuk subtotal tertentu.
  int discountFor(int subtotal) {
    if (!isLive || subtotal < minPurchase) return 0;
    return switch (type) {
      PromoType.percentage => (subtotal * value / 100).round(),
      PromoType.nominal => value,
      PromoType.buyXGetY => 0, // dihitung di level item, bukan subtotal
    };
  }

  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'type': type.name,
        'value': value,
        'min_purchase': minPurchase,
        'active': active ? 1 : 0,
        'starts_at': startsAt?.toIso8601String(),
        'ends_at': endsAt?.toIso8601String(),
      };

  factory Promotion.fromRow(Map<String, Object?> r) => Promotion(
        id: r['id'] as String,
        name: r['name'] as String,
        type: PromoType.values.firstWhere(
          (t) => t.name == r['type'],
          orElse: () => PromoType.percentage,
        ),
        value: (r['value'] as int?) ?? 0,
        minPurchase: (r['min_purchase'] as int?) ?? 0,
        active: (r['active'] as int?) == 1,
        startsAt: r['starts_at'] != null
            ? DateTime.tryParse(r['starts_at'] as String)
            : null,
        endsAt: r['ends_at'] != null
            ? DateTime.tryParse(r['ends_at'] as String)
            : null,
      );
}
