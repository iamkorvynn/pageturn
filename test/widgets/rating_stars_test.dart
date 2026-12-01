import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/rating_stars.dart';

void main() {
  group('RatingStars', () {
    testWidgets('displays filled and outlined stars in read-only mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(body: RatingStars(rating: 3)),
        ),
      );

      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    });

    testWidgets('calls onChanged and clears when tapping active star', (
      tester,
    ) async {
      int? selected = 2;
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: RatingStars(
                  rating: selected,
                  onChanged: (val) => setState(() => selected = val),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey<String>('rating_star_4')));
      await tester.pump();
      expect(selected, 4);

      await tester.tap(find.byKey(const ValueKey<String>('rating_star_4')));
      await tester.pump();
      expect(selected, isNull);
    });
  });
}
