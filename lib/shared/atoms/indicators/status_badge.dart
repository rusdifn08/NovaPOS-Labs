import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/pro_ui.dart';

/// Atom badge status (Stok Aman / Menipis / Habis, dll).
class StatusBadge extends StatelessWidget {
  const StatusBadge(
      {required this.label, this.color = AppColors.success, super.key});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) =>
      StatusPill(label: label, color: color, dense: true);
}
