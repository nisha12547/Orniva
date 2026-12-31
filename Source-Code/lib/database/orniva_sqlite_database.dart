import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/jewellery_design.dart';
import '../models/jewellery_piece.dart';
import '../models/quiz_question.dart';
import '../services/learning_service.dart';

/// Local SQLite database for ORNIVA jewellery knowledge and saved designs.
/// Strictly offline — no cloud databases or remote endpoints.
class OrnivaSqliteDatabase {
  OrnivaSqliteDatabase({
    this._database,
    this.dbName = defaultDbName,
  });

  static const String defaultDbName = 'orniva_jewellery.db';
  static const int schemaVersion = 5;
  static const String jewelleryTable = 'jewellery_items';
  static const String designsTable = 'saved_designs';
  static const String favouritesTable = 'saved_favourites';
  static const String quizQuestionsTable = 'quiz_questions';
  static const String quizResultsTable = 'quiz_results';

  final String dbName;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    final databasesPath = await getDatabasesPath();
    final fullPath = p.join(databasesPath, dbName);
    _database = await openDatabase(
      fullPath,
      version: schemaVersion,
      onCreate: (db, version) async {
        await createSchema(db);
        await seedCatalog(db, LearningService.featuredPieces);
        await seedQuizQuestions(db, LearningService.quizQuestions);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await seedCatalog(db, LearningService.featuredPieces);
        }
        if (oldVersion < 3) {
          for (final stmt in const [
            "ALTER TABLE $designsTable ADD COLUMN bead_id TEXT NOT NULL DEFAULT 'pearl'",
            "ALTER TABLE $designsTable ADD COLUMN pendant TEXT NOT NULL DEFAULT 'Lotus Drop'",
            "ALTER TABLE $designsTable ADD COLUMN pattern TEXT NOT NULL DEFAULT 'Smooth'",
            "ALTER TABLE $designsTable ADD COLUMN decorations_json TEXT NOT NULL DEFAULT '[\"Sparkles\"]'",
            "ALTER TABLE $designsTable ADD COLUMN updated_at TEXT NOT NULL DEFAULT ''",
          ]) {
            try {
              await db.execute(stmt);
            } catch (_) {
              // Column already exists.
            }
          }
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $favouritesTable (
              piece_id TEXT PRIMARY KEY,
              saved_at TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 5) {
          await createQuizTables(db);
          await seedQuizQuestions(db, LearningService.quizQuestions);
        }
      },
    );
    return _database!;
  }

  /// Creates the local SQLite schema. Public for in-memory test initialization.
  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $jewelleryTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        craft_id TEXT NOT NULL,
        category_id TEXT NOT NULL,
        category TEXT NOT NULL,
        origin TEXT NOT NULL,
        region TEXT NOT NULL,
        era TEXT NOT NULL,
        material TEXT NOT NULL,
        metal_label TEXT NOT NULL,
        gemstone_label TEXT NOT NULL,
        description TEXT NOT NULL,
        history TEXT NOT NULL,
        cultural_significance TEXT NOT NULL,
        traditional_usage TEXT NOT NULL,
        accent_color INTEGER NOT NULL,
        icon_key TEXT NOT NULL,
        image_path TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $designsTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        piece_type TEXT NOT NULL,
        craft_style TEXT NOT NULL,
        metal_id TEXT NOT NULL,
        gemstone_id TEXT NOT NULL,
        bead_id TEXT NOT NULL DEFAULT 'pearl',
        pendant TEXT NOT NULL DEFAULT 'Lotus Drop',
        pattern TEXT NOT NULL DEFAULT 'Smooth',
        decorations_json TEXT NOT NULL DEFAULT '["Sparkles"]',
        motif TEXT NOT NULL,
        notes TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $favouritesTable (
        piece_id TEXT PRIMARY KEY,
        saved_at TEXT NOT NULL
      )
    ''');

    await createQuizTables(db);
  }

  static Future<void> createQuizTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $quizQuestionsTable (
        id TEXT PRIMARY KEY,
        mode TEXT NOT NULL,
        craft_id TEXT NOT NULL,
        question TEXT NOT NULL,
        options_json TEXT NOT NULL,
        correct_index INTEGER NOT NULL,
        explanation TEXT NOT NULL,
        image_path TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $quizResultsTable (
        id TEXT PRIMARY KEY,
        mode TEXT NOT NULL,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> seedQuizQuestions(
    Database db,
    List<QuizQuestion> questions,
  ) async {
    final batch = db.batch();
    for (final q in questions) {
      batch.insert(
        quizQuestionsTable,
        q.toSqlMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Seeds the structured traditional jewellery catalog inside a transaction.
  static Future<void> seedCatalog(
    Database db,
    List<JewelleryPiece> items,
  ) async {
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        jewelleryTable,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> seedIfEmpty({
    List<JewelleryPiece> seedItems = LearningService.featuredPieces,
  }) async {
    final db = await database;
    final count = await countJewellery();
    if (count < seedItems.length) {
      await seedCatalog(db, seedItems);
    }
  }

  Future<int> countJewellery() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS total FROM $jewelleryTable');
    return (rows.first['total'] as int?) ?? 0;
  }

  Future<List<JewelleryPiece>> getAllJewellery() async {
    final db = await database;
    final rows = await db.query(jewelleryTable);
    return rows.map(JewelleryPiece.fromMap).toList();
  }

  Future<JewelleryPiece?> getJewelleryById(String id) async {
    final db = await database;
    final rows = await db.query(
      jewelleryTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return JewelleryPiece.fromMap(rows.first);
  }

  Future<List<JewelleryPiece>> getJewelleryByCategory(String categoryId) async {
    final db = await database;
    final rows = await db.query(
      jewelleryTable,
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    return rows.map(JewelleryPiece.fromMap).toList();
  }

  Future<List<JewelleryPiece>> getJewelleryByRegion(String region) async {
    final db = await database;
    final rows = await db.query(
      jewelleryTable,
      where: 'LOWER(region) = ?',
      whereArgs: [region.toLowerCase()],
    );
    return rows.map(JewelleryPiece.fromMap).toList();
  }

  Future<List<JewelleryPiece>> searchJewellery(String query) async {
    final db = await database;
    final pattern = '%${query.trim().toLowerCase()}%';
    final rows = await db.query(
      jewelleryTable,
      where: '''
        LOWER(name) LIKE ?
        OR LOWER(description) LIKE ?
        OR LOWER(origin) LIKE ?
        OR LOWER(region) LIKE ?
        OR LOWER(material) LIKE ?
        OR LOWER(history) LIKE ?
        OR LOWER(cultural_significance) LIKE ?
        OR LOWER(traditional_usage) LIKE ?
        OR LOWER(category) LIKE ?
      ''',
      whereArgs: List.filled(9, pattern),
    );
    return rows.map(JewelleryPiece.fromMap).toList();
  }

  Future<void> upsertJewellery(JewelleryPiece piece) async {
    final db = await database;
    await db.insert(
      jewelleryTable,
      piece.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<JewelleryDesign>> getAllDesigns() async {
    final db = await database;
    final rows = await db.query(designsTable, orderBy: 'updated_at DESC, created_at DESC');
    return rows.map(JewelleryDesign.fromSqlMap).toList();
  }

  Future<void> upsertDesign(JewelleryDesign design) async {
    final db = await database;
    await db.insert(
      designsTable,
      design.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteDesign(String id) async {
    final db = await database;
    await db.delete(designsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<String>> getFavouriteIds() async {
    final db = await database;
    final rows = await db.query(favouritesTable, orderBy: 'saved_at DESC');
    return rows.map((row) => row['piece_id'] as String).toList();
  }

  Future<void> addFavourite(String pieceId) async {
    final db = await database;
    await db.insert(
      favouritesTable,
      {
        'piece_id': pieceId,
        'saved_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavourite(String pieceId) async {
    final db = await database;
    await db.delete(favouritesTable, where: 'piece_id = ?', whereArgs: [pieceId]);
  }

  Future<void> clearFavourites() async {
    final db = await database;
    await db.delete(favouritesTable);
  }

  Future<void> clearDesignsAndQuizResults() async {
    final db = await database;
    await db.delete(designsTable);
    await db.delete(quizResultsTable);
  }

  Future<List<QuizQuestion>> getQuizQuestions({String? mode}) async {
    final db = await database;
    final rows = mode == null
        ? await db.query(quizQuestionsTable)
        : await db.query(quizQuestionsTable, where: 'mode = ?', whereArgs: [mode]);
    return rows.map(QuizQuestion.fromSqlMap).toList();
  }

  Future<void> saveQuizResult(QuizResultRecord record) async {
    final db = await database;
    await db.insert(
      quizResultsTable,
      record.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<QuizResultRecord>> getQuizResults({String? mode}) async {
    final db = await database;
    final rows = mode == null
        ? await db.query(quizResultsTable, orderBy: 'completed_at DESC')
        : await db.query(
            quizResultsTable,
            where: 'mode = ?',
            whereArgs: [mode],
            orderBy: 'completed_at DESC',
          );
    return rows.map(QuizResultRecord.fromSqlMap).toList();
  }

  Future<void> close() async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      await existing.close();
      _database = null;
    }
  }
}
