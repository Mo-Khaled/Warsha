import 'package:flutter/material.dart';

/// A rounded icon container with a duotone treatment — a large, faint copy
/// of the glyph sits behind a smaller full-color one over a soft diagonal
/// tint — instead of the flat single-alpha tinted box used everywhere by
/// default. Gives icon tiles some depth without sourcing a custom icon set.
class DuotoneIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconScale;

  const DuotoneIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconScale = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = size * iconScale;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: iconSize * 1.6, color: color.withValues(alpha: 0.15)),
          Icon(icon, size: iconSize, color: color),
        ],
      ),
    );
  }
}
