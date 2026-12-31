import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<OrnivaSqliteDatabase> openInMemoryDb() async {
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
    return OrnivaSqliteDatabase(database: rawDb);
  }

  test('SQLite seeds all 26 structured jewellery records with required heritage fields', () async {
    final db = await openInMemoryDb();
    addTearDown(db.close);

    final count = await db.countJewellery();
    expect(count, 26);

    final items = await db.getAllJewellery();
    for (final item in items) {
      expect(item.name, isNotEmpty);
      expect(item.description, isNotEmpty);
      expect(item.origin, isNotEmpty);
      expect(item.region, isNotEmpty);
      expect(item.material, isNotEmpty);
      expect(item.history, isNotEmpty);
      expect(item.culturalSignificance, isNotEmpty);
      expect(item.traditionalUsage, isNotEmpty);
    }
  });

  test('SQLite filters by category, region, and full-text heritage search', () async {
    final db = await openInMemoryDb();
    addTearDown(db.close);

    final waistBelts = await db.getJewelleryByCategory('waist_belts');
    expect(waistBelts.length, 3);

    final odishaItems = await db.getJewelleryByRegion('Odisha');
    expect(odishaItems.length, 2);

    final keralaItems = await db.getJewelleryByRegion('Kerala');
    expect(keralaItems.length, 2);

    final karnatakaItems = await db.getJewelleryByRegion('Karnataka');
    expect(karnatakaItems.length, 2);

    final andhraItems = await db.getJewelleryByRegion('Andhra Pradesh');
    expect(andhraItems.length, 2);

    final bengalItems = await db.getJewelleryByRegion('West Bengal');
    expect(bengalItems.length, 2);

    final searchByCultural = await db.searchJewellery('ajna chakra');
    expect(searchByCultural.length, 1);
    expect(searchByCultural.first.id, 'bikaneri_polki_tikka');

    final searchByHistory = await db.searchJewellery('Chola');
    expect(searchByHistory.length, greaterThanOrEqualTo(2));
  });

  test('SQLite supports CRUD for saved custom jewellery designs', () async {
    final db = await openInMemoryDb();
    addTearDown(db.close);

    final design = JewelleryDesign(
      id: 'sql_design_1',
      name: 'SQLite Lotus Collar',
      pieceType: 'Choker',
      craftStyle: 'Kundan',
      metalId: 'gold_24k',
      gemstoneId: 'ruby',
      motif: 'Lotus',
      notes: 'Saved in local SQLite',
      createdAt: DateTime(2026, 12, 31),
    );

    await db.upsertDesign(design);
    final loaded = await db.getAllDesigns();
    expect(loaded.length, 1);
    expect(loaded.first.name, 'SQLite Lotus Collar');

    await db.deleteDesign(design.id);
    expect(await db.getAllDesigns(), isEmpty);
  });
}
