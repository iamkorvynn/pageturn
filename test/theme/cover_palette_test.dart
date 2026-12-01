import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';

void main() {
  group('CoverPalette', () {
    test('provides 10 distinct book cover swatches', () {
      expect(CoverPalette.swatches.length, 10);
      final uniqueValues = CoverPalette.swatches.map((s) => s.value).toSet();
      expect(uniqueValues.length, 10);
    });

    test('colorFromValue returns null for null and Color for int', () {
      expect(CoverPalette.colorFromValue(null), isNull);
      expect(
        CoverPalette.colorFromValue(0xFF8C3B2B),
        const Color(0xFF8C3B2B),
      );
    });

    test('contrastTextColor picks light ink on dark cover and dark on light', () {
      expect(
        CoverPalette.contrastTextColor(const Color(0xFF2D4A5E)),
        const Color(0xFFFAF6EE),
      );
      expect(
        CoverPalette.contrastTextColor(const Color(0xFFF5E6C8)),
        const Color(0xFF1F1B16),
      );
    });

    test('labelForColor resolves known, null, and custom colors', () {
      expect(CoverPalette.labelForColor(null), 'Default');
      expect(CoverPalette.labelForColor(0xFF3E5C46), 'Forest');
      expect(CoverPalette.labelForColor(0xFF123456), 'Custom');
    });
  });
}
