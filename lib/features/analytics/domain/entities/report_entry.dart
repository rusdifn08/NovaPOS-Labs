/// PRD Modul 7 — Analytics: struktur data untuk grafik & heatmap offline.
class SalesPoint {
  const SalesPoint(this.label, this.value);
  final String label;
  final double value;
}

class HeatmapCell {
  const HeatmapCell({
    required this.day,
    required this.hour,
    required this.intensity,
  });

  final int day; // 0=Sen .. 6=Min
  final int hour; // 0-23
  final double intensity; // 0.0 - 1.0
}

class ProductMovement {
  const ProductMovement({
    required this.productName,
    required this.soldQty,
    required this.stock,
  });

  final String productName;
  final int soldQty;
  final int stock;

  bool get isFastMoving => soldQty > 20;
  bool get isSlowMoving => soldQty < 3 && stock > 10;
}
