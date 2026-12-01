import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_goal_banner.dart';

void main() {
  group('DailyGoalBanner edge cases', () {
    testWidgets('hides Log pages button when onLogPressed is null and clamps safeGoal', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.light(),
          home: const Scaffold(
            body: DailyGoalBanner(
              pagesToday: 0,
              dailyGoal: 0,
              currentStreak: 0,
            ),
          ),
        ),
      );
      expect(find.text("Today's Reading"), findsOneWidget);
      expect(find.text('0 d streak'), findsOneWidget);
      expect(find.text('0 / 1 pages (1 to go)'), findsOneWidget);
      expect(find.text('Log pages'), findsNothing);
    });

    testWidgets('renders exceeded goal in Warm Ink dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PageTurnTheme.dark(),
          home: Scaffold(
            body: DailyGoalBanner(
              pagesToday: 45,
              dailyGoal: 20,
              currentStreak: 7,
              onLogPressed: () {},
            ),
          ),
        ),
      );
      expect(find.text('Goal reached today!'), findsOneWidget);
      expect(find.text('45 / 20 pages logged'), findsOneWidget);
      expect(find.text('7 d streak'), findsOneWidget);
      expect(find.text('Log pages'), findsOneWidget);
    });
  });
}
