import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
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
import 'package:warsha_app/features/booking/presentation/bloc/booking_requests_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class BookingRequestsScreen extends StatelessWidget {
  const BookingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      showBack: false,
      title: l10n.bookingRequests,
      body: TirePullToRefresh(
        onRefresh: () => context.read<BookingRequestsCubit>().loadRequests(),
        child: BlocBuilder<BookingRequestsCubit, BookingRequestsState>(
          builder: (context, state) {
            if (state is BookingRequestsLoading ||
                state is BookingRequestsInitial) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, _) => const SkeletonListItem(),
              );
            }
            if (state is BookingRequestsError) {
              return ErrorView(
                message: state.message,
                onRetry: () =>
                    context.read<BookingRequestsCubit>().loadRequests(),
              );
            }
            if (state is BookingRequestsLoaded) {
              if (state.requests.isEmpty) {
                return EmptyState(
                  icon: Icons.calendar_today_outlined,
                  message: l10n.noBookings,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: state.requests.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => EntranceFadeSlide(
                  delay: Duration(milliseconds: 60 * index),
                  child: _RequestCard(
                    key: ValueKey(state.requests[index].id),
                    booking: state.requests[index],
                    onConfirm: () => context
                        .read<BookingRequestsCubit>()
                        .confirmBooking(state.requests[index].id),
                    onReject: () => context
                        .read<BookingRequestsCubit>()
                        .rejectBooking(state.requests[index].id),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onConfirm;
  final VoidCallback onReject;

  const _RequestCard({
    super.key,
    required this.booking,
    required this.onConfirm,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.secondary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: context.appColors.secondary,
                  size: 18,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.customerName ?? 'Customer',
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
            booking.serviceName == null
                ? l10n.service
                : localizeServiceName(context, booking.serviceName),
            style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
          ),
          SizedBox(height: 4),
          if (booking.vehicleInfo != null && booking.vehicleInfo!.isNotEmpty)
            Text(
              booking.vehicleInfo!,
              style: TextStyle(
                color: context.appColors.textTertiary,
                fontSize: 13,
              ),
            ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 13,
                color: context.appColors.textTertiary,
              ),
              SizedBox(width: 4),
              Text(
                '${booking.bookingDate} ${booking.bookingTime ?? ''}',
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
          if (booking.status == 'PENDING') ...[
            SizedBox(height: 14),
            Divider(
              height: 1,
              color: context.appColors.border.withValues(alpha: 0.5),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ActionButton(
                    label: l10n.reject,
                    color: context.appColors.error,
                    onTap: onReject,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ActionButton(
                    label: l10n.confirm,
                    color: context.appColors.success,
                    onTap: onConfirm,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
