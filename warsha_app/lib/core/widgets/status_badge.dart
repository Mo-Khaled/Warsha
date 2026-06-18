import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color get _color => switch (status.toUpperCase()) {
        'PENDING' || 'WAITING' => AppColors.statusPending,
        'CONFIRMED' || 'APPROVED' => AppColors.statusConfirmed,
        'CANCELLED' => AppColors.statusCancelled,
        'REJECTED' => AppColors.statusRejected,
        'COMPLETED' => AppColors.statusCompleted,
        'IN_PROGRESS' => AppColors.statusInProgress,
        'SUSPENDED' => AppColors.error,
        _ => AppColors.textSecondary,
      };
}
