import 'dart:convert';

/// PRD Modul 1 — Save/Recall Order (Hold Bill).
class HeldOrderItem {
  const HeldOrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String productName;
  final int quantity;
  final int unitPrice;

  int get lineTotal => quantity * unitPrice;

  Map<String, Object?> toJson() => {
        'product_id': productId,
        'name': productName,
        'qty': quantity,
        'price': unitPrice,
      };

  factory HeldOrderItem.fromJson(Map<String, Object?> j) => HeldOrderItem(
        productId: j['product_id'] as String,
        productName: j['name'] as String,
        quantity: j['qty'] as int,
        unitPrice: j['price'] as int,
      );
}

class HeldOrder {
  const HeldOrder({
    required this.id,
    required this.label,
    required this.items,
    required this.createdAt,
  });

  final String id;
  final String label;
  final List<HeldOrderItem> items;
  final DateTime createdAt;

  int get subtotal => items.fold(0, (s, i) => s + i.lineTotal);
  int get itemCount => items.fold(0, (s, i) => s + i.quantity);

  Map<String, Object?> toRow() => {
        'id': id,
        'label': label,
        'items_json': jsonEncode(items.map((i) => i.toJson()).toList()),
        'subtotal': subtotal,
        'created_at': createdAt.toIso8601String(),
      };

  factory HeldOrder.fromRow(Map<String, Object?> r) => HeldOrder(
        id: r['id'] as String,
        label: r['label'] as String,
        items: (jsonDecode(r['items_json'] as String) as List)
            .cast<Map<String, Object?>>()
            .map(HeldOrderItem.fromJson)
            .toList(),
        createdAt: DateTime.parse(r['created_at'] as String),
      );
}
