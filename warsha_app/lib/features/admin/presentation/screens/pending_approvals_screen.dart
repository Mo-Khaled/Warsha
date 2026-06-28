import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/location_link.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_approvals_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class PendingApprovalsScreen extends StatelessWidget {
  const PendingApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
        title: Text(l10n.pendingApprovals, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)), centerTitle: true),
      body: BlocBuilder<AdminPendingApprovalsCubit, AdminPendingApprovalsState>(
        builder: (context, state) {
          if (state is AdminPendingApprovalsLoading) return const LoadingIndicator();
          if (state is AdminPendingApprovalsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          if (state is AdminPendingApprovalsLoaded) {
            if (state.workshops.isEmpty) return EmptyState(icon: Icons.check_circle_outline, message: l10n.noPendingApprovals);
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: state.workshops.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _ApprovalCard(
                workshop: state.workshops[index],
                onApprove: () => context.read<AdminPendingApprovalsCubit>().approve(state.workshops[index].id),
                onReject: () => _showRejectDialog(context, state.workshops[index].id),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String id) {
    final l10n = S.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.rejectWorkshop),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.reasonForRejection), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AdminPendingApprovalsCubit>().reject(id, controller.text.trim());
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            child: Text(l10n.reject, style: const TextStyle(color: Colors.white)),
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

  const _ApprovalCard({required this.workshop, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(workshop.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          if (workshop.ownerName != null) Text('Owner: ${workshop.ownerName}', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          if (workshop.phone != null) ...[
            const SizedBox(height: 4),
            Text('Phone: ${workshop.phone}', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          ],
          if (workshop.address != null) ...[
            const SizedBox(height: 8),
            LocationLink(address: workshop.address!, latitude: workshop.latitude, longitude: workshop.longitude),
          ],
          if (workshop.description != null) ...[
            const SizedBox(height: 8),
            Text(workshop.description!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)), maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: onReject,
              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFEF4444), side: const BorderSide(color: Color(0xFFEF4444)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text(S.of(context)!.reject))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: onApprove,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text(S.of(context)!.approve, style: const TextStyle(color: Colors.white)))),
          ]),
        ],
      ),
    );
  }
}
