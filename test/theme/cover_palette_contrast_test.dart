import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';

void main() {
  group('CoverPalette contrast and uniqueness', () {
    test('all swatches have unique color values and non-empty labels', () {
      final values = CoverPalette.swatches.map((s) => s.value).toSet();
      final labels = CoverPalette.swatches.map((s) => s.label).toSet();
      expect(values.length, CoverPalette.swatches.length);
      expect(labels.length, CoverPalette.swatches.length);
      for (final swatch in CoverPalette.swatches) {
        expect(swatch.color, Color(swatch.value));
        expect(swatch.label.trim(), isNotEmpty);
      }
    });

    test('contrastTextColor selects ivory for dark colors and dark ink for light', () {
      expect(
        CoverPalette.contrastTextColor(const Color(0xFF000000)),
        const Color(0xFFFAF6EE),
      );
      expect(
        CoverPalette.contrastTextColor(const Color(0xFFFFFFFF)),
        const Color(0xFF1F1B16),
      );
      for (final swatch in CoverPalette.swatches) {
        final fg = CoverPalette.contrastTextColor(swatch.color);
        expect(fg, anyOf(const Color(0xFFFAF6EE), const Color(0xFF1F1B16)));
      }
    });
  });
}
