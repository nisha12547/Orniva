import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/widgets/design_preview_canvas.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  testWidgets('Design Studio renders live preview, type chips, and ready-made base designs', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();

    expect(find.byType(DesignPreviewCanvas), findsOneWidget);
    expect(find.text('LIVE PREVIEW'), findsOneWidget);
    expect(find.text('Select Jewellery Type'), findsOneWidget);
    expect(find.text('Ready-Made Base Designs'), findsOneWidget);

    // Select Bangle type and confirm preview label updates
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Bangle'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bangle'));
    await tester.pumpAndSettle();
    expect(find.text('Untitled Kundan Bangle'), findsOneWidget);

    // Tap ready-made base template -> updates preview name and material
    await tester.ensureVisible(find.text('Royal Kundan Haar'));
    await tester.tap(find.text('Royal Kundan Haar'));
    await tester.pumpAndSettle();
    expect(find.text('Loaded "Royal Kundan Haar" into Live Preview'), findsOneWidget);
  });

  testWidgets('Design Studio validates name and saves concept offline into Saved Collection', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();

    // Validation check on empty design name
    await tester.ensureVisible(find.text('Save design offline'));
    await tester.tap(find.text('Save design offline'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a design name'), findsOneWidget);

    // Enter valid name & save
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Design name'),
      'Temple Peacock Choker',
    );
    await tester.tap(find.text('Save design offline'));
    await tester.pumpAndSettle();
    expect(find.text('"Temple Peacock Choker" saved to Saved Collection → Designs'), findsOneWidget);

    // Navigate to Saved -> Designs tab and verify saved item appears
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Designs (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Temple Peacock Choker'), findsOneWidget);
  });
}
