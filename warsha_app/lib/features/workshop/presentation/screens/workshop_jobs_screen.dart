import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class WorkshopJobsScreen extends StatelessWidget {
  const WorkshopJobsScreen({super.key});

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
              child: Text(l10n.jobs, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: BlocBuilder<JobListCubit, JobListState>(
                builder: (context, state) {
                  if (state is JobListLoading) return const LoadingIndicator();
                  if (state is JobListError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  if (state is JobListLoaded) {
                    if (state.jobs.isEmpty) {
                      return EmptyState(icon: Icons.build_outlined, message: l10n.noJobs);
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: state.jobs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final job = state.jobs[index];
                        return _JobCard(
                          job: job,
                          onTap: () => context.push('/workshop/jobs/${job.id}'),
                        );
                      },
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

class _JobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onTap;

  const _JobCard({required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.customerName ?? 'Customer',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(job.vehicleInfo ?? '', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 13, color: Color(0xFF6B7280)),
                      const SizedBox(width: 4),
                      Text(job.createdAt.toString().split('.').first,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                    ],
                  ),
                ],
              ),
            ),
            StatusBadge(status: job.status),
          ],
        ),
      ),
    );
  }
}
