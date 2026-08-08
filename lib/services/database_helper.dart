import 'dart:io';
import 'package:flutter/foundation.dart' hide Category;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../models/study_session.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flashmaster.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // If running on desktop (Windows/Linux/macOS), initialize FFI
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final appDocDir = await getApplicationDocumentsDirectory();
      path = join(appDocDir.path, 'FlashMaster', filePath);
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const textNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE categories (
        id $textType PRIMARY KEY,
        name $textType,
        colorValue $integerType,
        iconName $textType,
        createdAt $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcards (
        id $textType PRIMARY KEY,
        question $textType,
        answer $textType,
        categoryId $textType,
        difficulty $textType,
        isFavorite $integerType,
        masteryLevel $integerType,
        timesReviewed $integerType,
        timesCorrect $integerType,
        createdAt $textType,
        lastReviewedAt $textNullable,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE study_sessions (
        id $textType PRIMARY KEY,
        categoryId $textNullable,
        totalCards $integerType,
        correctCards $integerType,
        durationSeconds $integerType,
        completedAt $textType
      )
    ''');

    // Seed default categories
    for (final category in AppConstants.defaultCategories) {
      await db.insert('categories', category.toMap());
    }

    // Seed default flashcards
    for (final flashcard in AppConstants.defaultFlashcards) {
      await db.insert('flashcards', flashcard.toMap());
    }
  }

  // --- FLASHCARD CRUD ---

  Future<int> insertFlashcard(Flashcard flashcard) async {
    final db = await instance.database;
    return await db.insert(
      'flashcards',
      flashcard.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    final db = await instance.database;
    final result = await db.query('flashcards', orderBy: 'createdAt DESC');
    return result.map((map) => Flashcard.fromMap(map)).toList();
  }

  Future<List<Flashcard>> getFlashcardsByCategory(String categoryId) async {
    final db = await instance.database;
    final result = await db.query(
      'flashcards',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Flashcard.fromMap(map)).toList();
  }

  Future<int> updateFlashcard(Flashcard flashcard) async {
    final db = await instance.database;
    return await db.update(
      'flashcards',
      flashcard.toMap(),
      where: 'id = ?',
      whereArgs: [flashcard.id],
    );
  }

  Future<int> deleteFlashcard(String id) async {
    final db = await instance.database;
    return await db.delete(
      'flashcards',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleFavorite(String id, bool currentStatus) async {
    final db = await instance.database;
    return await db.update(
      'flashcards',
      {'isFavorite': currentStatus ? 0 : 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateMastery(String id, bool gotIt) async {
    final db = await instance.database;
    final maps = await db.query(
      'flashcards',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      final card = Flashcard.fromMap(maps.first);
      final newTimesReviewed = card.timesReviewed + 1;
      final newTimesCorrect = card.timesCorrect + (gotIt ? 1 : 0);

      // Simple Leitner/mastery calculation algorithm
      int newMastery = card.masteryLevel;
      if (gotIt) {
        newMastery = (newMastery + 25).clamp(0, 100);
      } else {
        newMastery = (newMastery - 20).clamp(0, 100);
      }

      await db.update(
        'flashcards',
        {
          'timesReviewed': newTimesReviewed,
          'timesCorrect': newTimesCorrect,
          'masteryLevel': newMastery,
          'lastReviewedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // --- CATEGORY CRUD ---

  Future<int> insertCategory(Category category) async {
    final db = await instance.database;
    return await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Category>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((map) => Category.fromMap(map)).toList();
  }

  Future<int> updateCategory(Category category) async {
    final db = await instance.database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(String id) async {
    final db = await instance.database;
    // Delete associated flashcards first
    await db.delete('flashcards', where: 'categoryId = ?', whereArgs: [id]);
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // --- STUDY SESSION LOGS ---

  Future<int> insertStudySession(StudySession session) async {
    final db = await instance.database;
    return await db.insert('study_sessions', session.toMap());
  }

  Future<List<StudySession>> getAllStudySessions() async {
    final db = await instance.database;
    final result = await db.query('study_sessions', orderBy: 'completedAt DESC');
    return result.map((map) => StudySession.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
