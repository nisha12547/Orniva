import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/database/local_database.dart';
import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/services/design_service.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Saved jewellery favourites persist in SQLite across simulated app restarts', () async {
    final rawDb = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: OrnivaSqliteDatabase.schemaVersion,
        onCreate: (db, version) async {
          await OrnivaSqliteDatabase.createSchema(db);
          await OrnivaSqliteDatabase.seedCatalog(db, LearningService.featuredPieces);
        },
      ),
    );
    final sqlite = OrnivaSqliteDatabase(database: rawDb);
    addTearDown(sqlite.close);

    final prefs = await SharedPreferences.getInstance();
    final provider1 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs)),
      sqliteDatabase: sqlite,
    );
    await provider1.initialize();

    await provider1.toggleBookmark('jaipur_kundan_haar');
    await provider1.toggleBookmark('kerala_palakka_mala');
    expect(provider1.bookmarks.length, 2);

    // Simulated restart with cleared SharedPreferences reading SQLite favourites
    SharedPreferences.setMockInitialValues({});
    final restartedPrefs = await SharedPreferences.getInstance();
    final provider2 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: restartedPrefs)),
      sqliteDatabase: sqlite,
    );
    await provider2.initialize();

    expect(
      provider2.bookmarks,
      containsAll({'jaipur_kundan_haar', 'kerala_palakka_mala'}),
    );

    // Remove one favourite and confirm across another restart
    await provider2.toggleBookmark('jaipur_kundan_haar');
    SharedPreferences.setMockInitialValues({});
    final thirdPrefs = await SharedPreferences.getInstance();
    final provider3 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: thirdPrefs)),
      sqliteDatabase: sqlite,
    );
    await provider3.initialize();

    expect(provider3.bookmarks, {'kerala_palakka_mala'});
  });
}
