import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyWorkshopCubit, MyWorkshopState>(
      builder: (context, state) {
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
              SafeArea(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MyWorkshopState state) {
    final l10n = S.of(context)!;
    if (state is MyWorkshopLoading) return const LoadingIndicator();
    if (state is MyWorkshopError) {
      return Center(
        child: Text(
          state.message,
          style: const TextStyle(color: AppColors.error),
        ),
      );
    }
    if (state is MyWorkshopNotFound) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.glowBlue.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.store_outlined,
                size: 40,
                color: AppColors.glowBlue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.noWorkshopYet,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.push('/workshop/setup'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.glowBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(l10n.createWorkshop),
            ),
          ],
        ),
      );
    }
    if (state is MyWorkshopLoaded) {
      final w = state.workshop;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Greeting ────────────────────────────────────────────
            Text(
              '${l10n.welcomeOwner} ${w.ownerName ?? ''}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.48,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  w.name,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
                const SizedBox(width: 10),
                _StatusPill(isOpen: w.isOpen),
                const SizedBox(width: 6),
                Switch(
                  value: w.isOpen,
                  activeTrackColor: AppColors.glowBlue.withValues(alpha: 0.5),
                  activeThumbColor: AppColors.glowBlue,
                  inactiveTrackColor: AppColors.darkBorder,
                  onChanged: (_) =>
                      context.read<MyWorkshopCubit>().toggleOpen(w.id),
                ),
              ],
            ),
            // ── Pending approval banner ──────────────────────────────
            if (w.approvalStatus == 'PENDING') ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFB45309).withValues(alpha: 0.1),
                  border: Border.all(
                    color: const Color(0xFFB45309).withValues(alpha: 0.4),
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: Color(0xFFFBBF24),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your workshop is pending admin approval.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            // ── Stats row ────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: w.ratingAverage.toStringAsFixed(1),
                    label: l10n.avgRating,
                    icon: Icons.star_rounded,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    value: '${w.reviewCount}',
                    label: l10n.reviews,
                    icon: Icons.chat_bubble_outline_rounded,
                    color: AppColors.glowBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // ── Quick actions ────────────────────────────────────────
            const Text(
              'QUICK ACTIONS',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            _QuickAction(
              icon: Icons.edit_outlined,
              label: l10n.editWorkshop,
              color: AppColors.glowBlue,
              onTap: () => context.push('/workshop/setup'),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.access_time_rounded,
              label: l10n.workingHours,
              color: const Color(0xFF8B5CF6),
              onTap: () => context.push('/workshop/working-hours'),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.star_outline_rounded,
              label: l10n.reviews,
              color: const Color(0xFFF59E0B),
              onTap: () => context.push('/workshop/reviews'),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _StatusPill extends StatelessWidget {
  final bool isOpen;
  const _StatusPill({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isOpen ? S.of(context)!.open : S.of(context)!.closed,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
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
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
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
