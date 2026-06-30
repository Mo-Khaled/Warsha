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
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.gradientTop,
                    AppColors.gradientMid,
                    AppColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.adminPanel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.48,
                    ),
                  ),
                  if (name.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  // ── Needs Attention ────────────────────────────────
                  const Text(
                    'NEEDS ATTENTION',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.pending_actions_rounded,
                    accentColor: const Color(0xFFF59E0B),
                    label: l10n.pendingWorkshopApprovals,
                    onTap: () => context.push('/admin/approvals'),
                  ),
                  const SizedBox(height: 10),
                  _ActionCard(
                    icon: Icons.update_rounded,
                    accentColor: const Color(0xFFF59E0B),
                    label: l10n.pendingWorkshopUpdates,
                    onTap: () => context.push('/admin/updates'),
                  ),
                  const SizedBox(height: 10),
                  _ActionCard(
                    icon: Icons.flag_rounded,
                    accentColor: AppColors.error,
                    label: l10n.reviewsToModerate,
                    onTap: () => context.push('/admin/reviews'),
                  ),
                  const SizedBox(height: 24),
                  // ── Management ─────────────────────────────────────
                  const Text(
                    'MANAGEMENT',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionCard(
                    icon: Icons.people_outline_rounded,
                    accentColor: AppColors.glowBlue,
                    label: l10n.manageUsers,
                    onTap: () => context.go('/admin/users'),
                  ),
                  const SizedBox(height: 10),
                  _ActionCard(
                    icon: Icons.store_outlined,
                    accentColor: AppColors.glowBlue,
                    label: l10n.manageWorkshops,
                    onTap: () => context.go('/admin/workshops'),
                  ),
                  const SizedBox(height: 10),
                  _ActionCard(
                    icon: Icons.tune_outlined,
                    accentColor: const Color(0xFF8B5CF6),
                    label: l10n.lookupsHub,
                    onTap: () => context.go('/admin/lookups'),
                  ),
                  const SizedBox(height: 10),
                  _ActionCard(
                    icon: Icons.campaign_outlined,
                    accentColor: AppColors.glowBlue,
                    label: l10n.broadcastNotification,
                    onTap: () => context.push('/admin/notifications'),
                  ),
                ],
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
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFF4B5563),
          ),
        ],
      ),
    );
  }
}
