import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  State<SubscriptionPlansScreen> createState() =>
      _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  bool _isMonthly = true;
  String? _role;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    _role = authState is Authenticated ? authState.user.role : null;
    if (_role != null) context.read<SubscriptionCubit>().loadAll(_role!);
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: S.of(context)!.chooseYourPlan,
      body: BlocConsumer<SubscriptionCubit, SubscriptionState>(
        listener: (context, state) {
          if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SubscriptionLoading || state is SubscriptionInitial) {
            return LoadingIndicator();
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
          return SizedBox.shrink();
        },
      ),
    );
  }

  String? _yearlySavingsText(SubscriptionPlanModel plan) {
    if (plan.monthlyPriceEgp <= 0) return null;
    final costIfMonthly = plan.monthlyPriceEgp * 12;
    if (costIfMonthly <= plan.yearlyPriceEgp) return null;
    final savingsPercent =
        ((costIfMonthly - plan.yearlyPriceEgp) / costIfMonthly * 100).round();
    final effectiveMonthly = (plan.yearlyPriceEgp / 12).round();
    return S.of(context)!.yearlySavings('$effectiveMonthly', '$savingsPercent');
  }

  Widget _buildBody(BuildContext context, SubscriptionLoaded state) {
    final premiumPlan = state.plans
        .where((p) => p.tier == 'PREMIUM')
        .cast<SubscriptionPlanModel?>()
        .firstWhere((p) => true, orElse: () => null);

    if (premiumPlan == null) {
      return Center(
        child: Text(
          S.of(context)!.noPlanAvailable,
          style: TextStyle(color: context.appColors.textMuted),
        ),
      );
    }

    if (state.mySubscription.hasActiveSubscription) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            S.of(context)!.alreadyOnPlan(state.mySubscription.planName ?? 'Premium'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntranceFadeSlide(
            child: Text(
              S.of(context)!.unlockEverything,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(height: 8),
          EntranceFadeSlide(
            delay: Duration(milliseconds: 40),
            child: Text(
              localizePlanDescription(context, premiumPlan.description),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.textMuted,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 28),
          ...premiumPlan.features.asMap().entries.map(
            (entry) => EntranceFadeSlide(
              delay: Duration(milliseconds: 60 * entry.key),
              child: _FeatureRow(text: localizePlanFeature(context, entry.value)),
            ),
          ),
          const SizedBox(height: 28),
          EntranceFadeSlide(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _PlanPriceCard(
                      label: S.of(context)!.monthly,
                      price: premiumPlan.monthlyPriceEgp,
                      period: S.of(context)!.perMonth,
                      selected: _isMonthly,
                      onTap: () => setState(() => _isMonthly = true),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _PlanPriceCard(
                      label: S.of(context)!.yearly,
                      price: premiumPlan.yearlyPriceEgp,
                      period: S.of(context)!.perYear,
                      badge: S.of(context)!.bestValue,
                      savingsText: _yearlySavingsText(premiumPlan),
                      selected: !_isMonthly,
                      onTap: () => setState(() => _isMonthly = false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          EntranceFadeSlide(
            child: AppButton(
              text: state.isPurchasing
                  ? S.of(context)!.processing
                  : S.of(context)!.continueLabel,
              isLoading: state.isPurchasing,
              onPressed: state.isPurchasing
                  ? null
                  : () => context.read<SubscriptionCubit>().buy(
                      premiumPlan,
                      isMonthly: _isMonthly,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String text;
  const _FeatureRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.check_rounded,
              size: 14,
              color: context.appColors.glowBlue,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanPriceCard extends StatelessWidget {
  final String label;
  final double price;
  final String period;
  final String? badge;
  final String? savingsText;
  final bool selected;
  final VoidCallback onTap;

  const _PlanPriceCard({
    required this.label,
    required this.price,
    required this.period,
    this.badge,
    this.savingsText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: Container(
        decoration: selected
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.glowBlue.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              )
            : null,
        child: GlassCard(
          padding: EdgeInsets.all(18),
          borderRadius: BorderRadius.circular(18),
          borderColor: selected ? context.appColors.glowBlue : null,
          opacity: selected ? 0.85 : 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: context.appColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? context.appColors.glowBlue
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? context.appColors.glowBlue
                            : context.appColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                'EGP ${price.toStringAsFixed(0)}',
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                period,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 12,
                ),
              ),
              if (badge != null) ...[
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [context.appColors.glowBlue, Color(0xFF1E40AF)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
              if (savingsText != null) ...[
                SizedBox(height: 6),
                Text(
                  savingsText!,
                  style: TextStyle(
                    color: context.appColors.glowBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
