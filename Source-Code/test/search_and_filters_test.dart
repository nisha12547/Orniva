import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/models/jewellery_filter.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  const allPieces = LearningService.featuredPieces;

  test('JewelleryFilter searches locally by name, category, region, and material', () {
    // Name
    final byName = const JewelleryFilter(query: 'Kasumala').apply(allPieces);
    expect(byName.length, 1);
    expect(byName.first.id, 'kerala_kasumala');

    // Category (jewellery type)
    final byType = const JewelleryFilter(query: 'waist belts').apply(allPieces);
    expect(byType.length, 3);

    // Region
    final byRegion = const JewelleryFilter(query: 'Karnataka').apply(allPieces);
    expect(byRegion.length, 2);

    // Material
    final byMaterial = const JewelleryFilter(query: 'turquoise').apply(allPieces);
    expect(byMaterial.length, 2);
  });

  test('JewelleryFilter combines filters and sorts accurately', () {
    final filter = const JewelleryFilter(
      region: 'Kerala',
      material: 'Emerald',
    );
    expect(filter.activeFilterCount, 2);
    expect(filter.hasActiveFilters, isTrue);

    final matched = filter.apply(allPieces);
    expect(matched.length, 1);
    expect(matched.first.id, 'kerala_palakka_mala');

    final sortedAsc = const JewelleryFilter(sort: JewellerySort.nameAsc).apply(allPieces);
    final sortedDesc = const JewelleryFilter(sort: JewellerySort.nameDesc).apply(allPieces);
    expect(sortedAsc.first.name, 'Andhra Nakshi Mango Haram');
    expect(sortedDesc.first.name, sortedAsc.last.name);

    final sortedRegion = const JewelleryFilter(sort: JewellerySort.regionAsc).apply(allPieces);
    expect(sortedRegion.first.region, 'Andhra Pradesh');
  });

  testWidgets('Explore filter sheet, sort menu, empty state, and Clear all work locally', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.text('26 pieces'), findsOneWidget);

    // Open Filter Sheet -> choose Kerala + Gold
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Kerala').last);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Kerala').last);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Gold').last);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Gold').last);
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filters (2)'), findsOneWidget);
    expect(find.text('2 pieces'), findsOneWidget);
    expect(find.text('Region: Kerala'), findsOneWidget);
    expect(find.text('Material: Gold'), findsOneWidget);

    // Trigger empty-result message
    await tester.enterText(find.byType(TextField), 'zzz_no_match');
    await tester.pumpAndSettle();
    expect(find.text('No matching jewellery found'), findsOneWidget);

    // Clear all restores all 26 pieces
    await tester.tap(find.text('Clear all filters'));
    await tester.pumpAndSettle();
    expect(find.text('26 pieces'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);

    // Sort Name A-Z
    await tester.tap(find.text('Sort: Featured'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name A–Z'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Name A–Z'), findsOneWidget);
  });
}
