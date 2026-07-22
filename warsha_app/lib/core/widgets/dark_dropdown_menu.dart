import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// Shared dark-theme-aware dropdown used by the vehicle and booking forms —
/// previously duplicated verbatim in both screens.
class DarkDropdownMenu<T> extends StatelessWidget {
  final String label;
  final List<DropdownMenuEntry<T>> items;
  final T? initialValue;
  final bool enabled;
  final ValueChanged<T?> onSelected;

  const DarkDropdownMenu({
    super.key,
    required this.label,
    required this.items,
    required this.onSelected,
    this.initialValue,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      expandedInsets: EdgeInsets.zero,
      enabled: enabled,
      label: Text(label),
      initialSelection: initialValue,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(context.appColors.card),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: context.appColors.card,
        filled: true,
        labelStyle: TextStyle(color: context.appColors.textMuted),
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
          borderSide: BorderSide(color: context.appColors.glowBlue, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: context.appColors.border.withValues(alpha: 0.4),
          ),
        ),
      ),
      textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: context.appColors.textPrimary,
            fontSize: 15,
          ),
      dropdownMenuEntries: items,
      onSelected: onSelected,
    );
  }
}
