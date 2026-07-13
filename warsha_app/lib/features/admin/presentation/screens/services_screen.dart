import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.services,
      body: BlocBuilder<AdminLookupsCubit, AdminLookupsState>(
        builder: (context, state) {
          if (state is AdminLookupsLoading) return LoadingIndicator();
          if (state is AdminLookupsError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          if (state is AdminServicesLoaded) {
            if (state.services.isEmpty) {
              return EmptyState(
                icon: Icons.build_rounded,
                message: l10n.noServicesYet,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              itemCount: state.services.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _ServiceTile(
                item: state.services[index],
                onDelete: () => context
                    .read<AdminLookupsCubit>()
                    .deleteService(state.services[index].id),
                onRequiresMileageChanged: (value) => context
                    .read<AdminLookupsCubit>()
                    .updateServiceRequiresMileage(state.services[index], value),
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
  final ServiceModel item;
  final VoidCallback onDelete;
  final ValueChanged<bool> onRequiresMileageChanged;

  const _ServiceTile({
    required this.item,
    required this.onDelete,
    required this.onRequiresMileageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xFF059669).withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.build_rounded,
                  size: 18,
                  color: Color(0xFF059669),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.appColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.appColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: context.appColors.error,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Requires mileage at booking',
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
              Switch(
                value: item.requiresMileage,
                onChanged: onRequiresMileageChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
