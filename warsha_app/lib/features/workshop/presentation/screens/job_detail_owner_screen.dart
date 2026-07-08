import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/core/widgets/success_overlay.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class JobDetailOwnerScreen extends StatefulWidget {
  const JobDetailOwnerScreen({super.key});

  @override
  State<JobDetailOwnerScreen> createState() => _JobDetailOwnerScreenState();
}

class _JobDetailOwnerScreenState extends State<JobDetailOwnerScreen> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submitNote(BuildContext context, String jobId) {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    context.read<JobDetailCubit>().addNote(jobId, text);
    _noteController.clear();
    SuccessOverlay.show(context, S.of(context)!.noteSaved);
  }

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
    if (state is JobDetailLoading) return const LoadingIndicator();

    if (state is JobDetailError) {
      return ErrorView(
        message: state.message,
        onRetry: null,
      );
    }

    if (state is JobDetailLoaded) {
      final job = state.job;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────
            EntranceFadeSlide(
              delay: Duration.zero,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      job.customerName ?? 'Customer',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusBadge(status: job.status),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ── Info card ────────────────────────────────────────────
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 60),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(label: l10n.jobInfo),
                    const SizedBox(height: 12),
                    _InfoRow(label: l10n.vehicle, value: job.vehicleInfo ?? '—'),
                    Divider(
                      height: 1,
                      color: AppColors.darkBorder.withValues(alpha: 0.5),
                    ),
                    _InfoRow(
                      label: 'Started',
                      value: job.startedAt?.toString().split('.').first ??
                          'Not started',
                    ),
                    Divider(
                      height: 1,
                      color: AppColors.darkBorder.withValues(alpha: 0.5),
                    ),
                    _InfoRow(
                      label: 'Completed',
                      value:
                          job.completedAt?.toString().split('.').first ?? '—',
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ),
            // ── Status actions ───────────────────────────────────────
            if (job.status == 'WAITING') ...[
              const SizedBox(height: 16),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 120),
                child: AppButton(
                  text: l10n.startJob,
                  onPressed: () => context
                      .read<JobDetailCubit>()
                      .updateStatus(job.id, 'IN_PROGRESS'),
                ),
              ),
            ],
            if (job.status == 'IN_PROGRESS') ...[
              const SizedBox(height: 16),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 120),
                child: AppButton(
                  text: l10n.markComplete,
                  onPressed: () => context
                      .read<JobDetailCubit>()
                      .updateStatus(job.id, 'COMPLETED'),
                ),
              ),
            ],
            // ── Add note ─────────────────────────────────────────────
            if (job.status != 'COMPLETED' && job.status != 'CANCELLED') ...[
              const SizedBox(height: 20),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(label: l10n.addNote),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _noteController,
                      hint: 'Write a note...',
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitNote(context, job.id),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: 140,
                        child: AppButton(
                          text: l10n.addNote,
                          isOutlined: true,
                          icon: Icons.add_rounded,
                          onPressed: () => _submitNote(context, job.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // ── Notes list ───────────────────────────────────────────
            if (job.notes != null && job.notes!.isNotEmpty) ...[
              const SizedBox(height: 20),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(label: l10n.jobNotes),
                    const SizedBox(height: 8),
                    ...job.notes!.map(
                      (note) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.content,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                note.createdAt.toString().split('.').first,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
  final bool isLast;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
