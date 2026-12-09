import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

void main() {
  group('PageTurnTheme', () {
    test('light theme configures warm paper Material 3 palette', () {
      final theme = PageTurnTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFAF6EE));
      expect(theme.colorScheme.primary, const Color(0xFF3B6E4C));
      expect(theme.extension<PageTurnColors>(), PageTurnColors.light);
    });

    test('dark theme configures warm ink Material 3 palette', () {
      final theme = PageTurnTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF1F1B16));
      expect(theme.extension<PageTurnColors>(), PageTurnColors.dark);
    });

    test('PageTurnColors copyWith and lerp behave consistently', () {
      final copied = PageTurnColors.light.copyWith(
        goalReached: const Color(0xFF112233),
      );
      expect(copied.goalReached, const Color(0xFF112233));
      expect(copied.paperCard, PageTurnColors.light.paperCard);

      final lerped = PageTurnColors.light.lerp(PageTurnColors.dark, 0.5);
      expect(lerped.paperCard, isNot(PageTurnColors.light.paperCard));
      expect(lerped.paperCard, isNot(PageTurnColors.dark.paperCard));
    });
  });
}
