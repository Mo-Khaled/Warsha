import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

/// A paywall entry point matching the reference app's "Go Pro" banner.
/// Hidden once the user has an active subscription, or if the subscription
/// state hasn't resolved yet (avoids a layout flash before the first load).
class GoProBanner extends StatelessWidget {
  final String role;
  const GoProBanner({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubscriptionCubit>(
      create: (_) => sl<SubscriptionCubit>()..loadAll(role),
      child: Builder(
        builder: (context) {
          final state = context.watch<SubscriptionCubit>().state;
          if (state is! SubscriptionLoaded ||
              state.mySubscription.hasActiveSubscription) {
            return const SizedBox.shrink();
          }

          return PressScale(
            onTap: () => context.push('/subscription/plans'),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [context.appColors.glowBlue, Color(0xFF1E1B4B)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context)!.goPro,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          S.of(context)!.goProSubtitle,
                          style: const TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
