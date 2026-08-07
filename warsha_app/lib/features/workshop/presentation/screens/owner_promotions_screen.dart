import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/data/models/workshop_announcement_request_model.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/owner_promotions_cubit.dart';

class OwnerPromotionsScreen extends StatefulWidget {
  const OwnerPromotionsScreen({super.key});

  @override
  State<OwnerPromotionsScreen> createState() => _OwnerPromotionsScreenState();
}

class _OwnerPromotionsScreenState extends State<OwnerPromotionsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OwnerPromotionsCubit>().loadMyPromotions();
  }

  Future<void> _openForm({AnnouncementModel? existing}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _PromotionForm(
        existing: existing,
        onSubmit: (request) {
          final cubit = context.read<OwnerPromotionsCubit>();
          existing == null
              ? cubit.createPromotion(request)
              : cubit.updatePromotion(existing.id, request);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'Promotions & Offers',
      actions: [
        IconButton(
          icon: Icon(Icons.add_rounded, color: context.appColors.textPrimary),
          onPressed: () => _openForm(),
        ),
      ],
      body: BlocBuilder<OwnerPromotionsCubit, OwnerPromotionsState>(
        builder: (context, state) {
          if (state is OwnerPromotionsLoading ||
              state is OwnerPromotionsInitial) {
            return const LoadingIndicator();
          }
          if (state is OwnerPromotionsError) {
            return ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<OwnerPromotionsCubit>().loadMyPromotions(),
            );
          }
          final promotions = (state as OwnerPromotionsLoaded).promotions;
          return TirePullToRefresh(
            onRefresh: () =>
                context.read<OwnerPromotionsCubit>().loadMyPromotions(),
            child: promotions.isEmpty
                ? const EmptyState(
                    icon: Icons.campaign_outlined,
                    message:
                        'No promotions yet. Tap + to create one for customers to see.',
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    itemCount: promotions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _PromotionCard(
                      key: ValueKey(promotions[index].id),
                      promotion: promotions[index],
                      onEdit: () => _openForm(existing: promotions[index]),
                      onDelete: () => context
                          .read<OwnerPromotionsCubit>()
                          .deletePromotion(promotions[index].id),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _PromotionCard extends StatelessWidget {
  final AnnouncementModel promotion;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PromotionCard({
    super.key,
    required this.promotion,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  promotion.title,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      (promotion.isActive
                              ? context.appColors.success
                              : context.appColors.textMuted)
                          .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  promotion.isActive ? 'Active' : 'Hidden',
                  style: TextStyle(
                    color: promotion.isActive
                        ? context.appColors.success
                        : context.appColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            promotion.body,
            style: TextStyle(
              color: context.appColors.textMuted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (promotion.validUntil != null) ...[
            SizedBox(height: 8),
            Text(
              'Valid until ${DateFormat.yMMMd().format(promotion.validUntil!)}',
              style: TextStyle(
                color: context.appColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onEdit,
                child: Text(
                  'Edit',
                  style: TextStyle(color: context.appColors.glowBlue),
                ),
              ),
              TextButton(
                onPressed: onDelete,
                child: Text(
                  'Delete',
                  style: TextStyle(color: context.appColors.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromotionForm extends StatefulWidget {
  final AnnouncementModel? existing;
  final void Function(WorkshopAnnouncementRequestModel request) onSubmit;

  const _PromotionForm({required this.existing, required this.onSubmit});

  @override
  State<_PromotionForm> createState() => _PromotionFormState();
}

class _PromotionFormState extends State<_PromotionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.existing?.title,
  );
  late final _bodyController = TextEditingController(
    text: widget.existing?.body,
  );
  late DateTime? _validUntil = widget.existing?.validUntil;
  late bool _isActive = widget.existing?.isActive ?? true;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickValidUntil() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _validUntil ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _validUntil = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      WorkshopAnnouncementRequestModel(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        validUntil: _validUntil,
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'New Promotion' : 'Edit Promotion',
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 16),
            AppTextField(
              controller: _titleController,
              label: 'Title',
              hint: 'e.g. "20% Off Brake Service This Week"',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            SizedBox(height: 16),
            AppTextField(
              controller: _bodyController,
              label: 'Details',
              hint:
                  'Mention the discount, deadline, and any conditions customers should know.',
              maxLines: 3,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickValidUntil,
                    icon: Icon(Icons.event_outlined),
                    label: Text(
                      _validUntil == null
                          ? 'No expiry'
                          : DateFormat.yMMMd().format(_validUntil!),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Switch(
                  value: _isActive,
                  activeTrackColor: context.appColors.glowBlue.withValues(
                    alpha: 0.5,
                  ),
                  activeThumbColor: context.appColors.glowBlue,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ],
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appColors.glowBlue,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(widget.existing == null ? 'Create' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
