import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';

const _categories = [
  ('GENERAL', 'General', Icons.chat_bubble_outline_rounded),
  ('BUG', 'Report a Problem', Icons.bug_report_outlined),
  ('BILLING', 'Billing', Icons.receipt_long_outlined),
  ('COMPLAINT', 'Complaint', Icons.report_gmailerrorred_outlined),
];

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _category = _categories.first.$1;

  @override
  void initState() {
    super.initState();
    context.read<SupportTicketCubit>().loadMyTickets();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SupportTicketCubit>().submitTicket(
          category: _category,
          subject: _subjectController.text.trim(),
          message: _messageController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Contact Us',
      body: BlocConsumer<SupportTicketCubit, SupportTicketState>(
        listener: (context, state) {
          if (state is SupportTicketSubmitted) {
            _subjectController.clear();
            _messageController.clear();
            setState(() => _category = _categories.first.$1);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Your ticket has been submitted.'),
                backgroundColor: context.appColors.success,
              ),
            );
          } else if (state is SupportTicketError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: context.appColors.error),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is SupportTicketLoading;

          return ListView(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              GlassCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'How can we help?',
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((c) {
                          final selected = c.$1 == _category;
                          return ChoiceChip(
                            label: Text(c.$2),
                            avatar: Icon(
                              c.$3,
                              size: 16,
                              color: selected ? context.appColors.textPrimary : context.appColors.textMuted,
                            ),
                            selected: selected,
                            onSelected: (_) => setState(() => _category = c.$1),
                            selectedColor: context.appColors.glowBlue,
                            backgroundColor: context.appColors.cardHighlight,
                            labelStyle: TextStyle(
                              color: selected ? context.appColors.textPrimary : context.appColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _subjectController,
                        label: 'Subject',
                        prefixIcon: const Icon(Icons.short_text_rounded),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Subject is required' : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _messageController,
                        label: 'Message',
                        maxLines: 5,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Message is required' : null,
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        text: 'Submit',
                        isLoading: isSubmitting,
                        onPressed: isSubmitting ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
