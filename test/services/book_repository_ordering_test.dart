import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('BookRepository ordering and optional metadata persistence', () {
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

    test('getAllBooks orders by updated_at DESC then id DESC', () async {
      final b1 = await repo.insertBook(
        const Book(
          title: 'First',
          author: 'A',
          totalPages: 100,
          createdAt: 10,
          updatedAt: 500,
        ),
      );
      final b2 = await repo.insertBook(
        const Book(
          title: 'Second',
          author: 'B',
          totalPages: 100,
          createdAt: 10,
          updatedAt: 500,
        ),
      );
      final b3 = await repo.insertBook(
        const Book(
          title: 'Third',
          author: 'C',
          totalPages: 100,
          createdAt: 10,
          updatedAt: 700,
        ),
      );

      final all = await repo.getAllBooks();
      expect(all.map((b) => b.id), [b3.id, b2.id, b1.id]);
    });

    test('persists and clears optional coverColor, rating, notes, and dates', () async {
      final created = await repo.insertBook(
        const Book(
          title: 'Styled',
          author: 'Author',
          totalPages: 250,
          status: BookStatus.finished,
          coverColor: 0xFF8C3B2B,
          rating: 4,
          notes: 'Great pacing',
          createdAt: 100,
          updatedAt: 100,
          startedAt: 100,
          finishedAt: 200,
        ),
      );
      final cleared = await repo.updateBook(
        created.copyWith(
          coverColor: null,
          rating: null,
          notes: null,
          finishedAt: null,
        ),
      );
      final fetched = await repo.getBookById(cleared.id!);
      expect(fetched!.coverColor, isNull);
      expect(fetched.rating, isNull);
      expect(fetched.notes, isNull);
      expect(fetched.finishedAt, isNull);
    });
  });
}
