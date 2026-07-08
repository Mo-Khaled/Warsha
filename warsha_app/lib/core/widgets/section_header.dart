import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// An uppercase spaced section label used consistently throughout the app to
/// title groups of content (e.g. "QUICK ACTIONS", "BOOKING DETAILS").
class SectionHeader extends StatelessWidget {
  final String label;

  const SectionHeader({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textTertiary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }
}
