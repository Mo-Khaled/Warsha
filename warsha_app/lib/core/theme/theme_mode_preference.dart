import 'package:flutter/material.dart';

/// Serialization boundary for the locally persisted application theme mode.
abstract final class ThemeModePreference {
  static ThemeMode fromStorage(String? value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.system,
      };

  static String toStorage(ThemeMode themeMode) => themeMode.name;
}
