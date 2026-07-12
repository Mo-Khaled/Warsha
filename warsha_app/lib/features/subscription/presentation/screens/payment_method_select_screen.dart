import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/subscription/data/models/subscribe_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/screens/payment_webview_screen.dart';

typedef SelectedPlanArgs = ({SubscriptionPlanModel plan, String billingCycle});

const _gatewayOptions = [
  (
    gateway: 'STRIPE',
    title: 'Credit/Debit Card',
    subtitle: 'Visa, Mastercard',
    icon: Icons.credit_card_rounded,
  ),
  (
    gateway: 'PAYMOB',
    title: 'Paymob',
    subtitle: 'Mobile wallet, card',
    icon: Icons.account_balance_wallet_outlined,
  ),
  (
    gateway: 'FAWRY',
    title: 'Fawry',
    subtitle: 'Pay at any Fawry outlet',
    icon: Icons.storefront_outlined,
  ),
];

class PaymentMethodSelectScreen extends StatefulWidget {
  final SelectedPlanArgs args;

  const PaymentMethodSelectScreen({super.key, required this.args});

  @override
  State<PaymentMethodSelectScreen> createState() =>
      _PaymentMethodSelectScreenState();
}

class _PaymentMethodSelectScreenState extends State<PaymentMethodSelectScreen> {
  String _selectedGateway = _gatewayOptions.first.gateway;

  String get _priceLabel {
    final plan = widget.args.plan;
    final price = widget.args.billingCycle == 'MONTHLY'
        ? plan.monthlyPriceEgp
        : plan.yearlyPriceEgp;
    final period = widget.args.billingCycle == 'MONTHLY' ? 'month' : 'year';
    return '${plan.name} — EGP ${price.toStringAsFixed(0)}/$period';
  }

  Future<void> _continueToPayment(BuildContext context) async {
    context.read<SubscriptionCubit>().subscribe(
      SubscribeRequestModel(
        planId: widget.args.plan.id,
        billingCycle: widget.args.billingCycle,
        gateway: _selectedGateway,
      ),
    );
  }

  Future<void> _openCheckout(BuildContext context, String paymentUrl) async {
    final result = await context.push<PaymentWebViewResult>(
      '/subscription/checkout',
      extra: PaymentWebViewArgs(
        url: paymentUrl,
        successUrlPrefix: ApiConstants.paymentSuccessUrl,
        cancelUrlPrefix: ApiConstants.paymentCancelUrl,
      ),
    );
    if (!context.mounted) return;

    if (result == PaymentWebViewResult.success) {
      context.go('/subscription/my');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment was not completed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Payment Method',
      body: BlocConsumer<SubscriptionCubit, SubscriptionState>(
        listener: (context, state) {
          if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is SubscriptionCheckoutReady) {
            _openCheckout(context, state.checkout.paymentUrl);
          }
        },
        builder: (context, state) {
          final isSubmitting =
              state is SubscriptionLoading ||
              state is SubscriptionCheckoutReady;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _priceLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: const Text(
                          'Change plan',
                          style: TextStyle(color: AppColors.glowBlue),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    itemCount: _gatewayOptions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final option = _gatewayOptions[index];
                      return _PaymentMethodTile(
                        title: option.title,
                        subtitle: option.subtitle,
                        icon: option.icon,
                        selected: _selectedGateway == option.gateway,
                        onTap: () =>
                            setState(() => _selectedGateway = option.gateway),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  text: 'Continue to Payment',
                  isLoading: isSubmitting,
                  onPressed: isSubmitting
                      ? null
                      : () => _continueToPayment(context),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Secure payment. Cancel anytime.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      borderColor: selected ? AppColors.glowBlue : AppColors.darkBorder,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.glowBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? AppColors.glowBlue : AppColors.textMuted,
            size: 22,
          ),
        ],
      ),
    );
  }
}
