import 'package:flutter/material.dart';
import 'package:warsha_app/core/utils/haptics.dart';

/// Named press-feel presets so a button, a card, and a stat tile don't all
/// animate identically — each context gets a deliberately different feel
/// instead of the same scale-down reused everywhere with no variation.
enum PressProfile {
  /// Snappy and tactile, for things you *act* on (buttons, the AI FAB).
  button(scaleTo: 0.97, duration: Duration(milliseconds: 90), reverseDuration: Duration(milliseconds: 90), curve: Curves.easeOut),

  /// Barely-there, for things you *navigate* to rather than act on.
  card(scaleTo: 0.985, duration: Duration(milliseconds: 140), reverseDuration: Duration(milliseconds: 140), curve: Curves.easeOutCubic),

  /// No scale at all — purely informational tiles don't need a press-feel.
  stat(scaleTo: 1.0, duration: Duration(milliseconds: 100), reverseDuration: Duration(milliseconds: 100), curve: Curves.easeOut);

  final double scaleTo;
  final Duration duration;
  final Duration reverseDuration;
  final Curve curve;

  const PressProfile({
    required this.scaleTo,
    required this.duration,
    required this.reverseDuration,
    required this.curve,
  });
}

/// Wraps [child] with a tap-down scale-down and haptic feedback.
///
/// Use for buttons/cards that need the app-wide "press" feel without
/// pulling in a full [GlassCard]. [profile] picks the feel; pass [scaleTo]
/// to override just the scale amount while keeping the profile's timing.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double? scaleTo;
  final bool haptic;
  final PressProfile profile;

  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleTo,
    this.haptic = true,
    this.profile = PressProfile.button,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.profile.duration,
      reverseDuration: widget.profile.reverseDuration,
    );
    _scale = Tween<double>(begin: 1.0, end: widget.scaleTo ?? widget.profile.scaleTo).animate(
      CurvedAnimation(parent: _controller, curve: widget.profile.curve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) => _controller.reverse(),
        onTapCancel: () => _controller.reverse(),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) Haptics.light();
                widget.onTap!();
              },
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: widget.child,
        ),
      ),
    );
  }
}
