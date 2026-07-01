import 'package:flutter/services.dart';

/// Thin wrapper around [HapticFeedback] so call sites read intent, not API.
class Haptics {
  Haptics._();

  static void light() => HapticFeedback.lightImpact();
  static void medium() => HapticFeedback.mediumImpact();
  static void selection() => HapticFeedback.selectionClick();
}
