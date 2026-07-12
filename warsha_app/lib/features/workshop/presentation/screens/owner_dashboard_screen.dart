import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/notification_bell.dart';
import 'package:warsha_app/core/router/route_observer.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/features/notification/presentation/bloc/notification_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen>
    with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // A pushed screen (e.g. edit workshop) was popped back to this dashboard —
    // reload in case an admin action (suspend/reject/approve) changed the
    // workshop's status while the owner was away from this screen.
    context.read<MyWorkshopCubit>().loadMyWorkshop();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      showBack: false,
      actions: [
        BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            final count = state is NotificationLoaded ? state.unreadCount : 0;
            return NotificationBell(
              unreadCount: count,
              onTap: () => context.push('/workshop/notifications'),
            );
          },
        ),
      ],
      body: BlocBuilder<MyWorkshopCubit, MyWorkshopState>(
        builder: (context, state) => _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MyWorkshopState state) {
    final l10n = S.of(context)!;

    if (state is MyWorkshopLoading) return const LoadingIndicator();

    if (state is MyWorkshopError) {
      return ErrorView(
        message: state.message,
        onRetry: () => context.read<MyWorkshopCubit>().loadMyWorkshop(),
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
            EntranceFadeSlide(
              delay: Duration.zero,
              child: Text(
                '${l10n.welcomeOwner} ${w.ownerName ?? ''}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.48,
                ),
              ),
            ),
            const SizedBox(height: 6),
            // ── Status row ──────────────────────────────────────────
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 80),
              child: Row(
                children: [
                  Text(
                    w.name,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textMuted,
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
            ),
            // ── Approval-status banner ───────────────────────────────
            if (w.approvalStatus != 'APPROVED') ...[
              const SizedBox(height: 16),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 120),
                child: _StatusBanner(
                  workshopId: w.id,
                  status: w.approvalStatus,
                  notes: w.latestApprovalNotes,
                  pendingMessage: l10n.workshopPendingApprovalMessage,
                ),
              ),
            ],
            if (w.latitude == null ||
                w.longitude == null ||
                (w.mapsUrl?.trim().isEmpty ?? true)) ...[
              const SizedBox(height: 16),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 140),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.pendingAmber.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppColors.pendingAmber.withValues(alpha: 0.4),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_off_outlined,
                        size: 18,
                        color: AppColors.pendingAmber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.missingLocationBanner,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.pendingAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            // ── Stats row ────────────────────────────────────────────
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 180),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: w.ratingAverage.toStringAsFixed(1),
                      label: l10n.avgRating,
                      icon: Icons.star_rounded,
                      color: AppColors.amber,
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
            ),
            const SizedBox(height: 24),
            // ── Quick actions ────────────────────────────────────────
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 240),
              child: SectionHeader(label: l10n.quickActions),
            ),
            const SizedBox(height: 12),
            ...[
              (
                Icons.edit_outlined,
                l10n.editWorkshop,
                AppColors.glowBlue,
                '/workshop/setup',
              ),
              (
                Icons.access_time_rounded,
                l10n.workingHours,
                AppColors.purple,
                '/workshop/working-hours',
              ),
              (
                Icons.storefront_outlined,
                'Manage Branches',
                AppColors.glowBlue,
                '/workshop/branches',
              ),
              (
                Icons.star_outline_rounded,
                l10n.reviews,
                AppColors.amber,
                '/workshop/reviews',
              ),
              (
                Icons.campaign_outlined,
                'Promotions',
                AppColors.secondary,
                '/workshop/promotions',
              ),
            ].indexed.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: EntranceFadeSlide(
                  delay: Duration(milliseconds: 280 + e.$1 * 60),
                  child: _QuickAction(
                    icon: e.$2.$1,
                    label: e.$2.$2,
                    color: e.$2.$3,
                    onTap: () => context.push(e.$2.$4),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

enum _BannerAction { none, contactUs, editAndResubmit }

class _StatusBanner extends StatelessWidget {
  final String workshopId;
  final String status;
  final String? notes;
  final String pendingMessage;

  const _StatusBanner({
    required this.workshopId,
    required this.status,
    required this.notes,
    required this.pendingMessage,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, color, message, action) = switch (status) {
      'REJECTED' => (
          Icons.cancel_outlined,
          AppColors.error,
          notes ?? 'Your workshop registration was rejected by an admin.',
          _BannerAction.contactUs,
        ),
      'SUSPENDED' => (
          Icons.block_rounded,
          AppColors.error,
          notes ?? 'Your workshop has been suspended by an admin.',
          _BannerAction.contactUs,
        ),
      'NEEDS_CHANGES' => (
          Icons.edit_note_rounded,
          AppColors.pendingAmber,
          notes ?? 'An admin requested changes to your workshop before it can be approved.',
          _BannerAction.editAndResubmit,
        ),
      _ => (
          Icons.warning_amber_rounded,
          AppColors.pendingAmber,
          pendingMessage,
          _BannerAction.none,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(fontSize: 13, color: color),
                ),
              ),
            ],
          ),
        ),
        if (action == _BannerAction.contactUs) ...[
          const SizedBox(height: 10),
          _ContactUsGlowButton(onTap: () => context.push('/support/contact')),
        ],
        if (action == _BannerAction.editAndResubmit) ...[
          const SizedBox(height: 10),
          _EditAndResubmitButtons(
            onEdit: () => context.push('/workshop/setup'),
            onResubmit: () =>
                context.read<MyWorkshopCubit>().resubmit(workshopId),
          ),
        ],
      ],
    );
  }
}

class _EditAndResubmitButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onResubmit;

  const _EditAndResubmitButtons({required this.onEdit, required this.onResubmit});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.glowBlue,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text(
              'Edit Workshop',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onResubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pendingAmber,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text(
              'Resubmit for Review',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactUsGlowButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ContactUsGlowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.glowBlue.withValues(alpha: 0.12),
            border: Border.all(color: AppColors.glowBlue.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.glowBlue.withValues(alpha: 0.35),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.support_agent_rounded, size: 18, color: AppColors.glowBlue),
              SizedBox(width: 8),
              Text(
                'Contact Us',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.glowBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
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
            color: AppColors.textDisabled,
          ),
        ],
      ),
    );
  }
}
