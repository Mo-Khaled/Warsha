import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dot_grid_painter.dart';

/// Standard dark scaffold used by all sub-screens in the app.
/// Renders the dark gradient + dot-grid background, an optional custom top bar,
/// and the provided body. The body should NOT include a Scaffold of its own.
class DarkScaffold extends StatelessWidget {
  final String? title;
  final Widget body;

  /// Extra widgets placed in the trailing (right) area of the top bar.
  final List<Widget>? actions;

  /// Whether to show the back arrow (true for sub-screens, false for root tabs).
  final bool showBack;

  const DarkScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.gradientTop,
                    AppColors.gradientMid,
                    AppColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: DotGridPainter())),
          SafeArea(bottom: false, child: _buildContent(context)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final hasActions = actions != null && actions!.isNotEmpty;
    if (title == null && !showBack && !hasActions) return body;

    return Column(
      children: [
        _TopBar(title: title, showBack: showBack, actions: actions),
        Expanded(child: body),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final String? title;
  final bool showBack;
  final List<Widget>? actions;

  const _TopBar({this.title, required this.showBack, this.actions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => context.pop(),
            )
          else
            const SizedBox(width: 48),
          Expanded(
            child: title != null
                ? Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (actions != null && actions!.isNotEmpty)
            Row(mainAxisSize: MainAxisSize.min, children: actions!)
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

