import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/action_button.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

const _bookingStatusFilters = [
  'PENDING',
  'CONFIRMED',
  'IN_PROGRESS',
  'COMPLETED',
  'CANCELLED',
];

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  String? _statusFilter;
  late final StreamSubscription<RefreshDomain> _refreshSubscription;

  @override
  void initState() {
    super.initState();
    _refreshSubscription = sl<DomainRefreshNotifier>().changes
        .where((domain) => domain == RefreshDomain.bookings)
        .listen((_) {
          if (mounted) context.read<BookingListCubit>().loadMyBookings();
        });
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
    super.dispose();
  }

  String _statusLabel(S l10n, String status) {
    switch (status) {
      case 'PENDING':
        return l10n.pending;
      case 'CONFIRMED':
        return l10n.confirmed;
      case 'IN_PROGRESS':
        return l10n.inProgress;
      case 'COMPLETED':
        return l10n.completed;
      case 'CANCELLED':
        return l10n.cancelled;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.myBookings,
      showBack: false,
      body: TirePullToRefresh(
        onRefresh: () => context.read<BookingListCubit>().loadMyBookings(),
        child: BlocBuilder<BookingListCubit, BookingListState>(
          builder: (context, state) {
            if (state is BookingListLoading || state is BookingListInitial) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, _) => const SkeletonListItem(),
              );
            }
            if (state is BookingListError) {
              return ErrorView(
                message: state.message,
                onRetry: () =>
                    context.read<BookingListCubit>().loadMyBookings(),
              );
            }
            if (state is BookingListLoaded) {
              if (state.bookings.isEmpty) {
                return EmptyState(
                  icon: Icons.calendar_today_outlined,
                  message: l10n.noBookings,
                );
              }
              final filtered = _statusFilter == null
                  ? state.bookings
                  : state.bookings
                        .where((b) => b.status.toUpperCase() == _statusFilter)
                        .toList();
              return Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _bookingStatusFilters.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final status = index == 0
                            ? null
                            : _bookingStatusFilters[index - 1];
                        final label = status == null
                            ? l10n.all
                            : _statusLabel(l10n, status);
                        return _BookingStatusChip(
                          label: label,
                          isActive: _statusFilter == status,
                          onTap: () => setState(() => _statusFilter = status),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? EmptyState(
                            icon: Icons.calendar_today_outlined,
                            message: l10n.noBookings,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final booking = filtered[index];
                              return EntranceFadeSlide(
                                delay: Duration(milliseconds: 60 * index),
                                child: _BookingCard(
                                  key: ValueKey(booking.id),
                                  booking: booking,
                                  onTap: () => context.push(
                                    '/customer/bookings/${booking.id}',
                                  ),
                                  onCancel:
                                      booking.status.toUpperCase() == 'PENDING'
                                      ? () => _confirmCancel(
                                          context,
                                          booking,
                                          l10n,
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context, BookingModel booking, S l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.cancelBookingTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.cancelBookingSimpleWarning,
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.keepLabel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<BookingListCubit>().cancelBooking(booking.id);
            },
            child: Text(
              l10n.cancel,
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const _BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = _formatDate(booking.bookingDate);
    final l10n = S.of(context)!;

    return GlassCard(
      enableBlur: false,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.glowBlue.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.store_rounded,
                  color: context.appColors.glowBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.workshopName ?? l10n.workshopFallbackTitle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            booking.serviceName == null
                ? l10n.workshopServiceFallback
                : localizeServiceName(context, booking.serviceName),
            style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 13,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 5),
              Text(
                booking.bookingTime != null
                    ? '$dateStr · ${booking.bookingTime}'
                    : dateStr,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: context.appColors.border.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 100,
                child: ActionButton(
                  label: l10n.cancel,
                  color: context.appColors.error,
                  onTap: onCancel!,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    return parsed == null ? raw : DateFormat('EEE, MMM d').format(parsed);
  }
}

class _BookingStatusChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BookingStatusChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? context.appColors.glowBlue.withValues(alpha: 0.14)
              : context.appColors.card.withValues(alpha: 0.66),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive
                ? context.appColors.glowBlue.withValues(alpha: 0.44)
                : context.appColors.border.withValues(alpha: 0.84),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive
                ? context.appColors.textPrimary
                : context.appColors.textMuted,
          ),
        ),
      ),
    );
  }
}
