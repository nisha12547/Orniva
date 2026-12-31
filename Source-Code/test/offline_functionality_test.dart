import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/database/local_database.dart';
import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/models/jewellery_filter.dart';
import 'package:orniva/models/jewellery_piece.dart';
import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/services/design_service.dart';
import 'package:orniva/services/learning_service.dart';
import 'package:orniva/theme/app_theme.dart';
import 'package:orniva/widgets/jewellery_photo.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('lib/ contains zero network, cloud, or backend service references', () {
    final forbidden = RegExp(
      r'https?://|Image\.network|NetworkImage|firebase|supabase|package:http|package:dio|cloud_firestore|WebSocket|Socket\.connect',
      caseSensitive: false,
    );

    final libDir = Directory('lib');
    final dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

    expect(dartFiles, isNotEmpty);
    for (final file in dartFiles) {
      final content = file.readAsStringSync();
      expect(
        forbidden.hasMatch(content),
        isFalse,
        reason: 'Unexpected network/cloud reference found in ${file.path}',
      );
    }
  });

  testWidgets('JewelleryPhoto renders styled fallback gracefully for missing local assets', (tester) async {
    const missingPiece = JewelleryPiece(
      id: 'missing_test',
      name: 'Unavailable Heirloom',
      craftId: 'kundan',
      categoryId: 'necklaces',
      category: 'Kundan',
      origin: 'Jaipur',
      region: 'Rajasthan',
      era: 'Heritage',
      material: '24K gold',
      metalLabel: '24K Gold',
      gemstoneLabel: 'Polki',
      description: 'Test fallback description',
      history: 'Test history',
      culturalSignificance: 'Test culture',
      traditionalUsage: 'Test usage',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.diamond_outlined,
      imagePath: 'assets/images/does_not_exist_offline.jpg',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SizedBox(
            width: 160,
            height: 160,
            child: JewelleryPhoto(piece: missingPiece),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.diamond_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Full offline end-to-end flow works using local SQLite and SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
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

    final prefs = await SharedPreferences.getInstance();
    final provider = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs)),
      sqliteDatabase: sqlite,
    );
    await provider.initialize();

    // 1. Offline jewellery info & categories
    expect(provider.sqliteActive, isTrue);
    expect(provider.featuredPieces.length, 26);
    expect(provider.jewelleryCategories.length, 8);
    expect(provider.regionalCollections.length, 8);

    // 2. Offline search & filter
    final keralaSearch = provider.queryPieces(
      const JewelleryFilter(query: 'Kasavu', region: 'Kerala'),
    );
    expect(keralaSearch.length, 1);
    expect(keralaSearch.first.id, 'kerala_palakka_mala');

    // 3. Offline saved collection
    await provider.toggleBookmark('kerala_palakka_mala');
    expect(provider.bookmarks.contains('kerala_palakka_mala'), isTrue);

    // 4. Offline Design Studio save
    await provider.addDesign(
      JewelleryDesign(
        id: 'offline_d1',
        name: 'Offline Bridal Necklace',
        pieceType: 'Necklace',
        craftStyle: 'Kundan',
        metalId: 'gold_24k',
        gemstoneId: 'ruby',
        motif: 'Lotus',
        notes: 'Saved with no internet',
        createdAt: DateTime(2026, 12, 31),
      ),
    );
    expect(provider.designs.length, 1);

    // 5. Offline learning progress statistics
    await provider.markModuleCompleted('kundan');
    await provider.recordQuizScore(QuizMode.regional.id, 5, total: 5);
    final stats = provider.learningStats;
    expect(stats.completedCrafts, 1);
    expect(stats.completedQuizModes, 1);
    expect(stats.savedJewelleryCount, 1);
    expect(stats.savedDesignsCount, 1);
    expect(stats.totalAccuracyPercent, 100);
  });
}
