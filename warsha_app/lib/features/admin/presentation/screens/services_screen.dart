import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
        title: Text(l10n.services, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)), centerTitle: true),
      body: BlocBuilder<AdminLookupsCubit, AdminLookupsState>(
        builder: (context, state) {
          if (state is AdminLookupsLoading) return const LoadingIndicator();
          if (state is AdminLookupsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          if (state is AdminLookupsLoaded) {
            if (state.items.isEmpty) return EmptyState(icon: Icons.build, message: l10n.noServicesYet);
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _ServiceTile(
                item: state.items[index],
                onDelete: () => context.read<AdminLookupsCubit>().deleteService(state.items[index].id),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final LookupModel item;
  final VoidCallback onDelete;
  const _ServiceTile({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Row(children: [
        Expanded(child: Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
          onPressed: onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
      ]),
    );
  }
}
