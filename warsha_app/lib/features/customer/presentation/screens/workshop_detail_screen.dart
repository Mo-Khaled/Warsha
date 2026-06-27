import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/location_link.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_detail_cubit.dart';

class WorkshopDetailScreen extends StatelessWidget {
  const WorkshopDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkshopDetailCubit, WorkshopDetailState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              state is WorkshopDetailLoaded ? state.workshop.name : 'Workshop',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WorkshopDetailState state) {
    if (state is WorkshopDetailLoading) return const LoadingIndicator();
    if (state is WorkshopDetailError) {
      return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
    }
    if (state is WorkshopDetailLoaded) {
      final w = state.workshop;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.store, size: 64, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    w.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: w.isOpen ? const Color(0xFFECFDF3) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    w.isOpen ? 'Open' : 'Closed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: w.isOpen ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, size: 16, color: Color(0xFFF59E0B)),
                const SizedBox(width: 4),
                Text(
                  '${w.ratingAverage.toStringAsFixed(1)} (${w.reviewCount} reviews)',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            if (w.address != null) ...[
              const SizedBox(height: 12),
              LocationLink(
                address: w.address!,
                latitude: w.latitude,
                longitude: w.longitude,
              ),
            ],
            if (w.phone != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: Color(0xFF6B7280)),
                  const SizedBox(width: 4),
                  Text(w.phone!, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                ],
              ),
            ],
            if (w.description != null) ...[
              const SizedBox(height: 20),
              const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(w.description!, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280), height: 1.5)),
            ],
            if (w.services != null && w.services!.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: w.services!
                    .map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 12))))
                    .toList(),
              ),
            ],
            if (w.workingHours != null && w.workingHours!.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Working Hours', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...w.workingHours!.map((h) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(h.dayName ?? 'Day ${h.dayOfWeek}',
                            style: const TextStyle(fontSize: 14)),
                        Text(
                          h.isClosed ? 'Closed' : '${h.openTime ?? ''} - ${h.closeTime ?? ''}',
                          style: TextStyle(
                            fontSize: 14,
                            color: h.isClosed ? const Color(0xFFEF4444) : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.push('/customer/bookings/create', extra: w.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Book a Service', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
