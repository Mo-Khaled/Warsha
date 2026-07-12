import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/subscription/data/models/payment_method_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/payment_methods_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/screens/payment_webview_screen.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentMethodsCubit>().loadMethods();
  }

  Future<void> _addPaymentMethod(BuildContext context) async {
    context.read<PaymentMethodsCubit>().setup();
  }

  Future<void> _openSetupCheckout(BuildContext context, String setupUrl) async {
    final result = await context.push<PaymentWebViewResult>(
      '/subscription/checkout',
      extra: PaymentWebViewArgs(
        url: setupUrl,
        successUrlPrefix: ApiConstants.paymentSuccessUrl,
        cancelUrlPrefix: ApiConstants.paymentCancelUrl,
      ),
    );
    if (!context.mounted) return;

    if (result == PaymentWebViewResult.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Card added.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
    context.read<PaymentMethodsCubit>().loadMethods();
  }

  void _confirmDelete(BuildContext context, PaymentMethodModel method) {
    final cubit = context.read<PaymentMethodsCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Remove card',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Remove the card ending in ${method.cardLast4 ?? '****'}?',
          style: const TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.deleteMethod(method.id);
            },
            child: const Text(
              'Remove',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Payment Methods',
      body: BlocConsumer<PaymentMethodsCubit, PaymentMethodsState>(
        listener: (context, state) {
          if (state is PaymentMethodsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is PaymentMethodSetupReady) {
            _openSetupCheckout(context, state.setup.setupUrl);
          }
        },
        builder: (context, state) {
          if (state is PaymentMethodsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<PaymentMethodsCubit>().loadMethods(),
            );
          }

          final isBusy =
              state is PaymentMethodsLoading ||
              state is PaymentMethodSetupReady;
          final methods = state is PaymentMethodsLoaded
              ? state.methods
              : const <PaymentMethodModel>[];

          return Column(
            children: [
              Expanded(
                child: isBusy && methods.isEmpty
                    ? const LoadingIndicator()
                    : methods.isEmpty
                    ? const EmptyState(
                        icon: Icons.credit_card_off_outlined,
                        message: 'No saved payment methods yet.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        itemCount: methods.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final method = methods[index];
                          return _PaymentMethodCard(
                            method: method,
                            onDelete: () => _confirmDelete(context, method),
                            onSetDefault: () => context
                                .read<PaymentMethodsCubit>()
                                .setDefault(method.id),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  children: [
                    AppButton(
                      text: 'Add Payment Method',
                      icon: Icons.add_rounded,
                      isLoading: isBusy,
                      onPressed: isBusy
                          ? null
                          : () => _addPaymentMethod(context),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Only card payments can be saved for later.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final PaymentMethodModel method;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _PaymentMethodCard({
    required this.method,
    required this.onDelete,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    final brand = method.cardBrand;
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.credit_card_rounded,
              size: 18,
              color: AppColors.glowBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '•••• •••• •••• ${method.cardLast4 ?? '••••'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (method.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.glowBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Default',
                          style: TextStyle(
                            color: AppColors.glowBlue,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                if (brand != null)
                  Text(
                    brand[0].toUpperCase() + brand.substring(1),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                if (!method.isDefault) ...[
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: onSetDefault,
                    child: const Text(
                      'Set as default',
                      style: TextStyle(
                        color: AppColors.glowBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: AppColors.error,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
