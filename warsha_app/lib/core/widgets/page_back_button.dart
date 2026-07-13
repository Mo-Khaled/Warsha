import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

/// A back arrow that only renders when there is actually a route to pop
/// back to. Used on screens that are reachable both as a bottom-nav tab
/// root (no back needed) and as a pushed sub-page (needs a way back).
class PageBackButton extends StatelessWidget {
  PageBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Navigator.canPop(context)) return SizedBox.shrink();
    return IconButton(
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: context.appColors.textPrimary,
        size: 20,
      ),
      onPressed: () => context.pop(),
    );
  }
}
