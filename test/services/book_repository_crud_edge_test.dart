import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('BookRepository CRUD edge cases', () {
    late DatabaseHelper dbHelper;
    late BookRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      repo = BookRepository(dbHelper);
    });

    tearDown(() async => dbHelper.close());

    test('updateBook throws ArgumentError when book.id is null', () async {
      const unsaved = Book(
        title: 'Unsaved',
        author: 'Author',
        totalPages: 100,
        createdAt: 1,
        updatedAt: 1,
      );
      await expectLater(repo.updateBook(unsaved), throwsArgumentError);
    });

    test('getBookById returns null for missing id and deleteAllBooks clears table', () async {
      expect(await repo.getBookById(999), isNull);
      await repo.insertBook(
        const Book(
          title: 'Book A',
          author: 'Author A',
          totalPages: 120,
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      expect(await repo.getAllBooks(), hasLength(1));
      await repo.deleteAllBooks();
      expect(await repo.getAllBooks(), isEmpty);
    });

    test('queryBooks filters by searchQuery, statusFilter, and sortBy', () async {
      await repo.insertBook(
        const Book(
          title: 'Alpha',
          author: 'Writer One',
          totalPages: 100,
          currentPage: 20,
          status: BookStatus.reading,
          createdAt: 1,
          updatedAt: 100,
        ),
      );
      await repo.insertBook(
        const Book(
          title: 'Beta',
          author: 'Writer Two',
          totalPages: 100,
          currentPage: 90,
          status: BookStatus.reading,
          createdAt: 1,
          updatedAt: 200,
        ),
      );
      final res = await repo.queryBooks(
        searchQuery: 'writer',
        statusFilter: BookStatus.reading,
        sortBy: BookSortOption.progress,
      );
      expect(res.map((b) => b.title), ['Beta', 'Alpha']);
    });
  });
}
