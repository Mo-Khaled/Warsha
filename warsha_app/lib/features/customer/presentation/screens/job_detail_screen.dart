import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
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
        return DarkScaffold(
          title: l10n.jobDetails,
          body: _buildBody(context, state, l10n),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, JobDetailState state, S l10n) {
    if (state is JobDetailLoading) return LoadingIndicator();
    if (state is JobDetailError) {
      return Center(
        child: Text(
          state.message,
          style: TextStyle(color: context.appColors.error),
        ),
      );
    }
    if (state is JobDetailLoaded) {
      final job = state.job;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    job.vehicleInfo ?? l10n.vehicle,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                StatusBadge(status: job.status),
              ],
            ),
            SizedBox(height: 20),
            // ── Info card ────────────────────────────────────────────
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.jobInfoLabel,
                    style: TextStyle(
                      color: context.appColors.textTertiary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: 12),
                  _InfoRow(
                    label: l10n.customer,
                    value: job.customerName ?? '—',
                  ),
                  Divider(
                    height: 1,
                    color: context.appColors.border.withValues(alpha: 0.5),
                  ),
                  _InfoRow(
                    label: l10n.startedLabel,
                    value: job.startedAt?.toString().split('.').first ??
                        l10n.pending,
                  ),
                  Divider(
                    height: 1,
                    color: context.appColors.border.withValues(alpha: 0.5),
                  ),
                  _InfoRow(
                    label: l10n.completed,
                    value: job.completedAt?.toString().split('.').first ?? '—',
                    isLast: true,
                  ),
                ],
              ),
            ),
            // ── Notes ────────────────────────────────────────────────
            if (job.notes != null && job.notes!.isNotEmpty) ...[
              SizedBox(height: 16),
              Text(
                l10n.notesLabel,
                style: TextStyle(
                  color: context.appColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              SizedBox(height: 10),
              ...job.notes!.map((note) => GlassCard(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.content,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          note.createdAt.toString().split('.').first,
                          style: TextStyle(
                            fontSize: 11,
                            color: context.appColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            // ── Write review CTA ─────────────────────────────────────
            if (job.status == 'COMPLETED') ...[
              SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => context.push('/customer/reviews/write'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appColors.glowBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.writeAReview,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return SizedBox.shrink();
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: context.appColors.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
