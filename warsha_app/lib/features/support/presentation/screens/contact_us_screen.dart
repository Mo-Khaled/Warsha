import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

const _categories = [
  ('GENERAL', Icons.chat_bubble_outline_rounded),
  ('BUG', Icons.bug_report_outlined),
  ('BILLING', Icons.receipt_long_outlined),
  ('COMPLAINT', Icons.report_gmailerrorred_outlined),
];

String _categoryLabel(S l10n, String code) => switch (code) {
  'BUG' => l10n.categoryBug,
  'BILLING' => l10n.categoryBilling,
  'COMPLAINT' => l10n.categoryComplaint,
  _ => l10n.categoryGeneral,
};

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
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.contactUs,
      body: BlocConsumer<SupportTicketCubit, SupportTicketState>(
        listener: (context, state) {
          if (state is SupportTicketSubmitted) {
            _subjectController.clear();
            _messageController.clear();
            setState(() => _category = _categories.first.$1);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.ticketSubmitted),
                backgroundColor: context.appColors.success,
                action: SnackBarAction(
                  label: l10n.myTickets,
                  onPressed: () => context.push('/support/tickets'),
                ),
              ),
            );
          } else if (state is SupportTicketError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is SupportTicketLoading;

          return ListView(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              Text(
                l10n.howCanWeHelp,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a topic and tell us what happened. The support team can reply in My Tickets.',
                style: TextStyle(
                  color: context.appColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                enableBlur: false,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'What is this about?',
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((c) {
                          final selected = c.$1 == _category;
                          return ChoiceChip(
                            label: Text(_categoryLabel(l10n, c.$1)),
                            avatar: Icon(
                              c.$2,
                              size: 16,
                              color: selected
                                  ? context.appColors.textPrimary
                                  : context.appColors.textMuted,
                            ),
                            selected: selected,
                            onSelected: (_) => setState(() => _category = c.$1),
                            selectedColor: context.appColors.glowBlue,
                            backgroundColor: context.appColors.cardHighlight,
                            labelStyle: TextStyle(
                              color: selected
                                  ? context.appColors.textPrimary
                                  : context.appColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _subjectController,
                        label: l10n.subject,
                        hint: 'A short summary helps us route this quickly',
                        prefixIcon: const Icon(Icons.short_text_rounded),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? l10n.subjectRequired
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _messageController,
                        label: l10n.message,
                        hint:
                            'Include what you tried, any message you saw, and when it happened.',
                        maxLines: 5,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? l10n.messageRequired
                            : null,
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        text: l10n.submit,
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
