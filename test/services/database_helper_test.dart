import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('DatabaseHelper', () {
    late DatabaseHelper helper;

    setUp(() {
      helper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
    });

    tearDown(() async {
      await helper.close();
    });

    test('creates empty tables with no demo data', () async {
      final db = await helper.database;
      final books = await db.query(DatabaseHelper.tableBooks);
      final sessions = await db.query(DatabaseHelper.tableSessions);
      final settings = await db.query(DatabaseHelper.tableSettings);

      expect(books, isEmpty);
      expect(sessions, isEmpty);
      expect(settings, isEmpty);
    });

    test('enforces foreign key cascade delete from books to sessions', () async {
      final db = await helper.database;
      final bookId = await db.insert(DatabaseHelper.tableBooks, {
        'title': 'Test Book',
        'author': 'Test Author',
        'total_pages': 200,
        'current_page': 20,
        'status': 'reading',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await db.insert(DatabaseHelper.tableSessions, {
        'book_id': bookId,
        'session_date': 1000,
        'pages_read': 20,
        'created_at': 1000,
      });

      expect(await db.query(DatabaseHelper.tableSessions), hasLength(1));
      await db.delete(
        DatabaseHelper.tableBooks,
        where: 'id = ?',
        whereArgs: [bookId],
      );
      expect(await db.query(DatabaseHelper.tableSessions), isEmpty);
    });

    test('creates expected indexes and supports reopening', () async {
      final db = await helper.database;
      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      );
      final names = indexes.map((row) => row['name'] as String).toSet();
      expect(
        names,
        containsAll(<String>[
          'idx_sessions_book_id',
          'idx_sessions_date',
          'idx_books_updated_at',
        ]),
      );

      await helper.close();
      final reopened = await helper.database;
      expect(reopened.isOpen, isTrue);
    });
  });
}
