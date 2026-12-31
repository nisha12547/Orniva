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

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Bangle'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bangle'));
    await tester.pumpAndSettle();
    expect(find.text('Untitled Kundan Bangle'), findsOneWidget);

    await tester.ensureVisible(find.text('Royal Kundan Haar'));
    await tester.tap(find.text('Royal Kundan Haar'));
    await tester.pumpAndSettle();
    expect(find.text('Loaded "Royal Kundan Haar" into Live Preview'), findsOneWidget);
  });

  testWidgets('Metal, stone, bead, pendant, pattern, and decor selections update live preview', (tester) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();

    for (final chipLabel in const [
      'Rose Gold',
      'Sapphire',
      'Coral Beads',
      'Crescent',
      'Filigree',
    ]) {
      final finder = find.widgetWithText(ChoiceChip, chipLabel).first;
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    for (final decorLabel in const ['Halo Frame', 'Double Chain']) {
      final finder = find.widgetWithText(FilterChip, decorLabel);
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final canvas = tester.widget<DesignPreviewCanvas>(find.byType(DesignPreviewCanvas));
    expect(canvas.metal.label, 'Rose Gold');
    expect(canvas.gemstone.label, 'Sapphire');
    expect(canvas.bead.label, 'Coral Beads');
    expect(canvas.pendant, 'Crescent');
    expect(canvas.pattern, 'Filigree');
    expect(canvas.decorations, containsAll({'Halo Frame', 'Double Chain'}));
    expect(find.text('Rose Gold • Sapphire • Coral Beads'), findsOneWidget);
    expect(find.text('Filigree • Crescent'), findsOneWidget);
  });

  testWidgets('Design Studio validates name and saves concept offline into Saved Collection', (tester) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save design offline'));
    await tester.tap(find.text('Save design offline'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a design name'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Design name'),
      'Temple Peacock Choker',
    );
    await tester.tap(find.text('Save design offline'));
    await tester.pumpAndSettle();
    expect(find.text('"Temple Peacock Choker" saved to Saved Collection → Designs'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Designs (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Temple Peacock Choker'), findsOneWidget);
  });
}
