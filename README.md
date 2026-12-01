# PageTurn

A clean, local-only reading tracker built with Flutter and Material 3. Track your book library, log reading sessions, monitor daily page goals, and build reading streaks—with zero accounts, zero network calls, and zero demo data.

## Features

- **Book Library:** Add, edit, and delete books with title, author, total pages, reading status (`Want to Read`, `Reading`, `Finished`, `Did Not Finish`), optional cover color, personal 1–5 star rating, and notes. Search by title or author, filter by status, and sort by recently updated, title, or progress.
- **Reading Progress:** Log reading sessions with a date, pages read, and optional note. Progress automatically clamps to total pages and marks a book `Finished` with a finish date upon completion. Editing or deleting a session recalculates book progress from remaining sessions.
- **Pages per Day & Daily Goal:** View pages read per day over 7-day and 30-day charts and daily logs, with a configurable daily page goal (default 20 pages) and a "Goal reached today" state.
- **Streaks & Calendar:** Track your current reading streak and longest streak across consecutive local calendar days, alongside a 5-week calendar grid showing days read, goal-met days, and missed days.
- **Statistics:** Real-time local totals for pages read, books finished, books currently reading, 30-day average pages/day, average days to finish a book, and most-read author.
- **Daily Reminders & Theme:** Local daily notifications via `flutter_local_notifications` with configurable reminder time and on/off toggle, plus Warm Paper (light), Warm Ink (dark), and System theme modes.

## Architecture

- `lib/models/` — Immutable models (`Book`, `BookStatus`, `ReadingSession`, `AppSettings`, `StreakInfo`, `ReadingStats`).
- `lib/utils/` — Pure calculators (`StreakCalculator`, `StatsCalculator`, `BookQuery`, `DateUtilsHelper`).
- `lib/services/` — SQLite persistence (`DatabaseHelper`, `BookRepository`, `SessionRepository`, `SettingsRepository`, `ReadingTrackerService`) and `NotificationService`.
- `lib/state/` — `AppState` `ChangeNotifier` coordinating persistence, derived metrics, and notification scheduling.
- `lib/theme/` — Material 3 Warm Paper & Warm Ink themes and book cover color palette.
- `lib/widgets/` & `lib/screens/` — Reusable Material 3 components and screens (`LibraryScreen`, `BookDetailScreen`, `AddEditBookScreen`, `LogSessionScreen`, `StatsScreen`, `SettingsScreen`).

## Development & Testing

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
