import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

/// Sort options supported on the Library screen.
enum BookSortOption {
  recentlyUpdated('Recently updated'),
  title('Title'),
  progress('Progress');

  const BookSortOption(this.label);

  final String label;
}

/// Pure search, filter, and sort helper for library books.
class BookQuery {
  BookQuery._();

  /// Applies case-insensitive [searchQuery] (title or author), optional
  /// [statusFilter], and [sortBy] ordering to [books].
  static List<Book> apply(
    List<Book> books, {
    String searchQuery = '',
    BookStatus? statusFilter,
    BookSortOption sortBy = BookSortOption.recentlyUpdated,
  }) {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    final filtered = books.where((book) {
      if (statusFilter != null && book.status != statusFilter) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final titleMatch = book.title.toLowerCase().contains(normalizedQuery);
        final authorMatch = book.author.toLowerCase().contains(normalizedQuery);
        if (!titleMatch && !authorMatch) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (sortBy) {
        case BookSortOption.recentlyUpdated:
          final cmp = b.updatedAt.compareTo(a.updatedAt);
          if (cmp != 0) return cmp;
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case BookSortOption.title:
          final cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          if (cmp != 0) return cmp;
          return b.updatedAt.compareTo(a.updatedAt);
        case BookSortOption.progress:
          final cmp = b.progress.compareTo(a.progress);
          if (cmp != 0) return cmp;
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });

    return filtered;
  }
}
