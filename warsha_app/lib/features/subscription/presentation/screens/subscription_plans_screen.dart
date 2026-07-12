import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  State<SubscriptionPlansScreen> createState() =>
      _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  final _pageController = PageController(viewportFraction: 0.85);
  String _billingCycle = 'MONTHLY';
  String? _role;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    _role = authState is Authenticated ? authState.user.role : null;
    if (_role != null) context.read<SubscriptionCubit>().loadAll(_role!);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Choose Your Plan',
      body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
        builder: (context, state) {
          if (state is SubscriptionLoading || state is SubscriptionInitial) {
            return const LoadingIndicator();
          }
          if (state is SubscriptionError) {
            return ErrorView(
              message: state.message,
              onRetry: () => _role != null
                  ? context.read<SubscriptionCubit>().loadAll(_role!)
                  : null,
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
    final plans = state.plans;
    if (plans.isEmpty) {
      return const Center(
        child: Text(
          'No plans available right now.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 8),
        EntranceFadeSlide(
          child: _BillingCycleToggle(
            value: _billingCycle,
            onChanged: (v) => setState(() => _billingCycle = v),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: EntranceFadeSlide(
                  delay: Duration(milliseconds: 60 * index),
                  child: _PlanCard(
                    plan: plan,
                    billingCycle: _billingCycle,
                    isCurrent: _isCurrentPlan(plan, state.mySubscription),
                    isLocked: _isLocked(plan, state.mySubscription),
                    onChoose: () => _choosePlan(plan),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _PageIndicator(controller: _pageController, count: plans.length),
        const SizedBox(height: 20),
      ],
    );
  }

  bool _isCurrentPlan(
    SubscriptionPlanModel plan,
    MySubscriptionModel mySubscription,
  ) {
    if (mySubscription.hasActiveSubscription) {
      return plan.name == mySubscription.planName;
    }
    return plan.isFree;
  }

  // Only subscribe-when-none-active and cancel exist server-side — there's
  // no upgrade/downgrade swap endpoint, so any paid plan other than the
  // current one is locked until the owner cancels first.
  bool _isLocked(
    SubscriptionPlanModel plan,
    MySubscriptionModel mySubscription,
  ) {
    if (_isCurrentPlan(plan, mySubscription)) return false;
    return mySubscription.hasActiveSubscription;
  }

  void _choosePlan(SubscriptionPlanModel plan) {
    context.push(
      '/subscription/payment-method',
      extra: (plan: plan, billingCycle: _billingCycle),
    );
  }
}

class _BillingCycleToggle extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _BillingCycleToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ToggleOption(
              label: 'Monthly',
              selected: value == 'MONTHLY',
              onTap: () => onChanged('MONTHLY'),
            ),
            _ToggleOption(
              label: 'Yearly',
              selected: value == 'YEARLY',
              onTap: () => onChanged('YEARLY'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.glowBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textMuted,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final SubscriptionPlanModel plan;
  final String billingCycle;
  final bool isCurrent;
  final bool isLocked;
  final VoidCallback onChoose;

  const _PlanCard({
    required this.plan,
    required this.billingCycle,
    required this.isCurrent,
    required this.isLocked,
    required this.onChoose,
  });

  double get _price =>
      billingCycle == 'MONTHLY' ? plan.monthlyPriceEgp : plan.yearlyPriceEgp;
  String get _period => billingCycle == 'MONTHLY' ? '/month' : '/year';

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderColor: isCurrent ? AppColors.glowBlue : AppColors.darkBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Current Plan',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (plan.description != null) ...[
            const SizedBox(height: 6),
            Text(
              plan.description!,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'EGP ${_price.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                _period,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: plan.features
                  .map((feature) => _FeatureTile(text: feature))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          if (isCurrent)
            const _DisabledPill(label: 'Current Plan')
          else if (isLocked)
            const _DisabledPill(label: 'Cancel your plan to switch')
          else
            AppButton(text: 'Choose Plan', onPressed: onChoose),
        ],
      ),
    );
  }
}

class _DisabledPill extends StatelessWidget {
  final String label;
  const _DisabledPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String text;
  const _FeatureTile({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final PageController controller;
  final int count;

  const _PageIndicator({required this.controller, required this.count});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = controller.hasClients && controller.page != null
            ? controller.page!.round()
            : 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final active = index == page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.glowBlue : AppColors.darkBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        );
      },
    );
  }
}
