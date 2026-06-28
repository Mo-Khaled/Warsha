// ignore_for_file: deprecated_member_use
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// WarshaLogo
///
/// Renders the Warsha "W + wrench" logo.
/// Tries to load `assets/images/warsha_logo.png` first; falls back to a
/// painted vector version so it works before you add the asset.
///
/// Usage:
///   WarshaLogo(size: 120)
///
/// Setup (add to pubspec.yaml → flutter → assets):
///   - assets/images/
/// Then drop the PNG as assets/images/warsha_logo.png
class WarshaLogo extends StatelessWidget {
  final double size;
  final bool showBackground;

  const WarshaLogo({
    super.key,
    this.size = 80,
    this.showBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget logo = Image.asset(
      'assets/images/warsha_logo.jpeg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _FallbackLogo(size: size),
    );

    if (showBackground) {
      logo = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.all(size * 0.08),
        child: logo,
      );
    }

    return logo;
  }
}

/// Painted fallback — a "W" with a wrench accent, matching the real logo's
/// colour palette (#2563EB blue on white).
class _FallbackLogo extends StatelessWidget {
  final double size;
  const _FallbackLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _WarshaLogoPainter(),
    );
  }
}

class _WarshaLogoPainter extends CustomPainter {
  static const Color _blue = Color(0xFF2563EB);
  static const Color _lightBlue = Color(0xFF93C5FD);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final blueFill = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round;

    final speedLinePaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill;

    // ── Draw "W" shape ────────────────────────────────────────────────
    final wPath = Path();
    final left   = w * 0.08;
    final right  = w * 0.82;
    final top    = h * 0.18;
    final bottom = h * 0.78;
    final midX   = w * 0.45;
    final midDip = h * 0.58;
    final q1x    = w * 0.27;
    final q3x    = w * 0.63;

    // Outer W
    wPath.moveTo(left, top);
    wPath.lineTo(q1x, bottom);
    wPath.lineTo(midX, midDip);
    wPath.lineTo(q3x, bottom);
    wPath.lineTo(right, top);
    wPath.lineTo(right - w * 0.07, top);
    wPath.lineTo(q3x - w * 0.04, bottom - h * 0.05);
    wPath.lineTo(midX, midDip + h * 0.06);
    wPath.lineTo(q1x + w * 0.04, bottom - h * 0.05);
    wPath.lineTo(left + w * 0.07, top);
    wPath.close();
    canvas.drawPath(wPath, blueFill);

    // Inner stripe lines (white) for the double-line effect
    canvas.drawLine(
      Offset(left + w * 0.035, top + h * 0.03),
      Offset(q1x - w * 0.025, bottom - h * 0.06),
      strokePaint,
    );
    canvas.drawLine(
      Offset(q3x + w * 0.025, bottom - h * 0.06),
      Offset(right - w * 0.035, top + h * 0.03),
      strokePaint,
    );

    // ── Draw wrench (overlaid on right arm of W) ──────────────────────
    final wrenchCx = w * 0.67;
    final wrenchCy = h * 0.38;
    final headR    = w * 0.09;

    // Wrench head (ring)
    final headRing = Paint()
      ..color = _lightBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055;
    canvas.drawCircle(Offset(wrenchCx, wrenchCy), headR, headRing);

    // Wrench handle
    final angleDeg = 45.0;
    final angleRad = angleDeg * math.pi / 180;
    final handleEnd = Offset(
      wrenchCx + math.cos(angleRad + math.pi) * w * 0.28,
      wrenchCy + math.sin(angleRad + math.pi) * h * 0.28,
    );
    final handlePaint = Paint()
      ..color = _lightBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(wrenchCx, wrenchCy), handleEnd, handlePaint);

    // Wrench nut (small circle at handle end)
    canvas.drawCircle(handleEnd, w * 0.035,
        Paint()..color = _lightBlue..style = PaintingStyle.fill);

    // ── Speed lines (right side) ──────────────────────────────────────
    final lines = [
      [w * 0.86, h * 0.48, w * 0.12],
      [w * 0.89, h * 0.56, w * 0.09],
      [w * 0.86, h * 0.64, w * 0.07],
    ];
    for (final l in lines) {
      final lineRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(l[0], l[1] - h * 0.015, l[2], h * 0.022),
        Radius.circular(h * 0.011),
      );
      canvas.drawRRect(lineRect, speedLinePaint);
    }

    // ── Cloud bumps (bottom right) ────────────────────────────────────
    final cloudPaint = Paint()..color = _blue..style = PaintingStyle.fill;
    final cloudY = h * 0.79;
    final cloudCenters = [
      [w * 0.83, w * 0.04],
      [w * 0.88, w * 0.05],
      [w * 0.93, w * 0.038],
      [w * 0.98, w * 0.03],
    ];
    for (final c in cloudCenters) {
      canvas.drawCircle(Offset(c[0], cloudY), c[1], cloudPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


/// A rounded placeholder for hero/banner images (workshop cover, vehicle image, etc.)
class PlaceholderBanner extends StatelessWidget {
  final double width;
  final double height;
  final IconData icon;

  const PlaceholderBanner({
    super.key,
    required this.width,
    required this.height,
    this.icon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: const Color(0xFF9CA3AF), size: height * 0.35),
    );
  }
}


/// A circular avatar placeholder (for workshop/user avatars).
class PlaceholderAvatar extends StatelessWidget {
  final double size;
  final IconData icon;

  const PlaceholderAvatar({
    super.key,
    required this.size,
    this.icon = Icons.person_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFE5E7EB),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: const Color(0xFF9CA3AF), size: size * 0.55),
    );
  }
}
