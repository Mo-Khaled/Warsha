import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/location_link.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_approvals_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class PendingApprovalsScreen extends StatelessWidget {
  const PendingApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.pendingApprovals,
      body: BlocBuilder<AdminPendingApprovalsCubit, AdminPendingApprovalsState>(
        builder: (context, state) {
          if (state is AdminPendingApprovalsLoading) return LoadingIndicator();
          if (state is AdminPendingApprovalsError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          if (state is AdminPendingApprovalsLoaded) {
            if (state.workshops.isEmpty) {
              return EmptyState(
                icon: Icons.check_circle_outline,
                message: l10n.noPendingApprovals,
              );
            }
            return ListView.separated(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
              itemCount: state.workshops.length,
              separatorBuilder: (_, _) => SizedBox(height: 12),
              itemBuilder: (context, index) => _ApprovalCard(
                workshop: state.workshops[index],
                onApprove: () => context
                    .read<AdminPendingApprovalsCubit>()
                    .approve(state.workshops[index].id),
                onReject: () =>
                    _showRejectDialog(context, state.workshops[index].id),
              ),
            );
          }
          return SizedBox.shrink();
        },
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String id) {
    final l10n = S.of(context)!;
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.rejectWorkshop,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: TextStyle(color: context.appColors.textPrimary),
          decoration: InputDecoration(
            hintText: l10n.reasonForRejection,
            hintStyle: TextStyle(color: context.appColors.textDisabled),
            filled: true,
            fillColor: context.appColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.appColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.appColors.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: context.appColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<AdminPendingApprovalsCubit>()
                  .reject(id, controller.text.trim());
            },
            child: Text(
              l10n.reject,
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  final WorkshopModel workshop;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ApprovalCard({
    required this.workshop,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            workshop.name,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          if (workshop.ownerName != null)
            Text(
              'Owner: ${workshop.ownerName}',
              style: TextStyle(fontSize: 13, color: context.appColors.textMuted),
            ),
          if ((workshop.phoneNumbers ?? []).isNotEmpty) ...[
            SizedBox(height: 4),
            Text(
              'Phone: ${workshop.phoneNumbers!.first.number}',
              style: TextStyle(fontSize: 13, color: context.appColors.textMuted),
            ),
          ],
          if (workshop.displayAddress != null) ...[
            SizedBox(height: 10),
            LocationLink(
              address: workshop.displayAddress!,
              latitude: workshop.latitude,
              longitude: workshop.longitude,
            ),
          ],
          if (workshop.description != null) ...[
            SizedBox(height: 8),
            Text(
              workshop.description!,
              style: TextStyle(
                fontSize: 13,
                color: context.appColors.textTertiary,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: 14),
          Divider(height: 1, color: context.appColors.border.withValues(alpha: 0.5)),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onReject,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.appColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context.appColors.error.withValues(alpha: 0.4),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.reject,
                      style: TextStyle(
                        color: context.appColors.error,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: onApprove,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.appColors.success.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context.appColors.success.withValues(alpha: 0.4),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.approve,
                      style: TextStyle(
                        color: context.appColors.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
