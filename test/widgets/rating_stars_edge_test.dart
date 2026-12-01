import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/rating_stars.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: PageTurnTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('RatingStars edge cases', () {
    testWidgets('renders 5 outlined stars in read-only mode when rating is null', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const RatingStars(rating: null)));
      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('renders 5 filled stars when rating is 5', (tester) async {
      await tester.pumpWidget(wrap(const RatingStars(rating: 5)));
      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('interactive mode selects different star and clears when tapping active', (
      tester,
    ) async {
      int? lastValue;
      await tester.pumpWidget(
        wrap(
          RatingStars(
            rating: 2,
            onChanged: (val) => lastValue = val,
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey<String>('rating_star_5')));
      expect(lastValue, 5);

      await tester.tap(find.byKey(const ValueKey<String>('rating_star_2')));
      expect(lastValue, isNull);
    });
  });
}
