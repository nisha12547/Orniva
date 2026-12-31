import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';
import 'package:orniva/widgets/jewellery_photo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  testWidgets('Explore screen displays jewellery cards with images, filters, and regions', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.text('Explore Heritage'), findsOneWidget);
    expect(find.text('26 pieces'), findsOneWidget);
    expect(find.byType(JewelleryPhoto), findsWidgets);

    // Filter by category (scroll chip into view on narrow phone viewport)
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Filigree'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Filigree'));
    await tester.pumpAndSettle();
    expect(find.text('4 pieces'), findsOneWidget);
    expect(find.text('Cuttack Tarakasi Choker'), findsOneWidget);

    // Reset filters (ensure scrolled out from under AppBar)
    await tester.ensureVisible(find.text('Reset filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('26 pieces'), findsOneWidget);

    // Filter by region
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Tamil Nadu'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tamil Nadu'));
    await tester.pumpAndSettle();
    expect(find.text('5 pieces'), findsOneWidget);
    expect(find.text('Thanjavur Lakshmi Haram'), findsOneWidget);
  });

  testWidgets('Tapping an Explore card navigates to JewelleryDetailScreen', (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Jaipur Kundan Bridal Haar').first);
    await tester.pumpAndSettle();

    expect(find.byType(JewelleryDetailScreen), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Craft Tradition: Kundan Jewellery'), findsOneWidget);
    expect(find.text('Design similar'), findsOneWidget);

    // Design similar returns to main shell on Design Studio tab
    await tester.ensureVisible(find.text('Design similar'));
    await tester.tap(find.text('Design similar'));
    await tester.pumpAndSettle();

    expect(find.text('Create custom jewellery concepts'), findsOneWidget);
  });
}
