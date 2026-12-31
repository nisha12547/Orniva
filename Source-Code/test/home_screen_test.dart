import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  testWidgets('Home screen renders all 7 interactive sections', (tester) async {
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    expect(find.textContaining('Artisan'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('DESIGN STUDIO SHORTCUT'), findsOneWidget);
    expect(find.text('Popular Categories'), findsOneWidget);
    expect(find.text('Featured Jewellery'), findsOneWidget);
    expect(find.text('Regional Collections'), findsOneWidget);
    expect(find.text('Recently Viewed'), findsOneWidget);
  });

  testWidgets('Search filters featured jewellery and resets cleanly', (tester) async {
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tarakasi');
    await tester.pumpAndSettle();

    expect(find.text('Search Results (1)'), findsOneWidget);
    expect(find.text('Cuttack Tarakasi Choker'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Featured Jewellery'), findsOneWidget);
  });

  testWidgets('Category chip filters featured pieces', (tester) async {
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Temple'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Temple'));
    await tester.pumpAndSettle();

    expect(find.text('Thanjavur Lakshmi Haram'), findsOneWidget);
    expect(find.text('Cuttack Tarakasi Choker'), findsNothing);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('Tapping featured piece opens detail sheet and updates Recently Viewed', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Jaipur Kundan Bridal Haar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jaipur Kundan Bridal Haar').first);
    await tester.pumpAndSettle();

    expect(find.text('Design similar'), findsOneWidget);
    expect(find.text('Explore craft'), findsOneWidget);

    // Close modal sheet via tapping "Explore craft" or barrier
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Now tracked inside Recently Viewed section
    expect(find.text('Clear'), findsOneWidget);
    expect(find.text('Your viewing history is empty'), findsNothing);
  });

  testWidgets('Regional collection card opens RegionalCollectionScreen', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Rajasthan'));
    await tester.tap(find.text('Rajasthan'));
    await tester.pumpAndSettle();

    expect(find.text('Rajasthan Heritage'), findsOneWidget);
    expect(find.text('Jaipur Kundan & Meenakari'), findsOneWidget);
  });

  testWidgets('Design Studio shortcut navigates to Design Studio', (tester) async {
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Design Studio'));
    await tester.pumpAndSettle();

    expect(find.text('Create custom jewellery concepts'), findsOneWidget);
  });
}
