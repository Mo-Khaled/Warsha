import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// App-themed pull-to-refresh: dark card background, blue glow spinner,
/// matching the rest of the dark UI instead of Flutter's default white/grey
/// indicator. `RefreshIndicator` doesn't support swapping its pull glyph for
/// custom artwork (only tinting it), so this stays a themed circular
/// indicator rather than a literal spinning-tire shape.
class TirePullToRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  TirePullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: context.appColors.glowBlue,
      backgroundColor: context.appColors.card,
      child: child,
    );
  }
}
