import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_updates_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class PendingUpdatesScreen extends StatelessWidget {
  const PendingUpdatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
        title: Text(l10n.pendingUpdates, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)), centerTitle: true),
      body: BlocBuilder<AdminPendingUpdatesCubit, AdminPendingUpdatesState>(
        builder: (context, state) {
          if (state is AdminPendingUpdatesLoading) return const LoadingIndicator();
          if (state is AdminPendingUpdatesError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          if (state is AdminPendingUpdatesLoaded) {
            if (state.updates.isEmpty) return EmptyState(icon: Icons.check_circle_outline, message: l10n.noPendingUpdates);
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: state.updates.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final update = state.updates[index];
                return _UpdateCard(
                  update: update,
                  onApprove: () => context.read<AdminPendingUpdatesCubit>().approveUpdate(update.id),
                  onReject: () => context.read<AdminPendingUpdatesCubit>().rejectUpdate(update.id),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _UpdateCard extends StatelessWidget {
  final WorkshopPendingUpdateModel update;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _UpdateCard({required this.update, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Field: ${update.fieldName}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(children: [
          const SizedBox(width: 40, child: Text('Old', style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)))),
          Expanded(child: Text(update.oldValue ?? '—', style: const TextStyle(fontSize: 13))),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          const SizedBox(width: 40, child: Text('New', style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)))),
          Expanded(child: Text(update.newValue ?? '—', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 12),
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
      ]),
    );
  }
}
