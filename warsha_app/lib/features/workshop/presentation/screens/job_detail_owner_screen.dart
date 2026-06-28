import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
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
    return BlocBuilder<JobDetailCubit, JobDetailState>(
      builder: (context, state) {
        final l10n = S.of(context)!;
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(l10n.jobDetails, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            centerTitle: true,
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, JobDetailState state) {
    final l10n = S.of(context)!;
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
                Expanded(child: Text(job.customerName ?? 'Customer',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                StatusBadge(status: job.status),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Vehicle', value: job.vehicleInfo ?? '—'),
            _InfoRow(label: 'Started', value: job.startedAt?.toString().split('.').first ?? 'Not started'),
            _InfoRow(label: 'Completed', value: job.completedAt?.toString().split('.').first ?? '—'),
            const SizedBox(height: 20),
            if (job.status == 'WAITING') ...[
              AppButton(
                text: l10n.startJob,
                onPressed: () => context.read<JobDetailCubit>().updateStatus(job.id, 'IN_PROGRESS'),
              ),
              const SizedBox(height: 12),
            ],
            if (job.status == 'IN_PROGRESS') ...[
              AppButton(
                text: l10n.markComplete,
                onPressed: () => context.read<JobDetailCubit>().updateStatus(job.id, 'COMPLETED'),
              ),
              const SizedBox(height: 12),
            ],
            if (job.status != 'COMPLETED' && job.status != 'CANCELLED') ...[
              Text(l10n.addNote, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write a note...',
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    final text = _noteController.text.trim();
                    if (text.isEmpty) return;
                    context.read<JobDetailCubit>().addNote(job.id, text);
                    _noteController.clear();
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.addNote),
                ),
              ),
            ],
            if (job.notes != null && job.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.notes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
                        Text(note.createdAt.toString().split('.').first,
                            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                      ],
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
