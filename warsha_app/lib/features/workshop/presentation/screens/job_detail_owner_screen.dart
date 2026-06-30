import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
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
      return Center(
        child: Text(
          state.message,
          style: const TextStyle(color: AppColors.error),
        ),
      );
    }
    if (state is JobDetailLoaded) {
      final job = state.job;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'JOB INFO',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Vehicle',
                    value: job.vehicleInfo ?? '—',
                  ),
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
                    value: job.completedAt?.toString().split('.').first ?? '—',
                    isLast: true,
                  ),
                ],
              ),
            ),
            // ── Status actions ───────────────────────────────────────
            if (job.status == 'WAITING') ...[
              const SizedBox(height: 16),
              AppButton(
                text: l10n.startJob,
                onPressed: () => context
                    .read<JobDetailCubit>()
                    .updateStatus(job.id, 'IN_PROGRESS'),
              ),
            ],
            if (job.status == 'IN_PROGRESS') ...[
              const SizedBox(height: 16),
              AppButton(
                text: l10n.markComplete,
                onPressed: () => context
                    .read<JobDetailCubit>()
                    .updateStatus(job.id, 'COMPLETED'),
              ),
            ],
            // ── Add note ─────────────────────────────────────────────
            if (job.status != 'COMPLETED' && job.status != 'CANCELLED') ...[
              const SizedBox(height: 20),
              Text(
                l10n.addNote,
                style: const TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Write a note...',
                  hintStyle: const TextStyle(color: Color(0xFF4B5563)),
                  filled: true,
                  fillColor: AppColors.darkCard,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.glowBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    final text = _noteController.text.trim();
                    if (text.isEmpty) return;
                    context.read<JobDetailCubit>().addNote(job.id, text);
                    _noteController.clear();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.glowBlue.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.glowBlue.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: AppColors.glowBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.addNote,
                          style: const TextStyle(
                            color: AppColors.glowBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            // ── Notes list ───────────────────────────────────────────
            if (job.notes != null && job.notes!.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'NOTES',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              ...job.notes!.map((note) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note.content,
                            style: const TextStyle(
                              color: Color(0xFFE5E7EB),
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            note.createdAt.toString().split('.').first,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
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
            style: const TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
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
