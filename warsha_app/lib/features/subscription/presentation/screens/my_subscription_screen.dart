import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/cancel_subscription_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/payment_history_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/widgets/payment_transaction_tile.dart';

class MySubscriptionScreen extends StatefulWidget {
  const MySubscriptionScreen({super.key});

  @override
  State<MySubscriptionScreen> createState() => _MySubscriptionScreenState();
}

class _MySubscriptionScreenState extends State<MySubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final role = authState is Authenticated ? authState.user.role : null;
    if (role != null) context.read<SubscriptionCubit>().loadAll(role);
    context.read<PaymentHistoryCubit>().loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'My Subscription',
      body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
        builder: (context, state) {
          if (state is SubscriptionLoading || state is SubscriptionInitial) {
            return const LoadingIndicator();
          }
          if (state is SubscriptionError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<SubscriptionCubit>().refresh(),
            );
          }
          if (state is SubscriptionLoaded) {
            return _buildBody(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubscriptionLoaded state) {
    final mySubscription = state.mySubscription;
    final matchedPlan = state.plans
        .where((p) => p.name == mySubscription.planName)
        .cast<SubscriptionPlanModel?>()
        .firstWhere((p) => true, orElse: () => null);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntranceFadeSlide(
            child: _PlanSummaryCard(
              mySubscription: mySubscription,
              plan: matchedPlan,
            ),
          ),
          const SizedBox(height: 24),
          const EntranceFadeSlide(
            delay: Duration(milliseconds: 80),
            child: SectionHeader(label: 'Subscription Details'),
          ),
          const SizedBox(height: 12),
          EntranceFadeSlide(
            delay: const Duration(milliseconds: 100),
            child: _SubscriptionDetails(
              mySubscription: mySubscription,
              features: state.features,
            ),
          ),
          const SizedBox(height: 24),
          EntranceFadeSlide(
            delay: const Duration(milliseconds: 140),
            child: Row(
              children: [
                const Expanded(child: SectionHeader(label: 'Recent Payments')),
                TextButton(
                  onPressed: () => context.push('/subscription/history'),
                  child: const Text(
                    'See All',
                    style: TextStyle(color: AppColors.glowBlue),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          EntranceFadeSlide(
            delay: const Duration(milliseconds: 160),
            child: BlocBuilder<PaymentHistoryCubit, PaymentHistoryState>(
              builder: (context, historyState) {
                if (historyState is PaymentHistoryLoaded) {
                  final recent = historyState.transactions.take(3).toList();
                  if (recent.isEmpty) {
                    return const Text(
                      'No payments yet.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    );
                  }
                  return Column(
                    children: recent
                        .map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PaymentTransactionTile(transaction: t),
                          ),
                        )
                        .toList(),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          const SizedBox(height: 28),
          EntranceFadeSlide(
            delay: const Duration(milliseconds: 200),
            child: AppButton(
              text: mySubscription.hasActiveSubscription
                  ? 'Manage Subscription'
                  : 'Upgrade Plan',
              onPressed: () => mySubscription.hasActiveSubscription
                  ? _confirmCancel(context)
                  : context.push('/subscription/plans'),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    final cubit = context.read<SubscriptionCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel subscription',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Your plan will be cancelled immediately. You can subscribe again at any time.',
          style: TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Keep Plan',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.cancel(const CancelSubscriptionRequestModel());
            },
            child: const Text(
              'Cancel Plan',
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
}

class _PlanSummaryCard extends StatelessWidget {
  final MySubscriptionModel mySubscription;
  final SubscriptionPlanModel? plan;

  const _PlanSummaryCard({required this.mySubscription, required this.plan});

  @override
  Widget build(BuildContext context) {
    final priceLabel = plan != null
        ? 'EGP ${(mySubscription.billingCycle == 'YEARLY' ? plan!.yearlyPriceEgp : plan!.monthlyPriceEgp).toStringAsFixed(0)}/${mySubscription.billingCycle == 'YEARLY' ? 'year' : 'month'}'
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.glowBlue, Color(0xFF1E3A8A)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  mySubscription.planName ?? '${mySubscription.tier} Plan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  mySubscription.status ?? 'FREE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (priceLabel != null) ...[
            const SizedBox(height: 6),
            Text(
              priceLabel,
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubscriptionDetails extends StatelessWidget {
  final MySubscriptionModel mySubscription;
  final FeatureAccessModel features;

  const _SubscriptionDetails({
    required this.mySubscription,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();
    return Column(
      children: [
        if (mySubscription.startDate != null)
          _DetailTile(
            icon: Icons.calendar_today_rounded,
            title: 'Started',
            value: dateFormat.format(mySubscription.startDate!),
          ),
        if (mySubscription.endDate != null) ...[
          const SizedBox(height: 8),
          _DetailTile(
            icon: Icons.event_repeat_rounded,
            title: 'Next Billing',
            value: dateFormat.format(mySubscription.endDate!),
          ),
        ],
        const SizedBox(height: 8),
        _DetailTile(
          icon: Icons.smart_toy_outlined,
          title: 'Remaining AI Messages',
          value: '${features.remainingAiMessages}',
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.glowBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
