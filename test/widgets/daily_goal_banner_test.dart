import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/widgets/daily_goal_banner.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: PageTurnTheme.light(),
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );

  group('DailyGoalBanner', () {
    testWidgets('shows remaining pages when below goal', (tester) async {
      await tester.pumpWidget(
        wrap(
          const DailyGoalBanner(
            pagesToday: 8,
            dailyGoal: 20,
            currentStreak: 3,
          ),
        ),
      );
      expect(find.text("Today's Reading"), findsOneWidget);
      expect(find.text('8 / 20 pages (12 to go)'), findsOneWidget);
      expect(find.text('3 d streak'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
    });

    testWidgets('shows Goal reached today state and triggers log callback', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        wrap(
          DailyGoalBanner(
            pagesToday: 24,
            dailyGoal: 20,
            currentStreak: 5,
            onLogPressed: () => pressed = true,
          ),
        ),
      );
      expect(find.text('Goal reached today!'), findsOneWidget);
      expect(find.text('24 / 20 pages logged'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);

      await tester.tap(find.text('Log pages'));
      await tester.pump();
      expect(pressed, isTrue);
    });
  });
}
