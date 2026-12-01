import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

void main() {
  group('PageTurnTheme widget theme configuration', () {
    test('light and dark themes enable Material 3 and non-null theme extensions', () {
      final light = PageTurnTheme.light();
      final dark = PageTurnTheme.dark();

      expect(light.useMaterial3, isTrue);
      expect(dark.useMaterial3, isTrue);
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.extension<PageTurnColors>(), isNotNull);
      expect(dark.extension<PageTurnColors>(), isNotNull);
    });

    test('cardTheme, inputDecorationTheme, and navigationBarTheme are configured', () {
      final light = PageTurnTheme.light();
      expect(light.cardTheme.elevation, 0);
      expect(light.cardTheme.margin, EdgeInsets.zero);
      expect(light.inputDecorationTheme.filled, isTrue);
      expect(
        light.navigationBarTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
    });

    test('PageTurnColors lerp returns this when other is null or wrong type', () {
      expect(PageTurnColors.light.lerp(null, 0.5), PageTurnColors.light);
    });
  });
}
