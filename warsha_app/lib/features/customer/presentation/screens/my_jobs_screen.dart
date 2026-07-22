import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class MyJobsScreen extends StatelessWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.myJobs,
      body: TirePullToRefresh(
        onRefresh: () => context.read<JobListCubit>().loadMyJobs(),
        child: BlocBuilder<JobListCubit, JobListState>(
          builder: (context, state) {
            if (state is JobListLoading || state is JobListInitial) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, _) => const SkeletonListItem(),
              );
            }
            if (state is JobListError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<JobListCubit>().loadMyJobs(),
              );
            }
            if (state is JobListLoaded) {
              if (state.jobs.isEmpty) {
                return EmptyState(
                  icon: Icons.build_outlined,
                  message: l10n.noJobs,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: state.jobs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final job = state.jobs[index];
                  return EntranceFadeSlide(
                    delay: Duration(milliseconds: 60 * index),
                    child: _JobCard(
                      key: ValueKey(job.id),
                      job: job,
                      onTap: () => context.push('/customer/jobs/${job.id}'),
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
}

class _JobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onTap;

  const _JobCard({super.key, required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
                  Icons.build_rounded,
                  color: context.appColors.glowBlue,
                  size: 18,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  job.vehicleInfo ?? S.of(context)!.vehicle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(status: job.status),
            ],
          ),
          if (job.customerName != null) ...[
            SizedBox(height: 8),
            Text(
              job.customerName!,
              style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
            ),
          ],
          SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 13,
                color: context.appColors.textTertiary,
              ),
              SizedBox(width: 4),
              Text(
                job.startedAt?.toString().split('.').first ??
                    S.of(context)!.pending,
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
