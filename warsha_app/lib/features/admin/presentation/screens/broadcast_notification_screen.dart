import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_broadcast_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class BroadcastNotificationScreen extends StatefulWidget {
  const BroadcastNotificationScreen({super.key});

  @override
  State<BroadcastNotificationScreen> createState() =>
      _BroadcastNotificationScreenState();
}

class _BroadcastNotificationScreenState
    extends State<BroadcastNotificationScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _type = 'SYSTEM';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocListener<AdminBroadcastCubit, AdminBroadcastState>(
      listener: (context, state) {
        if (state is AdminBroadcastSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.notificationSent),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is AdminBroadcastError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: DarkScaffold(
        title: l10n.broadcast,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Type selector ────────────────────────────────────
              const Text(
                'TYPE',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _TypeChip(
                    label: l10n.system,
                    value: 'SYSTEM',
                    selected: _type == 'SYSTEM',
                    onTap: () => setState(() => _type = 'SYSTEM'),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: l10n.promotion,
                    value: 'PROMOTION',
                    selected: _type == 'PROMOTION',
                    onTap: () => setState(() => _type = 'PROMOTION'),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: l10n.reminder,
                    value: 'REMINDER',
                    selected: _type == 'REMINDER',
                    onTap: () => setState(() => _type = 'REMINDER'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _titleController,
                label: l10n.title,
                prefixIcon: const Icon(Icons.title_rounded),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _messageController,
                label: l10n.message,
                maxLines: 5,
              ),
              const Spacer(),
              BlocBuilder<AdminBroadcastCubit, AdminBroadcastState>(
                builder: (context, state) {
                  return AppButton(
                    text: l10n.sendNotification,
                    onPressed:
                        state is AdminBroadcastSubmitting ? null : _onSend,
                    isLoading: state is AdminBroadcastSubmitting,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSend() {
    final l10n = S.of(context)!;
    if (_titleController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillAllFields),
          backgroundColor: const Color(0xFFF59E0B),
        ),
      );
      return;
    }
    context.read<AdminBroadcastCubit>().send(
          AdminBroadcastRequestModel(
            type: _type,
            title: _titleController.text.trim(),
            message: _messageController.text.trim(),
          ),
        );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.glowBlue : AppColors.darkCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.glowBlue : AppColors.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFF9CA3AF),
          ),
        ),
      ),
    );
  }
}
