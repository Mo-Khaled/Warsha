import 'package:flutter/material.dart';

class VehicleImageFallback extends StatelessWidget {
  final double iconSize;

  const VehicleImageFallback({super.key, this.iconSize = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F2937), Color(0xFF0F172A)],
        ),
      ),
      child: Icon(
        Icons.directions_car_filled_rounded,
        color: const Color(0xFF94A3B8),
        size: iconSize,
      ),
    );
  }
}
