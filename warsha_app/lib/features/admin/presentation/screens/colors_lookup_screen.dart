import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ColorsLookupScreen extends StatelessWidget {
  const ColorsLookupScreen({super.key});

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
          l10n.colors,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: context.appColors.purple,
        foregroundColor: context.appColors.textPrimary,
        elevation: 4,
        onPressed: () => _showColorDialog(context),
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
                        icon: Icons.palette_rounded,
                        message: l10n.noColorsYet,
                      );
                    }
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 100),
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => SizedBox(height: 10),
                      itemBuilder: (context, index) => _ColorTile(
                        item: state.items[index],
                        onEdit: () => _showColorDialog(
                          context,
                          existing: state.items[index],
                        ),
                        onDelete: () => context
                            .read<AdminLookupsCubit>()
                            .deleteColor(state.items[index].id),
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

  void _showColorDialog(BuildContext context, {LookupModel? existing}) {
    final l10n = S.of(context)!;
    final nameController = TextEditingController(text: existing?.name);
    final nameArController = TextEditingController(text: existing?.nameAr);
    final isEditing = existing != null;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEditing ? l10n.editColor : l10n.addColor,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              style: TextStyle(color: context.appColors.textPrimary),
              decoration: _colorInputDecoration(context, l10n.colorName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameArController,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: context.appColors.textPrimary),
              decoration: _colorInputDecoration(context, l10n.arabicColorName),
            ),
          ],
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
              final name = nameController.text.trim();
              final nameAr = nameArController.text.trim();
              if (name.isEmpty || nameAr.isEmpty) return;
              Navigator.pop(ctx);
              if (isEditing) {
                context.read<AdminLookupsCubit>().updateColor(
                  existing.id,
                  name,
                  nameAr,
                );
              } else {
                context.read<AdminLookupsCubit>().createColor(name, nameAr);
              }
            },
            child: Text(
              isEditing ? l10n.save : l10n.addColor,
              style: TextStyle(
                color: context.appColors.purple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _colorInputDecoration(BuildContext context, String hint) =>
      InputDecoration(
        hintText: hint,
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
          borderSide: BorderSide(color: context.appColors.purple, width: 1.5),
        ),
      );
}

class _ColorTile extends StatelessWidget {
  final LookupModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ColorTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.appColors.purple.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.palette_rounded,
              size: 18,
              color: context.appColors.purple,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.nameAr?.isNotEmpty ?? false)
                  Text(
                    item.nameAr!,
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: context.appColors.purple.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 16,
                color: context.appColors.purple,
              ),
            ),
          ),
          const SizedBox(width: 8),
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
