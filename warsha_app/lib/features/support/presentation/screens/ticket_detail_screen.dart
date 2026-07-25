import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _commentController = TextEditingController();
  int? _rating;
  bool? _isSolved;

  @override
  void initState() {
    super.initState();
    context.read<SupportTicketDetailCubit>().load(widget.ticketId);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: S.of(context)!.ticketDetails,
      body: BlocConsumer<SupportTicketDetailCubit, SupportTicketDetailState>(
        listener: (context, state) {
          if (state is SupportTicketDetailLoaded &&
              state.feedbackError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.feedbackError!),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SupportTicketDetailLoading)
            return const LoadingIndicator();
          if (state is SupportTicketDetailError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          final loaded = state as SupportTicketDetailLoaded;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              _TicketSection(
                label: S.of(context)!.yourRequest,
                title: loaded.ticket.subject,
                body: loaded.ticket.message,
                timestamp: loaded.ticket.createdAt,
              ),
              const SizedBox(height: 14),
              _TicketSection(
                label: S.of(context)!.supportResponse,
                title: loaded.ticket.status.replaceAll('_', ' '),
                body: loaded.ticket.adminResponse ?? S.of(context)!.underReview,
                timestamp: loaded.ticket.resolvedAt,
              ),
              if (_canGiveFeedback(loaded.ticket)) ...[
                const SizedBox(height: 14),
                _FeedbackCard(
                  isSubmitting: loaded.isSubmitting,
                  isSolved: _isSolved,
                  rating: _rating,
                  commentController: _commentController,
                  onSolvedChanged: (value) => setState(() => _isSolved = value),
                  onRatingChanged: (value) => setState(() => _rating = value),
                  onSubmit: _isSolved == null || (_isSolved! && _rating == null)
                      ? null
                      : () => context
                            .read<SupportTicketDetailCubit>()
                            .submitFeedback(
                              isSolved: _isSolved!,
                              rating: _rating,
                              comment: _commentController.text,
                            ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  bool _canGiveFeedback(SupportTicketModel ticket) =>
      ticket.status == 'RESOLVED' &&
      ticket.adminResponse?.trim().isNotEmpty == true &&
      ticket.customerFeedbackAt == null;
}

class _TicketSection extends StatelessWidget {
  const _TicketSection({
    required this.label,
    required this.title,
    required this.body,
    required this.timestamp,
  });
  final String label;
  final String title;
  final String body;
  final DateTime? timestamp;

  @override
  Widget build(BuildContext context) => GlassCard(
    enableBlur: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: context.appColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: TextStyle(color: context.appColors.textMuted, height: 1.45),
        ),
        if (timestamp != null) ...[
          const SizedBox(height: 10),
          Text(
            DateFormat.yMMMd().add_jm().format(timestamp!),
            style: TextStyle(
              color: context.appColors.textTertiary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    ),
  );
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.isSubmitting,
    required this.isSolved,
    required this.rating,
    required this.commentController,
    required this.onSolvedChanged,
    required this.onRatingChanged,
    required this.onSubmit,
  });
  final bool isSubmitting;
  final bool? isSolved;
  final int? rating;
  final TextEditingController commentController;
  final ValueChanged<bool> onSolvedChanged;
  final ValueChanged<int> onRatingChanged;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) => GlassCard(
    enableBlur: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          S.of(context)!.wasThisSolved,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isSubmitting ? null : () => onSolvedChanged(true),
                child: Text(S.of(context)!.yes),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: isSubmitting ? null : () => onSolvedChanged(false),
                child: Text(S.of(context)!.no),
              ),
            ),
          ],
        ),
        if (isSolved == true) ...[
          const SizedBox(height: 14),
          Text(
            S.of(context)!.rateSupportExperience,
            style: TextStyle(color: context.appColors.textMuted),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: isSubmitting
                    ? null
                    : () => onRatingChanged(index + 1),
                icon: Icon(
                  index < (rating ?? 0)
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: context.appColors.warning,
                ),
              ),
            ),
          ),
        ] else if (isSolved == false) ...[
          const SizedBox(height: 14),
          AppTextField(
            controller: commentController,
            label: S.of(context)!.whatStillNeedsHelp,
            maxLines: 3,
          ),
        ],
        const SizedBox(height: 16),
        AppButton(
          text: S.of(context)!.sendFeedback,
          isLoading: isSubmitting,
          onPressed: onSubmit,
        ),
      ],
    ),
  );
}
