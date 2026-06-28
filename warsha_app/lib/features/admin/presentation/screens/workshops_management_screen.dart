import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_workshops_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class WorkshopsManagementScreen extends StatelessWidget {
  const WorkshopsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(l10n.workshops, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: BlocBuilder<AdminWorkshopsCubit, AdminWorkshopsState>(
                builder: (context, state) {
                  if (state is AdminWorkshopsLoading) return const LoadingIndicator();
                  if (state is AdminWorkshopsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  if (state is AdminWorkshopsLoaded) {
                    if (state.workshops.isEmpty) return const EmptyState(icon: Icons.store_outlined, message: 'No workshops');
                    return ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: state.workshops.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final w = state.workshops[index];
                        return _WorkshopTile(
                          workshop: w,
                          onSuspend: () => context.read<AdminWorkshopsCubit>().suspendWorkshop(w.id),
                          onRestore: () => context.read<AdminWorkshopsCubit>().restoreWorkshop(w.id),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkshopTile extends StatelessWidget {
  final WorkshopModel workshop;
  final VoidCallback onSuspend;
  final VoidCallback onRestore;

  const _WorkshopTile({required this.workshop, required this.onSuspend, required this.onRestore});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(workshop.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            StatusBadge(status: workshop.approvalStatus),
          ]),
          const SizedBox(height: 4),
          if (workshop.address != null) Text(workshop.address!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.star, size: 12, color: Color(0xFFF59E0B)),
            const SizedBox(width: 4),
            Text('${workshop.ratingAverage.toStringAsFixed(1)} (${workshop.reviewCount})',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          ]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (workshop.approvalStatus == 'APPROVED' && workshop.isActive)
              TextButton(onPressed: onSuspend, child: Text(S.of(context)!.suspend, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13))),
            if (workshop.approvalStatus == 'SUSPENDED')
              TextButton(onPressed: onRestore, child: Text(S.of(context)!.restore, style: const TextStyle(color: Color(0xFF22C55E), fontSize: 13))),
          ]),
        ],
      ),
    );
  }
}
