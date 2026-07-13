import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// A first-letter avatar used wherever we'd want a brand/workshop logo but
/// no such image field exists on the model ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â an honest placeholder rather
/// than a fabricated logo.
class MonogramAvatar extends StatelessWidget {
  final String name;
  final double size;
  final BorderRadius borderRadius;
  final Color? background;
  final Color? foreground;

  const MonogramAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final background = this.background ?? context.appColors.card;
    final foreground = this.foreground ?? context.appColors.textPrimary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: borderRadius),
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: foreground,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
