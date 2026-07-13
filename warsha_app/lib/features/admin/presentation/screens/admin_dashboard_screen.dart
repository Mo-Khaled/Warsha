import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final authState = context.watch<AuthBloc>().state;
    final name = authState is Authenticated ? authState.user.fullName : '';

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColors.gradientTop,
                    context.appColors.gradientMid,
                    context.appColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adminPanel,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.48,
                      ),
                    ),
                    if (name.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          name,
                          style: TextStyle(
                            color: context.appColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    SizedBox(height: 24),
                    // ── Needs Attention ────────────────────────────────
                    Text(
                      'NEEDS ATTENTION',
                      style: TextStyle(
                        color: context.appColors.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 12),
                    _ActionCard(
                      icon: Icons.pending_actions_rounded,
                      accentColor: context.appColors.amber,
                      label: l10n.pendingWorkshopApprovals,
                      onTap: () => context.push('/admin/approvals'),
                    ),
                    SizedBox(height: 10),
                    _ActionCard(
                      icon: Icons.update_rounded,
                      accentColor: context.appColors.amber,
                      label: l10n.pendingWorkshopUpdates,
                      onTap: () => context.push('/admin/updates'),
                    ),
                    SizedBox(height: 10),
                    _ActionCard(
                      icon: Icons.flag_rounded,
                      accentColor: context.appColors.error,
                      label: l10n.reviewsToModerate,
                      onTap: () => context.push('/admin/reviews'),
                    ),
                    SizedBox(height: 24),
                    // ── Management ─────────────────────────────────────
                    Text(
                      'MANAGEMENT',
                      style: TextStyle(
                        color: context.appColors.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 12),
                    _ActionCard(
                      icon: Icons.people_outline_rounded,
                      accentColor: context.appColors.glowBlue,
                      label: l10n.manageUsers,
                      onTap: () => context.go('/admin/users'),
                    ),
                    SizedBox(height: 10),
                    _ActionCard(
                      icon: Icons.store_outlined,
                      accentColor: context.appColors.glowBlue,
                      label: l10n.manageWorkshops,
                      onTap: () => context.go('/admin/workshops'),
                    ),
                    SizedBox(height: 10),
                    _ActionCard(
                      icon: Icons.tune_outlined,
                      accentColor: context.appColors.purple,
                      label: l10n.lookupsHub,
                      onTap: () => context.go('/admin/lookups'),
                    ),
                    SizedBox(height: 10),
                    _ActionCard(
                      icon: Icons.campaign_outlined,
                      accentColor: context.appColors.glowBlue,
                      label: l10n.broadcastNotification,
                      onTap: () => context.push('/admin/notifications'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: context.appColors.textDisabled,
          ),
        ],
      ),
    );
  }
}
