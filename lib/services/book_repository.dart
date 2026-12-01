import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/utils/book_query.dart';

/// Persistence repository for [Book] records in local SQLite.
class BookRepository {
  BookRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a new [book] and returns it with its generated SQLite `id`.
  Future<Book> insertBook(Book book) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableBooks,
      book.copyWith(id: null).toMap(),
    );
    return book.copyWith(id: id);
  }

  /// Fetches all books ordered by most recently updated first.
  Future<List<Book>> getAllBooks() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableBooks,
      orderBy: 'updated_at DESC, id DESC',
    );
    return rows.map(Book.fromMap).toList();
  }

  /// Fetches a single book by [id], or `null` if not found.
  Future<Book?> getBookById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableBooks,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Book.fromMap(rows.first);
  }

  /// Updates an existing [book] by its `id`.
  Future<Book> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('Cannot update a Book without an id.');
    }
    final db = await _dbHelper.database;
    await db.update(
      DatabaseHelper.tableBooks,
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
    return book;
  }

  /// Deletes a book by [id] (associated sessions cascade-delete via FK).
  Future<int> deleteBook(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableBooks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Queries books applying search, status filter, and sort order.
  Future<List<Book>> queryBooks({
    String searchQuery = '',
    BookStatus? statusFilter,
    BookSortOption sortBy = BookSortOption.recentlyUpdated,
  }) async {
    final books = await getAllBooks();
    return BookQuery.apply(
      books,
      searchQuery: searchQuery,
      statusFilter: statusFilter,
      sortBy: sortBy,
    );
  }

  /// Removes all books from the database.
  Future<void> deleteAllBooks() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseHelper.tableBooks);
  }
}
