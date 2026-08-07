import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/csv_export_helper.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/notification_bell.dart';
import 'package:warsha_app/core/router/route_observer.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/features/export/data/repositories/export_repository.dart';
import 'package:warsha_app/features/notification/presentation/bloc/notification_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen>
    with RouteAware {
  late final StreamSubscription<RefreshDomain> _refreshSubscription;

  @override
  void initState() {
    super.initState();
    // Creating a workshop happens on '/workshop/setup', a top-level route
    // outside this shell — its Navigator is a different one from this
    // screen's, so RouteAware's didPopNext() below never fires for it.
    // DomainRefreshNotifier sidesteps that entirely. Also used to refresh
    // this screen's own NotificationBell after marking notifications read
    // on a route with its own separate NotificationCubit instance.
    _refreshSubscription = sl<DomainRefreshNotifier>().changes.listen((domain) {
      if (!mounted) return;
      switch (domain) {
        case RefreshDomain.workshop:
          context.read<MyWorkshopCubit>().loadMyWorkshop();
        case RefreshDomain.notifications:
          context.read<NotificationCubit>().loadNotifications();
        default:
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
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

    if (state is MyWorkshopLoading) return LoadingIndicator();

    if (state is MyWorkshopError) {
      return ErrorView(
        message: state.message,
        onRetry: () => context.read<MyWorkshopCubit>().loadMyWorkshop(),
      );
    }

    if (state is MyWorkshopNotFound) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EntranceFadeSlide(
                delay: Duration.zero,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        context.appColors.secondary.withValues(alpha: 0.22),
                        context.appColors.secondary.withValues(alpha: 0.06),
                      ],
                    ),
                    border: Border.all(
                      color: context.appColors.secondary.withValues(
                        alpha: 0.25,
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.store_outlined,
                    size: 44,
                    color: context.appColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 80),
                child: Text(
                  l10n.noWorkshopYet,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 140),
                child: Text(
                  l10n.noWorkshopYetSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 200),
                child: SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: l10n.createWorkshop,
                    icon: Icons.add_business_rounded,
                    backgroundColor: context.appColors.secondary,
                    onPressed: () => context.push('/workshop/setup'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state is MyWorkshopLoaded) {
      final w = state.workshop;
      return TirePullToRefresh(
        onRefresh: () => context.read<MyWorkshopCubit>().loadMyWorkshop(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(24, 20, 24, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Greeting ────────────────────────────────────────────
              EntranceFadeSlide(
                delay: Duration.zero,
                child: Text(
                  '${l10n.welcomeOwner} ${w.ownerName ?? ''}',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.48,
                  ),
                ),
              ),
              SizedBox(height: 6),
              // ── Status row ──────────────────────────────────────────
              EntranceFadeSlide(
                delay: Duration(milliseconds: 80),
                child: Row(
                  children: [
                    Text(
                      w.name,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.appColors.textMuted,
                      ),
                    ),
                    SizedBox(width: 10),
                    _StatusPill(isOpen: w.isOpen),
                    SizedBox(width: 6),
                    Switch(
                      value: w.isOpen,
                      activeTrackColor: context.appColors.secondary.withValues(
                        alpha: 0.5,
                      ),
                      activeThumbColor: context.appColors.secondary,
                      inactiveTrackColor: context.appColors.border,
                      onChanged: (_) =>
                          context.read<MyWorkshopCubit>().toggleOpen(w.id),
                    ),
                  ],
                ),
              ),
              // ── Approval-status banner ───────────────────────────────
              if (w.approvalStatus != 'APPROVED') ...[
                SizedBox(height: 16),
                EntranceFadeSlide(
                  delay: Duration(milliseconds: 120),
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
                SizedBox(height: 16),
                EntranceFadeSlide(
                  delay: Duration(milliseconds: 140),
                  child: Container(
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.appColors.pendingAmber.withValues(
                        alpha: 0.1,
                      ),
                      border: Border.all(
                        color: context.appColors.pendingAmber.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: 18,
                          color: context.appColors.pendingAmber,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.missingLocationBanner,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.appColors.pendingAmber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              SizedBox(height: 24),
              // ── Stats row ────────────────────────────────────────────
              EntranceFadeSlide(
                delay: Duration(milliseconds: 180),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: w.ratingAverage.toStringAsFixed(1),
                        label: l10n.avgRating,
                        icon: Icons.star_rounded,
                        color: context.appColors.amber,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        value: '${w.reviewCount}',
                        label: l10n.reviews,
                        icon: Icons.chat_bubble_outline_rounded,
                        color: context.appColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              // ── Quick actions ────────────────────────────────────────
              EntranceFadeSlide(
                delay: Duration(milliseconds: 240),
                child: SectionHeader(label: l10n.quickActions),
              ),
              SizedBox(height: 12),
              ...[
                (
                  Icons.edit_outlined,
                  l10n.editWorkshop,
                  context.appColors.secondary,
                  '/workshop/setup',
                ),
                (
                  Icons.access_time_rounded,
                  l10n.workingHours,
                  context.appColors.purple,
                  '/workshop/working-hours',
                ),
                (
                  Icons.storefront_outlined,
                  'Manage Branches',
                  context.appColors.secondary,
                  '/workshop/branches',
                ),
                (
                  Icons.star_outline_rounded,
                  l10n.reviews,
                  context.appColors.amber,
                  '/workshop/reviews',
                ),
                (
                  Icons.campaign_outlined,
                  'Promotions',
                  context.appColors.secondary,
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
              EntranceFadeSlide(
                delay: Duration(milliseconds: 580),
                child: _QuickAction(
                  icon: Icons.ios_share_rounded,
                  label: 'Export Data',
                  color: context.appColors.success,
                  onTap: () => _showExportMenu(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.shrink();
  }

  void _showExportMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.calendar_today_rounded,
                color: context.appColors.secondary,
              ),
              title: Text(
                'Bookings CSV',
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _exportData(context, (r) => r.exportBookings(), 'bookings.csv');
              },
            ),
            ListTile(
              leading: Icon(
                Icons.build_rounded,
                color: context.appColors.secondary,
              ),
              title: Text(
                'Jobs CSV',
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _exportData(context, (r) => r.exportJobs(), 'jobs.csv');
              },
            ),
            ListTile(
              leading: Icon(
                Icons.star_outline_rounded,
                color: context.appColors.secondary,
              ),
              title: Text(
                'Reviews CSV',
                style: TextStyle(color: context.appColors.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _exportData(context, (r) => r.exportReviews(), 'reviews.csv');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData(
    BuildContext context,
    Future<Either<Failure, Uint8List>> Function(ExportRepository) call,
    String filename,
  ) async {
    final result = await call(sl<ExportRepository>());
    if (!context.mounted) return;
    await result.fold(
      (failure) async => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: context.appColors.error,
        ),
      ),
      (bytes) async => shareCsv(bytes, filename),
    );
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
        context.appColors.error,
        notes ?? 'Your workshop registration was rejected by an admin.',
        _BannerAction.contactUs,
      ),
      'SUSPENDED' => (
        Icons.block_rounded,
        context.appColors.error,
        notes ?? 'Your workshop has been suspended by an admin.',
        _BannerAction.contactUs,
      ),
      'NEEDS_CHANGES' => (
        Icons.edit_note_rounded,
        context.appColors.pendingAmber,
        notes ??
            'An admin requested changes to your workshop before it can be approved.',
        _BannerAction.editAndResubmit,
      ),
      _ => (
        Icons.warning_amber_rounded,
        context.appColors.pendingAmber,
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
          SizedBox(height: 10),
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

  const _EditAndResubmitButtons({
    required this.onEdit,
    required this.onResubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.secondary,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(Icons.edit_rounded, size: 18),
            label: Text(
              'Edit Workshop',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onResubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.pendingAmber,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(Icons.send_rounded, size: 18),
            label: Text(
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
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: context.appColors.secondary.withValues(alpha: 0.12),
            border: Border.all(
              color: context.appColors.secondary.withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: context.appColors.secondary.withValues(alpha: 0.35),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.support_agent_rounded,
                size: 18,
                color: context.appColors.secondary,
              ),
              SizedBox(width: 8),
              Text(
                'Contact Us',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.appColors.secondary,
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
    final color = isOpen ? context.appColors.success : context.appColors.error;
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
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.appColors.textTertiary,
            ),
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
