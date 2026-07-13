import 'dart:math';

import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// A lightweight, continuously-spinning tire/wheel used as the app's
/// general-purpose loading indicator. No progress percentage ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â it's meant
/// to instantly feel automotive without slowing perceived load time.
class TireLoadingIndicator extends StatefulWidget {
  final double size;
  final Color? color;

  const TireLoadingIndicator({
    super.key,
    this.size = 36,
    this.color,
  });

  @override
  State<TireLoadingIndicator> createState() => _TireLoadingIndicatorState();
}

class _TireLoadingIndicatorState extends State<TireLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.appColors.glowBlue;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Transform.rotate(
          angle: _controller.value * 2 * pi,
          child: CustomPaint(
            painter: _TirePainter(color: color),
          ),
        ),
      ),
    );
  }
}

class _TirePainter extends CustomPainter {
  final Color color;

  _TirePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    final treadPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.32
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - treadPaint.strokeWidth / 2, treadPaint);

    final spokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.16
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 5; i++) {
      final angle = (2 * pi / 5) * i;
      final inner = center + Offset(cos(angle), sin(angle)) * (radius * 0.15);
      final outer = center + Offset(cos(angle), sin(angle)) * (radius * 0.55);
      canvas.drawLine(inner, outer, spokePaint);
    }

    canvas.drawCircle(center, radius * 0.15, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TirePainter oldDelegate) =>
      oldDelegate.color != color;
}
