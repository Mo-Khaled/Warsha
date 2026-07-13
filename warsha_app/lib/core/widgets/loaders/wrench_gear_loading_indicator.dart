import 'dart:math';

import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// Workshop-themed loader for booking-confirmation moments: a gear rotates
/// slowly while a wrench orbits around it. Distinct from the general-purpose
/// tire loader so booking screens read as "your request is being handled by
/// a workshop", not just "loading".
class WrenchGearLoadingIndicator extends StatefulWidget {
  final double size;
  final Color? color;

  const WrenchGearLoadingIndicator({
    super.key,
    this.size = 56,
    this.color,
  });

  @override
  State<WrenchGearLoadingIndicator> createState() =>
      _WrenchGearLoadingIndicatorState();
}

class _WrenchGearLoadingIndicatorState
    extends State<WrenchGearLoadingIndicator> with TickerProviderStateMixin {
  late final AnimationController _gearController;
  late final AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _gearController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2600),
    )..repeat();
    _orbitController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _gearController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.appColors.glowBlue;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_gearController, _orbitController]),
        builder: (context, _) => CustomPaint(
          painter: _WrenchGearPainter(
            gearTurn: _gearController.value,
            orbitTurn: _orbitController.value,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _WrenchGearPainter extends CustomPainter {
  final double gearTurn;
  final double orbitTurn;
  final Color color;

  _WrenchGearPainter({
    required this.gearTurn,
    required this.orbitTurn,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final gearRadius = size.shortestSide * 0.28;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(gearTurn * 2 * pi);
    _drawGear(canvas, gearRadius, color.withValues(alpha: 0.85));
    canvas.restore();

    // Wrench orbiting around the gear.
    final orbitRadius = size.shortestSide * 0.42;
    final orbitAngle = orbitTurn * 2 * pi;
    final wrenchCenter = center + Offset(cos(orbitAngle), sin(orbitAngle)) * orbitRadius;

    canvas.save();
    canvas.translate(wrenchCenter.dx, wrenchCenter.dy);
    canvas.rotate(orbitAngle + pi / 4);
    _drawWrench(canvas, size.shortestSide * 0.16, color);
    canvas.restore();
  }

  void _drawGear(Canvas canvas, double radius, Color gearColor) {
    final paint = Paint()..color = gearColor;
    canvas.drawCircle(Offset.zero, radius * 0.55, paint);

    final toothPaint = Paint()
      ..color = gearColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.32
      ..strokeCap = StrokeCap.round;
    const teeth = 8;
    for (var i = 0; i < teeth; i++) {
      final angle = (2 * pi / teeth) * i;
      final inner = Offset(cos(angle), sin(angle)) * radius * 0.55;
      final outer = Offset(cos(angle), sin(angle)) * radius;
      canvas.drawLine(inner, outer, toothPaint);
    }
  }

  void _drawWrench(Canvas canvas, double length, Color wrenchColor) {
    final paint = Paint()
      ..color = wrenchColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = length * 0.28
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-length * 0.6, 0),
      Offset(length * 0.6, 0),
      paint,
    );
    canvas.drawCircle(
      Offset(-length * 0.6, 0),
      length * 0.32,
      Paint()
        ..color = wrenchColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = length * 0.22,
    );
  }

  @override
  bool shouldRepaint(covariant _WrenchGearPainter oldDelegate) =>
      oldDelegate.gearTurn != gearTurn || oldDelegate.orbitTurn != orbitTurn;
}
