import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class BrandModelsScreen extends StatelessWidget {
  const BrandModelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
        title: Text(
          l10n.brandsAndModels,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: context.appColors.glowBlue,
        foregroundColor: context.appColors.textPrimary,
        elevation: 4,
        onPressed: () => _showAddDialog(context),
        child: Icon(Icons.add_rounded),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColors.gradientTop,
                    context.appColors.gradientMid,
                    context.appColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: BlocBuilder<AdminLookupsCubit, AdminLookupsState>(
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
                  if (state is AdminLookupsLoaded) {
                    if (state.items.isEmpty) {
                      return EmptyState(
                        icon: Icons.directions_car_rounded,
                        message: l10n.noBrandsYet,
                      );
                    }
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 100),
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => SizedBox(height: 10),
                      itemBuilder: (context, index) => _LookupTile(
                        item: state.items[index],
                        onDelete: () => context
                            .read<AdminLookupsCubit>()
                            .deleteBrand(state.items[index].id),
                      ),
                    );
                  }
                  return SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final l10n = S.of(context)!;
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.addBrand,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: context.appColors.textPrimary),
          decoration: InputDecoration(
            hintText: l10n.brandName,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: context.appColors.glowBlue,
                width: 1.5,
              ),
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
              if (controller.text.trim().isNotEmpty) {
                context.read<AdminLookupsCubit>().createBrand(
                  controller.text.trim(),
                );
              }
            },
            child: Text(
              'Add',
              style: TextStyle(
                color: context.appColors.glowBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LookupTile extends StatelessWidget {
  final LookupModel item;
  final VoidCallback onDelete;

  const _LookupTile({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.directions_car_rounded,
              size: 18,
              color: context.appColors.glowBlue,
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
                border: Border.all(
                  color: context.appColors.error.withValues(alpha: 0.3),
                ),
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
    );
  }
}
