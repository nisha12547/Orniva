import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/jewellery_options.dart';
import 'package:orniva/database/local_database.dart';
import 'package:orniva/database/orniva_sqlite_database.dart';
import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/models/user_preferences.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/category_collection_screen.dart';
import 'package:orniva/screens/compare_screen.dart';
import 'package:orniva/screens/design_screen.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';
import 'package:orniva/screens/learning_activities_screen.dart';
import 'package:orniva/screens/learning_progress_screen.dart';
import 'package:orniva/screens/my_designs_screen.dart';
import 'package:orniva/screens/onboarding_screen.dart';
import 'package:orniva/screens/profile_screen.dart';
import 'package:orniva/screens/regional_collection_screen.dart';
import 'package:orniva/screens/splash_screen.dart';
import 'package:orniva/services/design_export_service.dart';
import 'package:orniva/services/design_service.dart';
import 'package:orniva/services/learning_service.dart';
import 'package:orniva/theme/app_theme.dart';
import 'package:orniva/widgets/design_export_sheet.dart';
import 'package:orniva/widgets/design_preview_canvas.dart';
import 'package:orniva/widgets/orniva_bottom_nav.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('E2E Persistence: designs, favourites, quiz scores, and prefs survive app restarts in SQLite', () async {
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

    // Session 1: Create full custom design, save favourite, complete quiz, edit profile
    SharedPreferences.setMockInitialValues({});
    final prefs1 = await SharedPreferences.getInstance();
    final session1 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs1)),
      sqliteDatabase: sqlite,
    );
    await session1.initialize();

    expect(session1.sqliteActive, isTrue);
    expect(session1.featuredPieces.length, 26);

    final created = JewelleryDesign(
      id: 'e2e_design_1',
      name: 'Mysore Royal Peacock Choker',
      pieceType: 'Choker',
      craftStyle: 'Temple',
      metalId: 'rose_gold',
      gemstoneId: 'sapphire',
      beadId: 'coral',
      pendant: 'Crescent',
      pattern: 'Filigree',
      decorations: const ['Halo Frame', 'Double Chain', 'Sparkles'],
      motif: 'Peacock',
      notes: 'Created for end-to-end verification',
      createdAt: DateTime(2026, 12, 31, 12, 0),
    );
    await session1.addDesign(created);
    await session1.toggleBookmark('kerala_palakka_mala');
    await session1.markModuleCompleted('temple');
    await session1.recordQuizScore(QuizMode.regional.id, 5, total: 5);
    await session1.updateUserPreferences(
      const UserPreferences(
        displayName: 'Ananya Rao',
        preferredRegion: 'Karnataka',
        profileImagePath: '/local/ananya.jpg',
        fontScale: 1.1,
        useClassicSerif: false,
      ),
    );

    // Session 2: Simulate full app restart (new provider reading same SQLite + prefs)
    final session2 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs1)),
      sqliteDatabase: sqlite,
    );
    await session2.initialize();

    expect(session2.designs.length, 1);
    final restored = session2.designs.first;
    expect(restored.name, 'Mysore Royal Peacock Choker');
    expect(restored.metalId, 'rose_gold');
    expect(restored.gemstoneId, 'sapphire');
    expect(restored.beadId, 'coral');
    expect(restored.pendant, 'Crescent');
    expect(restored.pattern, 'Filigree');
    expect(restored.decorations, containsAll({'Halo Frame', 'Double Chain', 'Sparkles'}));
    expect(session2.bookmarks, {'kerala_palakka_mala'});
    expect(session2.completedModules, {'temple'});
    expect(session2.quizScores[QuizMode.regional.id], 5);
    expect(session2.userPreferences.displayName, 'Ananya Rao');
    expect(session2.userPreferences.preferredRegion, 'Karnataka');

    // Edit design and verify after Session 3 restart
    await session2.updateDesign(
      restored.copyWith(name: 'Mysore Peacock Heirloom v2', pattern: 'Engraved'),
    );
    final copy = await session2.duplicateDesign(session2.designs.first);

    final session3 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs1)),
      sqliteDatabase: sqlite,
    );
    await session3.initialize();

    expect(session3.designs.length, 2);
    expect(session3.designs.any((d) => d.name == 'Mysore Peacock Heirloom v2' && d.pattern == 'Engraved'), isTrue);
    expect(session3.designs.any((d) => d.id == copy.id), isTrue);

    // Delete duplicate and verify after Session 4 restart
    await session3.deleteDesign(copy.id);
    final session4 = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs1)),
      sqliteDatabase: sqlite,
    );
    await session4.initialize();
    expect(session4.designs.length, 1);
    expect(session4.designs.first.name, 'Mysore Peacock Heirloom v2');
  });

  testWidgets('E2E UI Journey: Splash -> Onboarding -> Home -> Explore -> Filter -> Detail/Save -> Studio -> My Designs -> Quiz -> Progress -> Profile', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Splash -> Onboarding (3 screens)
    await tester.pumpWidget(const OrnivaApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Traditional Jewellery Exploration'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Jewellery Learning Modules'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Jewellery Designing'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    // 2. Main 5-tab Home shell
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.text('ORNIVA'), findsOneWidget);

    // Category navigation from Home
    await tester.ensureVisible(find.text('Rings'));
    await tester.tap(find.text('Rings'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryCollectionScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Regional collection navigation from Home
    await tester.ensureVisible(find.text('Kerala'));
    await tester.tap(find.text('Kerala'));
    await tester.pumpAndSettle();
    expect(find.byType(RegionalCollectionScreen), findsOneWidget);
    expect(find.text('Malabar Palakka Mala'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Explore, Search, Filters, Sort & Save from Detail
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('26 pieces'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Kundan');
    await tester.pumpAndSettle();
    expect(find.text('Jaipur Kundan Bridal Haar'), findsOneWidget);

    // Open Detail -> Save -> Compare
    await tester.tap(find.text('Jaipur Kundan Bridal Haar').first);
    await tester.pumpAndSettle();
    expect(find.byType(JewelleryDetailScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.byTooltip('Compare with another piece'));
    await tester.pumpAndSettle();
    expect(find.byType(CompareScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify clear-all & sort
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('26 pieces'), findsOneWidget);
    await tester.tap(find.text('Sort: Featured'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name A–Z'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Name A–Z'), findsOneWidget);

    // 4. Design Studio -> Customise -> Save -> Manage in My Designs
    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();
    expect(find.byType(DesignPreviewCanvas), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Rose Gold'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Rose Gold'));
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Sapphire'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sapphire'));
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Crescent'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crescent'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(TextFormField, 'Design name'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Design name'),
      'E2E Sapphire Haar',
    );
    await tester.ensureVisible(find.text('Save design offline'));
    await tester.tap(find.text('Save design offline'));
    await tester.pumpAndSettle();

    // Open My Designs -> Duplicate -> Edit -> Delete
    await tester.ensureVisible(find.byTooltip('My Designs'));
    await tester.tap(find.byTooltip('My Designs'));
    await tester.pumpAndSettle();
    expect(find.byType(MyDesignsScreen), findsOneWidget);
    expect(find.text('E2E Sapphire Haar'), findsOneWidget);

    await tester.tap(find.byTooltip('Duplicate design'));
    await tester.pumpAndSettle();
    expect(find.text('My Designs (2)'), findsOneWidget);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.byType(DesignScreen), findsOneWidget);
    expect(find.text('Edit Design'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete design').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('My Designs (1)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 5. Saved Collection verifies saved heritage piece and design
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Designs (1)'), findsOneWidget);
    expect(find.text('Jaipur Kundan Bridal Haar'), findsOneWidget);

    // 6. Profile -> Learning Activities & Progress Dashboard
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Learning Activities'));
    await tester.tap(find.text('Learning Activities'));
    await tester.pumpAndSettle();
    expect(find.byType(LearningActivitiesScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View dashboard'));
    await tester.tap(find.text('View dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(LearningProgressScreen), findsOneWidget);
    expect(find.text('Saved Jewellery (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E2E Export: customised DesignPreviewCanvas exports valid real PNG and shares', (tester) async {
    final key = GlobalKey();
    DesignExportResult? shared;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                SizedBox(
                  width: 360,
                  child: RepaintBoundary(
                    key: key,
                    child: DesignPreviewCanvas(
                      designName: 'E2E Export Haar',
                      pieceType: 'Necklace',
                      craftStyle: 'Kundan',
                      metal: JewelleryOptions.metals[2],
                      gemstone: JewelleryOptions.gemstones[2],
                      bead: JewelleryOptions.beads[2],
                      pendant: 'Crescent',
                      pattern: 'Filigree',
                      decorations: const {'Sparkles', 'Halo Frame'},
                      motif: 'Lotus',
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => showDesignExportSheet(
                    context: context,
                    designName: 'E2E Export Haar',
                    pieceType: 'Necklace',
                    craftStyle: 'Kundan',
                    metal: JewelleryOptions.metals[2],
                    gemstone: JewelleryOptions.gemstones[2],
                    bead: JewelleryOptions.beads[2],
                    pendant: 'Crescent',
                    pattern: 'Filigree',
                    decorations: const {'Sparkles', 'Halo Frame'},
                    motif: 'Lotus',
                    service: DesignExportService(
                      captureBytesOverride: (_) async =>
                          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
                      saveBytesOverride: (name, bytes) async => DesignExportResult(
                        filePath: '/mock/e2e_export.png',
                        fileName: 'e2e_export.png',
                        byteLength: bytes.length,
                      ),
                      shareFileOverride: (result, _) async => shared = result,
                    ),
                  ),
                  child: const Text('Export'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Real PNG rasterization check
    Uint8List? realPng;
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await boundary.toImage(pixelRatio: 2.0);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      realPng = data?.buffer.asUint8List();
    });
    expect(realPng, isNotNull);
    expect(realPng!.length, greaterThan(5000));
    expect(realPng!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

    // Export confirmation & share sheet trigger
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export PNG'));
    await tester.pumpAndSettle();
    expect(find.text('Export confirmed'), findsOneWidget);
    await tester.tap(find.text('Share Design'));
    await tester.pumpAndSettle();
    expect(shared?.fileName, 'e2e_export.png');
  });
}
