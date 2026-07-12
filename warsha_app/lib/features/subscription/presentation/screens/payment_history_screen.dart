import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/payment_history_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/widgets/payment_transaction_tile.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentHistoryCubit>().loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Payment History',
      body: BlocBuilder<PaymentHistoryCubit, PaymentHistoryState>(
        builder: (context, state) {
          if (state is PaymentHistoryLoading ||
              state is PaymentHistoryInitial) {
            return const LoadingIndicator();
          }
          if (state is PaymentHistoryError) {
            return ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<PaymentHistoryCubit>().loadTransactions(),
            );
          }
          if (state is PaymentHistoryLoaded) {
            if (state.transactions.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_outlined,
                message: 'No payments yet.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: state.transactions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => PaymentTransactionTile(
                transaction: state.transactions[index],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
