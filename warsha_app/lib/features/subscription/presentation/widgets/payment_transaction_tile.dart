import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/subscription/data/models/payment_transaction_model.dart';

/// Maps the real PaymentStatus enum values to display copy/color — shared by
/// My Subscription's "Recent Payments" mini-list and the full Payment
/// History screen so both stay in sync.
({String label, Color color}) transactionStatusStyle(String status) =>
    switch (status) {
      'COMPLETED' => (label: 'Paid', color: AppColors.success),
      'PENDING' => (label: 'Pending', color: AppColors.pendingAmber),
      'FAILED' => (label: 'Failed', color: AppColors.error),
      'REFUNDED' => (label: 'Refunded', color: AppColors.glowBlue),
      'CANCELLED' => (label: 'Cancelled', color: AppColors.textMuted),
      _ => (label: status, color: AppColors.textMuted),
    };

class PaymentTransactionTile extends StatelessWidget {
  final PaymentTransactionModel transaction;

  const PaymentTransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final style = transactionStatusStyle(transaction.status);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 17,
              color: AppColors.glowBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${transaction.currency} ${transaction.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat.yMMMd().format(transaction.createdAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              style.label,
              style: TextStyle(
                color: style.color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
