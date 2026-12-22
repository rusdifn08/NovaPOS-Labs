/// PRD Modul 2 — Bill of Materials / Dynamic Recipe.
/// 1 produk akhir memotong stok N bahan baku per gramasi.
class BomComponent {
  const BomComponent({
    required this.ingredientId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.unitCost = 0,
  });

  final String ingredientId;
  final String ingredientName;
  final double quantity; // mis. 50 (gram daging)
  final String unit; // gram, ml, pcs
  final int unitCost; // harga per unit bahan

  /// Biaya bahan per porsi produk akhir.
  double get costPerPortion => quantity * unitCost;

  Map<String, Object?> toRow(String productId) => {
        'id': '$productId-$ingredientId',
        'product_id': productId,
        'ingredient_id': ingredientId,
        'quantity': quantity,
        'unit': unit,
      };
}
