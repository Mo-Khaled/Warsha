import 'package:flutter/material.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scale;

  // Shares its timing/scale/curve with PressScale's `PressProfile.button` so
  // every tappable surface in the app agrees on what a "button press" feels
  // like — but keeps its own Listener-driven controller (rather than
  // delegating to PressScale's GestureDetector) since this wraps a real
  // Material button that must still receive the tap itself for its own
  // ripple/onPressed; a competing GestureDetector would fight it in the
  // gesture arena.
  static const _profile = PressProfile.button;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: _profile.duration,
      reverseDuration: _profile.reverseDuration,
    );
    _scale = Tween<double>(begin: 1.0, end: _profile.scaleTo).animate(
      CurvedAnimation(parent: _pressController, curve: _profile.curve),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  bool get _enabled => !widget.isLoading && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final child = widget.isLoading
        ? const TireLoadingIndicator(size: 22, color: Colors.white)
        : widget.icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: 20),
                  const SizedBox(width: 8),
                  Text(widget.text),
                ],
              )
            : Text(widget.text);

    final button = widget.isOutlined
        ? OutlinedButton(
            onPressed: _enabled ? widget.onPressed : null,
            child: child,
          )
        : ElevatedButton(
            onPressed: _enabled ? widget.onPressed : null,
            style: widget.backgroundColor != null
                ? ElevatedButton.styleFrom(
                    backgroundColor: widget.backgroundColor,
                    foregroundColor: widget.foregroundColor ?? Colors.white,
                  )
                : null,
            child: child,
          );

    // Listener (not GestureDetector) so it observes taps for the press-scale
    // feel without stealing the gesture arena from the button underneath.
    return Listener(
      onPointerDown: _enabled ? (_) {
        Haptics.light();
        _pressController.forward();
      } : null,
      onPointerUp: _enabled ? (_) => _pressController.reverse() : null,
      onPointerCancel: _enabled ? (_) => _pressController.reverse() : null,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: button,
      ),
    );
  }
}
