import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('SQLite seeds 15 questions across all 3 modes and stores quiz results locally', () async {
    final rawDb = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: OrnivaSqliteDatabase.schemaVersion,
        onCreate: (db, version) async {
          await OrnivaSqliteDatabase.createSchema(db);
          await OrnivaSqliteDatabase.seedCatalog(db, LearningService.featuredPieces);
          await OrnivaSqliteDatabase.seedQuizQuestions(db, LearningService.quizQuestions);
        },
      ),
    );
    final sqlite = OrnivaSqliteDatabase(database: rawDb);
    addTearDown(sqlite.close);

    final all = await sqlite.getQuizQuestions();
    expect(all.length, 15);
    expect((await sqlite.getQuizQuestions(mode: QuizMode.mcq.id)).length, 5);
    expect((await sqlite.getQuizQuestions(mode: QuizMode.identify.id)).length, 5);
    expect((await sqlite.getQuizQuestions(mode: QuizMode.regional.id)).length, 5);

    await sqlite.saveQuizResult(
      QuizResultRecord(
        id: 'res_1',
        mode: QuizMode.regional.id,
        score: 4,
        total: 5,
        completedAt: DateTime(2026, 12, 31),
      ),
    );

    final results = await sqlite.getQuizResults(mode: QuizMode.regional.id);
    expect(results.length, 1);
    expect(results.first.score, 4);
    expect(results.first.total, 5);
  });
}
