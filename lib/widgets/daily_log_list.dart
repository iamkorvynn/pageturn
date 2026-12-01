import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Displays daily pages read rows (most recent first) for days in a window.
class DailyLogList extends StatelessWidget {
  const DailyLogList({
    super.key,
    required this.entries,
    this.showEmptyDays = false,
  });

  final List<DailyPagesEntry> entries;
  final bool showEmptyDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = Theme.of(context).extension<PageTurnColors>();

    final visible = (showEmptyDays
            ? entries
            : entries.where((e) => e.pagesRead > 0).toList())
        .reversed
        .toList();

    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'No pages logged in this period.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: custom?.inkMuted ?? scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${DateUtilsHelper.formatWeekdayShort(visible[i].date)}, ${DateUtilsHelper.formatMonthDay(visible[i].date)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (visible[i].goalMet)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.check_circle,
                      size: 16,
                      color: custom?.goalReached ?? scheme.secondary,
                    ),
                  ),
                Text(
                  '${visible[i].pagesRead} pp',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: visible[i].goalMet
                        ? (custom?.goalReached ?? scheme.secondary)
                        : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
