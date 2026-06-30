import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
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
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        } else if (state is AdminBroadcastError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.broadcast,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                label: Text(l10n.notificationType),
                initialSelection: _type,
                dropdownMenuEntries: [
                  DropdownMenuEntry(value: 'SYSTEM', label: l10n.system),
                  DropdownMenuEntry(value: 'PROMOTION', label: l10n.promotion),
                  DropdownMenuEntry(value: 'REMINDER', label: l10n.reminder),
                ],
                onSelected: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: 16),
              AppTextField(controller: _titleController, label: l10n.title),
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
                    onPressed: state is AdminBroadcastSubmitting
                        ? null
                        : _onSend,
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
          backgroundColor: Colors.orange,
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
