import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flashmaster/models/category.dart';
import 'package:flashmaster/models/flashcard.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Data Model & FFI Tests', () {
    late Database db;

    setUp(() async {
      db = await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE categories (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              colorValue INTEGER NOT NULL,
              iconName TEXT NOT NULL,
              createdAt TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE flashcards (
              id TEXT PRIMARY KEY,
              question TEXT NOT NULL,
              answer TEXT NOT NULL,
              categoryId TEXT NOT NULL,
              difficulty TEXT NOT NULL,
              isFavorite INTEGER NOT NULL,
              masteryLevel INTEGER NOT NULL,
              timesReviewed INTEGER NOT NULL,
              timesCorrect INTEGER NOT NULL,
              createdAt TEXT NOT NULL,
              lastReviewedAt TEXT
            )
          ''');
        },
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Insert and query Category in SQLite', () async {
      final category = Category(
        id: 'cat_test',
        name: 'Testing Deck',
        colorValue: 0xFF00897B,
        iconName: 'code',
      );

      await db.insert('categories', category.toMap());

      final results = await db.query('categories');
      expect(results.length, equals(1));
      expect(results.first['name'], equals('Testing Deck'));
    });

    test('Insert, query, and delete Flashcard in SQLite', () async {
      final card = Flashcard(
        id: 'fc_test',
        question: 'What is Flutter?',
        answer: 'Google\'s UI toolkit for building natively compiled applications.',
        categoryId: 'cat_test',
      );

      await db.insert('flashcards', card.toMap());

      final results = await db.query('flashcards', where: 'id = ?', whereArgs: ['fc_test']);
      expect(results.length, equals(1));
      expect(results.first['question'], equals('What is Flutter?'));

      await db.delete('flashcards', where: 'id = ?', whereArgs: ['fc_test']);
      final resultsAfterDelete = await db.query('flashcards');
      expect(resultsAfterDelete.isEmpty, isTrue);
    });
  });
}
