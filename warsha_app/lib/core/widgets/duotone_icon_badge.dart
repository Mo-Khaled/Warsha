import 'package:flutter/material.dart';

/// A rounded icon container: a crisp, full-color glyph over a soft diagonal
/// tint with a subtle tinted border. Gives icon tiles some depth without the
/// glow/halo of a ghost glyph behind them.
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
      child: Center(child: Icon(icon, size: iconSize, color: color)),
    );
  }
}
