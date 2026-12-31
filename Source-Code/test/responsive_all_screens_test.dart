import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/category_collection_screen.dart';
import 'package:orniva/screens/compare_screen.dart';
import 'package:orniva/screens/dashboard_screen.dart';
import 'package:orniva/screens/design_editor_screen.dart';
import 'package:orniva/screens/design_screen.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';
import 'package:orniva/screens/learn_screen.dart';
import 'package:orniva/screens/learning_activities_screen.dart';
import 'package:orniva/screens/learning_progress_screen.dart';
import 'package:orniva/screens/my_designs_screen.dart';
import 'package:orniva/screens/onboarding_screen.dart';
import 'package:orniva/screens/profile_screen.dart';
import 'package:orniva/screens/quiz_session_screen.dart';
import 'package:orniva/screens/regional_collection_screen.dart';
import 'package:orniva/screens/saved_screen.dart';
import 'package:orniva/screens/splash_screen.dart';
import 'package:orniva/services/learning_service.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  const viewports = [
    ('small_phone_320x568', Size(320, 568)),
    ('compact_phone_360x780', Size(360, 780)),
    ('standard_phone_412x915', Size(412, 915)),
    ('tablet_900x720', Size(900, 720)),
  ];

  Future<OrnivaProvider> makeSeededProvider() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
    final provider = OrnivaProvider();
    await provider.initialize();
    await provider.toggleBookmark('jaipur_kundan_haar');
    await provider.toggleBookmark('kerala_palakka_mala');
    await provider.markPieceViewed('thanjavur_oddiyanam');
    await provider.markModuleCompleted('kundan');
    await provider.recordQuizScore(QuizMode.mcq.id, 4, total: 5);
    await provider.addDesign(
      JewelleryDesign(
        id: 'resp_d1',
        name: 'Bridal Temple Lotus Haar',
        pieceType: 'Necklace',
        craftStyle: 'Temple',
        metalId: 'gold_22k',
        gemstoneId: 'ruby',
        beadId: 'pearl',
        pendant: 'Lotus Drop',
        pattern: 'Engraved',
        decorations: const ['Sparkles', 'Halo Frame'],
        motif: 'Lotus',
        notes: 'Long artisan note for testing responsive card wrapping cleanly.',
        createdAt: DateTime(2026, 12, 31),
      ),
    );
    return provider;
  }

  for (final (label, size) in viewports) {
    testWidgets('All ORNIVA screens render with 0 overflows on $label', (tester) async {
      final provider = await makeSeededProvider();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final screens = <(String, Widget)>[
        ('SplashScreen', SplashScreen(onFinished: () {})),
        ('OnboardingScreen', OnboardingScreen(onFinished: () {})),
        ('DashboardScreen', Scaffold(body: DashboardScreen(onExploreLearn: () {}, onOpenDesign: () {}))),
        ('LearnScreen', LearnScreen(onOpenDesign: () {})),
        ('CategoryCollectionScreen', CategoryCollectionScreen(category: LearningService.jewelleryCategories.first, onOpenDesign: () {})),
        ('RegionalCollectionScreen', RegionalCollectionScreen(collection: LearningService.regionalCollections.first, onOpenDesign: () {})),
        ('JewelleryDetailScreen', JewelleryDetailScreen(piece: LearningService.featuredPieces.first, onDesignSimilar: () {})),
        ('DesignScreen', const DesignScreen()),
        ('DesignEditorScreen', const DesignEditorScreen()),
        ('MyDesignsScreen', const MyDesignsScreen()),
        ('SavedScreen', SavedScreen(onExplore: () {}, onOpenDesign: () {})),
        ('CompareScreen', const CompareScreen()),
        ('LearningActivitiesScreen', const LearningActivitiesScreen()),
        ('QuizSessionScreen', QuizSessionScreen(mode: QuizMode.identify, questions: provider.questionsForMode(QuizMode.identify))),
        ('LearningProgressScreen', const LearningProgressScreen()),
        ('ProfileScreen', const ProfileScreen()),
      ];

      for (final (screenName, screen) in screens) {
        await tester.pumpWidget(
          OrnivaScope(
            provider: provider,
            child: MaterialApp(
              theme: AppTheme.light,
              home: screen,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final err = tester.takeException();
        expect(
          err,
          isNull,
          reason: '$screenName overflowed or threw on $label: $err',
        );
      }

      // Main 5-tab app shell with bottom navigation
      await tester.pumpWidget(OrnivaApp(provider: provider, showSplash: false));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'OrnivaApp shell failed on $label',
      );
    });
  }

  testWidgets('Large text scale (125%) and open keyboard cause 0 overflows on compact phone', (tester) async {
    final provider = await makeSeededProvider();
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final keyboardScreens = <(String, Widget)>[
      ('DashboardScreen', Scaffold(body: DashboardScreen(onExploreLearn: () {}, onOpenDesign: () {}))),
      ('LearnScreen', LearnScreen(onOpenDesign: () {})),
      ('DesignScreen', const DesignScreen()),
      ('ProfileScreen', const ProfileScreen()),
    ];

    for (final (name, widget) in keyboardScreens) {
      await tester.pumpWidget(
        OrnivaScope(
          provider: provider,
          child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.25),
              ),
              child: child!,
            ),
            home: widget,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final err = tester.takeException();
      expect(err, isNull, reason: '$name failed with keyboard + 125% text: $err');
    }
  });
}
