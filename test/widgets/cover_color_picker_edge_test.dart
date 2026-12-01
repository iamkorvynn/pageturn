import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/cover_color_picker.dart';

void main() {
  group('CoverColorPicker edge cases', () {
    testWidgets('renders reset button and all palette swatches with semantics', (
      tester,
    ) async {
      int? selected = CoverPalette.swatches.first.value;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => CoverColorPicker(
                selectedColor: selected,
                onChanged: (next) => setState(() => selected = next),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey<String>('cover_color_none')), findsOneWidget);
      for (final swatch in CoverPalette.swatches) {
        expect(
          find.byKey(ValueKey<String>('cover_color_${swatch.value}')),
          findsOneWidget,
        );
      }

      final lastSwatch = CoverPalette.swatches.last;
      await tester.tap(
        find.byKey(ValueKey<String>('cover_color_${lastSwatch.value}')),
      );
      await tester.pump();
      expect(selected, lastSwatch.value);

      await tester.tap(find.byKey(const ValueKey<String>('cover_color_none')));
      await tester.pump();
      expect(selected, isNull);
    });
  });
}
