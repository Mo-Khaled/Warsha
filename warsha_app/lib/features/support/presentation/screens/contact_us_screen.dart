import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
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
              const SnackBar(
                content: Text('Your ticket has been submitted.'),
                backgroundColor: AppColors.success,
              ),
            );
            context.read<SupportTicketCubit>().loadMyTickets();
          } else if (state is SupportTicketError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        builder: (context, state) {
          final tickets = state is SupportTicketListLoaded ? state.tickets : <SupportTicketModel>[];
          final isSubmitting = state is SupportTicketLoading;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              GlassCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'How can we help?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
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
                              color: selected ? Colors.white : AppColors.textMuted,
                            ),
                            selected: selected,
                            onSelected: (_) => setState(() => _category = c.$1),
                            selectedColor: AppColors.glowBlue,
                            backgroundColor: AppColors.darkCardHighlight,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : AppColors.textMuted,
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
              const SizedBox(height: 24),
              const Text(
                'Your Tickets',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (state is SupportTicketLoading && tickets.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: LoadingIndicator(),
                )
              else if (tickets.isEmpty)
                const EmptyState(
                  icon: Icons.support_agent_rounded,
                  message: 'You haven\'t submitted any tickets yet.',
                )
              else
                ...tickets.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TicketTile(ticket: t),
                    )),
            ],
          );
        },
      ),
    );
  }
}

class _TicketTile extends StatelessWidget {
  final SupportTicketModel ticket;

  const _TicketTile({required this.ticket});

  Color get _statusColor {
    switch (ticket.status) {
      case 'RESOLVED':
        return AppColors.success;
      case 'IN_PROGRESS':
        return AppColors.glowBlue;
      case 'CLOSED':
        return AppColors.textMuted;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ticket.status.replaceAll('_', ' '),
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ticket.message,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (ticket.adminResponse != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.darkCardHighlight,
                borderRadius: BorderRadius.circular(8),
                border: const Border(
                  left: BorderSide(color: AppColors.glowBlue, width: 3),
                ),
              ),
              child: Text(
                ticket.adminResponse!,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            timeago.format(ticket.createdAt),
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
