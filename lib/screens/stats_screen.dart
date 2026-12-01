import 'package:material_ui/material_ui.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/widgets/pages_per_day_chart.dart';
import 'package:pageturn/widgets/daily_log_list.dart';
import 'package:pageturn/widgets/stat_summary_card.dart';
import 'package:pageturn/widgets/streak_calendar_grid.dart';
import 'package:pageturn/widgets/streak_summary_card.dart';

/// Statistics screen displaying streaks, multi-week reading calendar, 7/30-day
/// pages-per-day chart & log, and computed reading metrics.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _windowDays = 7;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final state = widget.appState;
        final stats = state.stats;
        final streak = state.streak;
        final series = _windowDays == 7
            ? stats.dailySeries7
            : stats.dailySeries30;

        final avgDaysLabel = stats.averageDaysToFinish != null
            ? '${stats.averageDaysToFinish!.toStringAsFixed(1)} d'
            : '—';
        final topAuthor = stats.mostReadAuthor ?? '—';
        final topAuthorSub = stats.mostReadAuthor != null
            ? '${stats.mostReadAuthorPages} pages'
            : null;

        return Scaffold(
          appBar: AppBar(title: const Text('Reading Stats')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                StreakSummaryCard(streak: streak),
                const SizedBox(height: 12),
                StreakCalendarGrid(days: streak.calendarDays),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pages per Day',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            SegmentedButton<int>(
                              segments: const <ButtonSegment<int>>[
                                ButtonSegment<int>(
                                  value: 7,
                                  label: Text('7d'),
                                ),
                                ButtonSegment<int>(
                                  value: 30,
                                  label: Text('30d'),
                                ),
                              ],
                              selected: <int>{_windowDays},
                              onSelectionChanged: (selection) {
                                setState(() => _windowDays = selection.first);
                              },
                              showSelectedIcon: false,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        PagesPerDayChart(
                          entries: series,
                          dailyGoal: stats.dailyGoal,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Daily Log (Last $_windowDays days • ${series.where((e) => e.goalMet).length}/$_windowDays goal days)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        DailyLogList(entries: series),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Library Overview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.auto_stories_outlined,
                        label: 'Total pages read',
                        value: '${stats.totalPagesRead}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.check_circle_outline,
                        label: 'Books finished',
                        value: '${stats.booksFinished}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.menu_book_outlined,
                        label: 'Currently reading',
                        value: '${stats.booksCurrentlyReading}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.trending_up,
                        label: 'Avg pages / day (30d)',
                        value: stats.averagePagesLast30Days.toStringAsFixed(1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.schedule_outlined,
                        label: 'Avg days to finish',
                        value: avgDaysLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatSummaryCard(
                        icon: Icons.person_outline,
                        label: 'Most-read author',
                        value: topAuthor,
                        subtitle: topAuthorSub,
                      ),
                    ),
                  ],
                ),
              ],
              ),
            ),
          ),
        );
      },
    );
  }
}
