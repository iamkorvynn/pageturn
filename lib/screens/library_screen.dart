import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/add_edit_book_screen.dart';
import 'package:pageturn/screens/book_detail_screen.dart';
import 'package:pageturn/screens/log_session_screen.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:pageturn/widgets/book_list_tile.dart';
import 'package:pageturn/widgets/daily_goal_banner.dart';
import 'package:pageturn/widgets/empty_state_view.dart';
import 'package:pageturn/widgets/library_filter_bar.dart';

/// Main Library tab displaying daily reading goal progress, search/filter/sort
/// controls, and the user's local book shelf in a 2-column cover grid.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.appState.searchQuery,
    );
    widget.appState.addListener(_syncSearchController);
  }

  void _syncSearchController() {
    if (widget.appState.searchQuery.isEmpty &&
        _searchController.text.isNotEmpty) {
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_syncSearchController);
    _searchController.dispose();
    super.dispose();
  }

  void _openAddBook() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditBookScreen(appState: widget.appState),
      ),
    );
  }

  void _openBookDetail(int bookId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BookDetailScreen(appState: widget.appState, bookId: bookId),
      ),
    );
  }

  void _openLogSession({int? bookId}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LogSessionScreen(
          appState: widget.appState,
          initialBookId: bookId,
        ),
      ),
    );
  }

  int _gridColumns(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final state = widget.appState;
        final allBooks = state.books;
        final visibleBooks = state.filteredBooks;
        final scheme = Theme.of(context).colorScheme;
        final custom = Theme.of(context).extension<PageTurnColors>();

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: scheme.primary, size: 24),
                const SizedBox(width: 10),
                const Text('PageTurn'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            key: const ValueKey<String>('add_book_fab'),
            tooltip: 'Add Book',
            onPressed: _openAddBook,
            child: const Icon(Icons.add, size: 26),
          ),
          body: SafeArea(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = _gridColumns(constraints.maxWidth);
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                            sliver: SliverToBoxAdapter(
                              child: DailyGoalBanner(
                                pagesToday: state.stats.pagesToday,
                                dailyGoal: state.settings.dailyPageGoal,
                                currentStreak: state.streak.currentStreak,
                                onLogPressed: allBooks.isEmpty
                                    ? null
                                    : () => _openLogSession(),
                              ),
                            ),
                          ),
                          if (allBooks.isNotEmpty)
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    LibraryFilterBar(
                                      searchController: _searchController,
                                      searchQuery: state.searchQuery,
                                      statusFilter: state.statusFilter,
                                      sortBy: state.sortBy,
                                      onSearchChanged: state.setSearchQuery,
                                      onStatusChanged: state.setStatusFilter,
                                      onSortChanged: state.setSortBy,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      visibleBooks.length == allBooks.length
                                          ? '${allBooks.length} ${allBooks.length == 1 ? 'book' : 'books'}'
                                          : 'Showing ${visibleBooks.length} of ${allBooks.length} books',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: custom?.inkMuted ??
                                                scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (allBooks.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyStateView(
                                icon: Icons.menu_book_outlined,
                                title: 'Your shelf is empty',
                                message:
                                    'Add a book to start tracking pages, streaks, and reading stats.',
                                actionLabel: 'Add Your First Book',
                                onAction: _openAddBook,
                              ),
                            )
                          else if (visibleBooks.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyStateView(
                                icon: Icons.search_off_outlined,
                                title: 'No books match your filters',
                                message:
                                    'Try clearing your search text or choosing another status filter.',
                                actionLabel: 'Clear Filters',
                                onAction: () {
                                  _searchController.clear();
                                  state.setSearchQuery('');
                                  state.setStatusFilter(null);
                                  state.setSortBy(
                                    BookSortOption.recentlyUpdated,
                                  );
                                },
                              ),
                            )
                          else
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                96,
                              ),
                              sliver: SliverGrid(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final book = visibleBooks[index];
                                    return BookListTile(
                                      book: book,
                                      onTap: () => _openBookDetail(book.id!),
                                      onQuickLog: () =>
                                          _openLogSession(bookId: book.id!),
                                    );
                                  },
                                  childCount: visibleBooks.length,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent: 280,
                                    ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
