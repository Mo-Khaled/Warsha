import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key});

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = GoRouterState.of(context).pathParameters['id'];
    if (id != null && id.isNotEmpty) {
      final cubit = context.read<BookingDetailCubit>();
      if (cubit.state is BookingDetailInitial) {
        cubit.loadBooking(id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.bookingDetails,
      body: BlocBuilder<BookingDetailCubit, BookingDetailState>(
        builder: (context, state) {
          if (state is BookingDetailLoading || state is BookingDetailInitial) {
            return const LoadingIndicator();
          }
          if (state is BookingDetailError) {
            final id = GoRouterState.of(context).pathParameters['id'] ?? '';
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<BookingDetailCubit>().loadBooking(id),
            );
          }
          if (state is BookingDetailLoaded) {
            return _BookingContent(booking: state.booking, l10n: l10n);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _BookingContent extends StatelessWidget {
  final BookingModel booking;
  final S l10n;

  const _BookingContent({required this.booking, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 34,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.bookingConfirmedTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                StatusBadge(status: booking.status),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bookingDetails.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 14),
                _DetailRow(label: l10n.workshop, value: booking.workshopName ?? '—'),
                _divider(),
                _DetailRow(label: l10n.service, value: booking.serviceName ?? '—'),
                _divider(),
                _DetailRow(label: l10n.vehicle, value: booking.vehicleInfo ?? '—'),
                _divider(),
                _DetailRow(label: l10n.date, value: booking.bookingDate),
                if (booking.bookingTime != null) ...[
                  _divider(),
                  _DetailRow(label: l10n.time, value: booking.bookingTime!),
                ],
                if (booking.notes != null) ...[
                  _divider(),
                  _DetailRow(label: l10n.notes, value: booking.notes!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => context.go('/customer/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.glowBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                l10n.backToHome,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        color: AppColors.darkBorder.withValues(alpha: 0.5),
        indent: 0,
      );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
