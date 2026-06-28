import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocBuilder<JobDetailCubit, JobDetailState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(l10n.jobDetails, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            centerTitle: true,
          ),
          body: _buildBody(context, state, l10n),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, JobDetailState state, S l10n) {
    if (state is JobDetailLoading) return const LoadingIndicator();
    if (state is JobDetailError) {
      return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
    }
    if (state is JobDetailLoaded) {
      final job = state.job;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(job.vehicleInfo ?? 'Vehicle',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                StatusBadge(status: job.status),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(label: l10n.customer, value: job.customerName ?? '—'),
            _InfoRow(label: 'Started', value: job.startedAt?.toString().split('.').first ?? l10n.pending),
            _InfoRow(label: l10n.completed, value: job.completedAt?.toString().split('.').first ?? '—'),
            if (job.notes != null && job.notes!.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(l10n.notes, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...job.notes!.map((note) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(note.content, style: const TextStyle(fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(
                          note.createdAt.toString().split('.').first,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                        ),
                      ],
                    ),
                  )),
            ],
            if (job.status == 'COMPLETED') ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => context.push('/customer/reviews/write'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(l10n.writeAReview, style: const TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
