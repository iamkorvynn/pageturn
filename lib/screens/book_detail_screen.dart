import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/widgets/book_cover_badge.dart';
import 'package:pageturn/widgets/book_progress_bar.dart';
import 'package:pageturn/widgets/confirm_dialog.dart';
import 'package:pageturn/widgets/rating_stars.dart';
import 'package:pageturn/widgets/session_list_tile.dart';
import 'package:pageturn/widgets/status_badge.dart';

/// Detail view for a single book showing progress, notes, and reading sessions.
class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({
    super.key,
    required this.appState,
    required this.bookId,
  });

  final AppState appState;
  final int bookId;

  Future<void> _deleteBook(BuildContext context, String title) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete book?',
      message: 'Delete "$title" and all of its logged reading sessions?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await appState.deleteBook(bookId);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteSession(
    BuildContext context,
    ReadingSession session,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete session?',
      message:
          'Remove this ${session.pagesRead}-page session? Book progress will recalculate from remaining sessions.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await appState.deleteSession(session.id!);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final book = appState.bookById(bookId);
        if (book == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Book Details')),
            body: const Center(child: Text('Book not found.')),
          );
        }

        final sessions = appState.sessionsForBook(bookId);
        final scheme = Theme.of(context).colorScheme;
        final custom = Theme.of(context).extension<PageTurnColors>();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Book Details'),
            actions: [
              IconButton(
                tooltip: 'Edit book',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AddEditBookScreen(
                        appState: appState,
                        existingBook: book,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete book',
                icon: Icon(Icons.delete_outline, color: scheme.error),
                onPressed: () => _deleteBook(context, book.title),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BookCoverBadge(
                          title: book.title,
                          coverColor: book.coverColor,
                          width: 60,
                          height: 84,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                book.author,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color:
                                          custom?.inkMuted ??
                                          scheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 10),
                                Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  PopupMenuButton<BookStatus>(
                                    tooltip: 'Change reading status',
                                    initialValue: book.status,
                                    onSelected: (nextStatus) {
                                      appState.updateBook(
                                        book.copyWith(status: nextStatus),
                                      );
                                    },
                                    itemBuilder: (context) => [
                                      for (final s in BookStatus.values)
                                        PopupMenuItem<BookStatus>(
                                          value: s,
                                          child: Row(
                                            children: [
                                              if (s == book.status)
                                                const Icon(
                                                  Icons.check,
                                                  size: 18,
                                                )
                                              else
                                                const SizedBox(width: 18),
                                              const SizedBox(width: 8),
                                              Text(s.label),
                                            ],
                                          ),
                                        ),
                                    ],
                                    child: StatusBadge(status: book.status),
                                  ),
                                  RatingStars(
                                    rating: book.rating,
                                    iconSize: 20,
                                    onChanged: (value) {
                                      appState.updateBook(
                                        book.copyWith(rating: value),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              if (book.startedAt != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Started on ${DateUtilsHelper.formatShortDate(book.startedAt!)}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color:
                                            custom?.inkMuted ??
                                            scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                              if (book.finishedAt != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Finished on ${DateUtilsHelper.formatShortDate(book.finishedAt!)}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color:
                                            custom?.goalReached ??
                                            scheme.secondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progress',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${book.remainingPages} pp remaining',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color:
                                        custom?.inkMuted ??
                                        scheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        BookProgressBar(
                          currentPage: book.currentPage,
                          totalPages: book.totalPages,
                          isFinished: book.isFinished,
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          key: const ValueKey<String>('detail_log_session_btn'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LogSessionScreen(
                                  appState: appState,
                                  initialBookId: book.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Log Session'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (book.notes != null && book.notes!.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.notes!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Reading Sessions (${sessions.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (sessions.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No sessions logged for this book yet.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final session in sessions) ...[
                    SessionListTile(
                      session: session,
                      onEdit: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LogSessionScreen(
                              appState: appState,
                              existingSession: session,
                            ),
                          ),
                        );
                      },
                      onDelete: () => _deleteSession(context, session),
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}
