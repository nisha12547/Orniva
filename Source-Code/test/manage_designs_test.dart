import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/database/local_database.dart';
import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/models/jewellery_design.dart';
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

  test('SQLite preserves all customisation fields across restart, edit, duplicate, and delete', () async {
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

    final original = JewelleryDesign(
      id: 'd_custom_1',
      name: 'Nizami Rose Choker',
      pieceType: 'Choker',
      craftStyle: 'Polki',
      metalId: 'rose_gold',
      gemstoneId: 'sapphire',
      beadId: 'coral',
      pendant: 'Crescent',
      pattern: 'Filigree',
      decorations: const ['Halo Frame', 'Double Chain'],
      motif: 'Peacock',
      notes: 'Bridal heirloom concept',
      createdAt: DateTime(2026, 12, 31),
    );

    await provider1.addDesign(original);

    // Simulate app restart with brand-new provider reading the same SQLite DB
    SharedPreferences.setMockInitialValues({});
    final restartedPrefs = await SharedPreferences.getInstance();
    final provider2 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: restartedPrefs)),
      sqliteDatabase: sqlite,
    );
    await provider2.initialize();

    expect(provider2.designs.length, 1);
    final restored = provider2.designs.first;
    expect(restored.name, 'Nizami Rose Choker');
    expect(restored.metalId, 'rose_gold');
    expect(restored.gemstoneId, 'sapphire');
    expect(restored.beadId, 'coral');
    expect(restored.pendant, 'Crescent');
    expect(restored.pattern, 'Filigree');
    expect(restored.decorations, ['Halo Frame', 'Double Chain']);
    expect(restored.motif, 'Peacock');
    expect(restored.notes, 'Bridal heirloom concept');

    // Edit & verify
    await provider2.updateDesign(restored.copyWith(name: 'Updated Royal Choker'));
    expect((await sqlite.getAllDesigns()).first.name, 'Updated Royal Choker');

    // Duplicate & verify
    final copy = await provider2.duplicateDesign(provider2.designs.first);
    expect(copy.name, 'Updated Royal Choker (Copy)');
    expect((await sqlite.getAllDesigns()).length, 2);

    // Delete & verify
    await provider2.deleteDesign(copy.id);
    expect((await sqlite.getAllDesigns()).length, 1);
  });
}
