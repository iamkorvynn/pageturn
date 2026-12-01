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

  group('BookRepository', () {
    late DatabaseHelper dbHelper;
    late BookRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      repo = BookRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    Book makeBook({
      String title = 'Dune',
      String author = 'Frank Herbert',
      int totalPages = 412,
      int currentPage = 0,
      BookStatus status = BookStatus.wantToRead,
      int updatedAt = 1000,
    }) {
      return Book(
        title: title,
        author: author,
        totalPages: totalPages,
        currentPage: currentPage,
        status: status,
        createdAt: 1000,
        updatedAt: updatedAt,
      );
    }

    test('insertBook assigns id and getAllBooks returns inserted rows', () async {
      final inserted = await repo.insertBook(makeBook());
      expect(inserted.id, isNotNull);

      final all = await repo.getAllBooks();
      expect(all, hasLength(1));
      expect(all.first.title, 'Dune');
      expect(all.first.id, inserted.id);
    });

    test('getBookById and updateBook persist changes', () async {
      final inserted = await repo.insertBook(makeBook());
      final fetched = await repo.getBookById(inserted.id!);
      expect(fetched, inserted);
      expect(await repo.getBookById(9999), isNull);

      final updated = inserted.copyWith(
        title: 'Dune Messiah',
        currentPage: 100,
        status: BookStatus.reading,
        rating: 5,
        updatedAt: 2000,
      );
      await repo.updateBook(updated);

      final reloaded = await repo.getBookById(inserted.id!);
      expect(reloaded, updated);
    });

    test('updateBook throws ArgumentError when id is null', () async {
      expect(
        () => repo.updateBook(makeBook()),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('deleteBook removes book and deleteAllBooks clears table', () async {
      final b1 = await repo.insertBook(makeBook(title: 'Book 1'));
      await repo.insertBook(makeBook(title: 'Book 2'));

      expect(await repo.deleteBook(b1.id!), 1);
      expect(await repo.getAllBooks(), hasLength(1));

      await repo.deleteAllBooks();
      expect(await repo.getAllBooks(), isEmpty);
    });

    test('queryBooks filters and sorts persisted books', () async {
      await repo.insertBook(
        makeBook(
          title: 'Zebra Tales',
          author: 'Alice',
          status: BookStatus.reading,
          currentPage: 20,
          totalPages: 100,
          updatedAt: 200,
        ),
      );
      await repo.insertBook(
        makeBook(
          title: 'Alpha Guide',
          author: 'Bob',
          status: BookStatus.finished,
          currentPage: 100,
          totalPages: 100,
          updatedAt: 100,
        ),
      );

      final byTitle = await repo.queryBooks(sortBy: BookSortOption.title);
      expect(byTitle.map((b) => b.title), ['Alpha Guide', 'Zebra Tales']);

      final filtered = await repo.queryBooks(
        searchQuery: 'alice',
        statusFilter: BookStatus.reading,
      );
      expect(filtered.map((b) => b.title), ['Zebra Tales']);
    });
  });
}
