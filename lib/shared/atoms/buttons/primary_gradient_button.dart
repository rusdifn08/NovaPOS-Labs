import 'package:flutter/material.dart';
import '../../widgets/pro_ui.dart';

/// Atom tombol CTA utama (PRD §2A Gradient Form). Dibangun di atas
/// [GradientButton] agar mendapat hover glow, shimmer & press scale.
class PrimaryGradientButton extends StatelessWidget {
  const PrimaryGradientButton(
      {required this.label, required this.onPressed, this.icon, super.key});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => GradientButton(
        label: label,
        icon: icon,
        onPressed: onPressed,
        expanded: true,
      );
}
