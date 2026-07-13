import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/theme/theme_mode_preference.dart';

void main() {
  group('ThemeModePreference', () {
    test('round-trips every supported theme mode', () {
      for (final themeMode in ThemeMode.values) {
        expect(
          ThemeModePreference.fromStorage(
            ThemeModePreference.toStorage(themeMode),
          ),
          themeMode,
        );
      }
    });

    test('defaults missing and invalid values to system mode', () {
      expect(ThemeModePreference.fromStorage(null), ThemeMode.system);
      expect(ThemeModePreference.fromStorage('unsupported'), ThemeMode.system);
    });
  });
}
