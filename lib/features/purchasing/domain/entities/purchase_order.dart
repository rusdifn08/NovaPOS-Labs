/// PRD Modul 2 — Suppliers, Purchase Order & Goods Receipt (GRN).
class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.address = '',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;

  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'created_at': DateTime.now().toIso8601String(),
      };

  factory Supplier.fromRow(Map<String, Object?> r) => Supplier(
        id: r['id'] as String,
        name: r['name'] as String,
        phone: (r['phone'] as String?) ?? '',
        email: (r['email'] as String?) ?? '',
        address: (r['address'] as String?) ?? '',
      );
}

enum PoStatus { draft, ordered, received, cancelled }

class PurchaseOrder {
  const PurchaseOrder({
    required this.id,
    required this.supplierId,
    required this.items,
    this.status = PoStatus.draft,
    DateTime? orderedAt,
    this.receivedAt,
  }) : orderedAt = orderedAt ?? const _Unset();

  final String id;
  final String supplierId;
  final List<PoItem> items;
  final PoStatus status;
  final Object? orderedAt; // DateTime | _Unset
  final DateTime? receivedAt;

  int get total => items.fold(0, (sum, i) => sum + i.lineTotal);

  String get statusLabel => switch (status) {
        PoStatus.draft => 'Draf',
        PoStatus.ordered => 'Dipesan',
        PoStatus.received => 'Diterima',
        PoStatus.cancelled => 'Batal',
      };
}

class _Unset {
  const _Unset();
}

class PoItem {
  const PoItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitCost,
    this.receivedQty = 0,
  });

  final String productId;
  final String productName;
  final int quantity;
  final int unitCost;
  final int receivedQty;

  int get lineTotal => quantity * unitCost;
  bool get fullyReceived => receivedQty >= quantity;
}
