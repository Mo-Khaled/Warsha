import 'package:flutter/material.dart';

/// A CustomPainter that renders a subtle dot-grid texture for themed backgrounds.
class DotGridPainter extends CustomPainter {
  const DotGridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 24.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter oldDelegate) => color != oldDelegate.color;
}
