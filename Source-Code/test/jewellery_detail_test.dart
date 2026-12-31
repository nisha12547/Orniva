import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  testWidgets('Detail screen displays all heritage fields and Save persists to Saved tab', (tester) async {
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
    expect(find.text('Origin'), findsOneWidget);
    expect(find.text('Historical Background'), findsOneWidget);
    expect(find.text('Materials'), findsOneWidget);
    expect(find.text('Cultural Significance'), findsOneWidget);
    expect(find.text('Traditional Uses'), findsOneWidget);
    expect(find.text('Tap to zoom'), findsOneWidget);

    // Save piece using the bottom action bar Save button
    await tester.tap(find.widgetWithText(OutlinedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Jaipur Kundan Bridal Haar saved to your collection'), findsOneWidget);

    // Return to Explore -> open Saved Collection tab and verify it appears there
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Jaipur Kundan Bridal Haar'), findsOneWidget);
  });

  testWidgets('Tapping detail photo opens fullscreen InteractiveViewer lightbox', (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jaipur Kundan Bridal Haar').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tap to zoom'));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byTooltip('Close viewer'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });
}
