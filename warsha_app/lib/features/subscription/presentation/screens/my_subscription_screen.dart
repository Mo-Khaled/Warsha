import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

const _appleSubscriptionsUrl = 'https://apps.apple.com/account/subscriptions';
const _playSubscriptionsUrl = 'https://play.google.com/store/account/subscriptions';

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
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: S.of(context)!.mySubscription,
      body: BlocConsumer<SubscriptionCubit, SubscriptionState>(
        listener: (context, state) {
          if (state is SubscriptionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: context.appColors.error),
            );
          }
        },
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
            child: _PlanSummaryCard(mySubscription: mySubscription, plan: matchedPlan),
          ),
          SizedBox(height: 24),
          EntranceFadeSlide(
            delay: Duration(milliseconds: 80),
            child: SectionHeader(label: S.of(context)!.subscriptionDetails),
          ),
          SizedBox(height: 12),
          EntranceFadeSlide(
            delay: Duration(milliseconds: 100),
            child: _SubscriptionDetails(mySubscription: mySubscription, features: state.features),
          ),
          SizedBox(height: 28),
          EntranceFadeSlide(
            delay: Duration(milliseconds: 160),
            child: AppButton(
              text: S.of(context)!.managePlan,
              isLoading: state.isPurchasing,
              onPressed: state.isPurchasing
                  ? null
                  : () => mySubscription.hasActiveSubscription
                      ? _openSubscriptionManagement(context)
                      : context.push('/subscription/plans'),
            ),
          ),
        ],
      ),
    );
  }

  // Apple/Google own subscription cancellation entirely â€” this just opens
  // the platform's own management page, matching the App Store's own
  // "Cancel at any time in Settings > Apple Account" guidance rather than
  // a custom in-app cancel flow.
  Future<void> _openSubscriptionManagement(BuildContext context) async {
    final isApple = !kIsWeb && Platform.isIOS;
    final uri = Uri.parse(isApple ? _appleSubscriptionsUrl : _playSubscriptionsUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _PlanSummaryCard extends StatelessWidget {
  final MySubscriptionModel mySubscription;
  final SubscriptionPlanModel? plan;

  const _PlanSummaryCard({required this.mySubscription, required this.plan});

  @override
  Widget build(BuildContext context) {
    final isYearly = mySubscription.billingCycle == 'YEARLY';
    final priceLabel = plan != null
        ? 'EGP ${(isYearly ? plan!.yearlyPriceEgp : plan!.monthlyPriceEgp).toStringAsFixed(0)}${isYearly ? S.of(context)!.perYear : S.of(context)!.perMonth}'
        : null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.appColors.glowBlue, context.appColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mySubscription.planName ??
                S.of(context)!.planSuffix(localizeTier(context, mySubscription.tier)),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          if (priceLabel != null) ...[
            SizedBox(height: 6),
            Text(
              priceLabel,
              style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 14, fontWeight: FontWeight.w600),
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

  const _SubscriptionDetails({required this.mySubscription, required this.features});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd();
    return Column(
      children: [
        if (mySubscription.startDate != null)
          _DetailTile(
            icon: Icons.calendar_today_rounded,
            iconColor: context.appColors.amber,
            title: S.of(context)!.startedLabel,
            value: dateFormat.format(mySubscription.startDate!),
          ),
        if (mySubscription.endDate != null) ...[
          SizedBox(height: 8),
          _DetailTile(
            icon: Icons.event_repeat_rounded,
            iconColor: context.appColors.glowBlue,
            title: S.of(context)!.nextBilling,
            value: dateFormat.format(mySubscription.endDate!),
          ),
        ],
        SizedBox(height: 8),
        _DetailTile(
          icon: Icons.smart_toy_outlined,
          iconColor: context.appColors.purple,
          title: S.of(context)!.remainingAiMessages,
          value: '${features.remainingAiMessages}',
        ),
      ],
    );
  }
}

/// Colorful squircle icon background per row, matching the reference
/// Settings screen's lively list-row style (each entry gets its own accent
/// color) rather than a single uniform icon color throughout.
class _DetailTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 17, color: iconColor),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(title, style: TextStyle(color: context.appColors.textMuted, fontSize: 13)),
          ),
          Text(
            value,
            style: TextStyle(color: context.appColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
