import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.myBookings,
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
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: state.bookings.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final booking = state.bookings[index];
                  return EntranceFadeSlide(
                    delay: Duration(milliseconds: 60 * index),
                    child: _BookingCard(
                      key: ValueKey(booking.id),
                      booking: booking,
                      onTap: () =>
                          context.push('/customer/bookings/${booking.id}'),
                      onCancel: booking.status.toUpperCase() == 'PENDING'
                          ? () => _confirmCancel(context, booking, l10n)
                          : null,
                    ),
                  );
                },
              );
            }
            return SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _confirmCancel(
    BuildContext context,
    BookingModel booking,
    S l10n,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Cancel Booking',
          style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to cancel this booking?',
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Keep',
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
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.workshopName ?? 'Workshop',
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
          SizedBox(height: 10),
          Text(
            booking.serviceName ?? 'Service',
            style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 13,
                color: context.appColors.textTertiary,
              ),
              SizedBox(width: 5),
              Text(
                booking.bookingTime != null
                    ? '$dateStr ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â· ${booking.bookingTime}'
                    : dateStr,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (onCancel != null) ...[
            SizedBox(height: 12),
            Divider(
              height: 1,
              color: context.appColors.border.withValues(alpha: 0.5),
            ),
            SizedBox(height: 10),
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
