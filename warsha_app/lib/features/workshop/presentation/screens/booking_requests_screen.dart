import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_requests_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class BookingRequestsScreen extends StatelessWidget {
  const BookingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(l10n.bookingRequests, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: BlocBuilder<BookingRequestsCubit, BookingRequestsState>(
                builder: (context, state) {
                  if (state is BookingRequestsLoading) return const LoadingIndicator();
                  if (state is BookingRequestsError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  if (state is BookingRequestsLoaded) {
                    if (state.requests.isEmpty) {
                      return EmptyState(icon: Icons.calendar_today_outlined, message: l10n.noBookings);
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: state.requests.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _RequestCard(
                        booking: state.requests[index],
                        onConfirm: () => context.read<BookingRequestsCubit>().confirmBooking(state.requests[index].id),
                        onReject: () => context.read<BookingRequestsCubit>().rejectBooking(state.requests[index].id),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onConfirm;
  final VoidCallback onReject;

  const _RequestCard({required this.booking, required this.onConfirm, required this.onReject});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(booking.customerName ?? 'Customer',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              StatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(booking.serviceName ?? 'Service', style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          const SizedBox(height: 4),
          Text(booking.vehicleInfo ?? '', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 13, color: Color(0xFF6B7280)),
              const SizedBox(width: 4),
              Text('${booking.bookingDate} ${booking.bookingTime ?? ''}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
            ],
          ),
          if (booking.status == 'PENDING') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(l10n.reject),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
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
