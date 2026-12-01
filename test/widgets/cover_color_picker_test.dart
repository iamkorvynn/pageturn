import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/cover_palette.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/cover_color_picker.dart';

void main() {
  testWidgets('CoverColorPicker selects a swatch and resets to null', (
    tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: PageTurnTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: CoverColorPicker(
                selectedColor: selected,
                onChanged: (val) => setState(() => selected = val),
              ),
            );
          },
        ),
      ),
    );

    final firstSwatch = CoverPalette.swatches.first;
    await tester.tap(
      find.byKey(ValueKey<String>('cover_color_${firstSwatch.value}')),
    );
    await tester.pump();
    expect(selected, firstSwatch.value);

    await tester.tap(find.byKey(const ValueKey<String>('cover_color_none')));
    await tester.pump();
    expect(selected, isNull);
  });
}
