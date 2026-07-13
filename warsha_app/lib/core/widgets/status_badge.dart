import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    final label = _localizedStatus(context);
    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: ExcludeSemantics(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _localizedStatus(BuildContext context) {
    final l10n = S.of(context)!;
    return switch (status.toUpperCase()) {
      'PENDING' => l10n.pending,
      'WAITING' => l10n.waiting,
      'CONFIRMED' => l10n.confirmed,
      'APPROVED' => l10n.approved,
      'CANCELLED' => l10n.cancelled,
      'REJECTED' => l10n.rejected,
      'COMPLETED' => l10n.completed,
      'IN_PROGRESS' => l10n.inProgress,
      'SUSPENDED' => l10n.suspended,
      _ => status,
    };
  }

  Color _color(BuildContext context) => switch (status.toUpperCase()) {
        'PENDING' || 'WAITING' => context.appColors.statusPending,
        'CONFIRMED' || 'APPROVED' => context.appColors.statusConfirmed,
        'CANCELLED' => context.appColors.statusCancelled,
        'REJECTED' => context.appColors.statusRejected,
        'COMPLETED' => context.appColors.statusCompleted,
        'IN_PROGRESS' => context.appColors.statusInProgress,
        'SUSPENDED' => context.appColors.error,
        _ => context.appColors.textSecondary,
      };
}
