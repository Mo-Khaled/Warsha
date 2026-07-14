import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? borderColor;
  final double opacity;
  final double blurRadius;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  /// Skips the [BackdropFilter] blur entirely — the card still gets its
  /// tinted background, border, and shadow, just without the real-time
  /// Gaussian blur behind it. Real-time blur is one of the more expensive
  /// things a mobile GPU does, and it's the least noticeable when many
  /// GlassCards are stacked in a scrolling list (e.g. search results),
  /// where set this to false to keep those screens smooth on cheap phones.
  final bool enableBlur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.borderColor,
    this.opacity = 0.72,
    this.blurRadius = 10.0,
    this.onTap,
    this.semanticsLabel,
    this.enableBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.appColors.card.withValues(alpha: opacity),
        borderRadius: borderRadius,
        border: Border.all(
            color: (borderColor ?? context.appColors.border)
                .withValues(alpha: 0.72)),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );

    final card = ClipRRect(
      borderRadius: borderRadius,
      child: enableBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
              child: content,
            )
          : content,
    );

    if (onTap == null) return card;

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: PressScale(
        onTap: onTap,
        profile: PressProfile.card,
        child: card,
      ),
    );
  }
}
