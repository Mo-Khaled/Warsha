import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';

void main() {
  group('parseHexColor', () {
    test('converts a six-digit color to an opaque Flutter color', () {
      expect(parseHexColor('#1E3A8A'), const Color(0xFF1E3A8A));
    });

    test('preserves a supplied alpha channel', () {
      expect(parseHexColor('801E3A8A'), const Color(0x801E3A8A));
    });

    test('returns null for a missing or malformed color', () {
      expect(parseHexColor(null), isNull);
      expect(parseHexColor('#12345'), isNull);
      expect(parseHexColor('#nothex'), isNull);
    });
  });
}
