import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/screens/category_collection_screen.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  test('All 8 required jewellery categories contain local collections', () {
    const service = LearningService();
    final categories = service.getJewelleryCategories();

    final expectedNames = {
      'Necklaces',
      'Earrings',
      'Bangles',
      'Rings',
      'Anklets',
      'Waist Belts',
      'Head Ornaments',
      'Bridal Jewellery',
    };

    expect(categories.length, 8);
    expect(categories.map((c) => c.name).toSet(), expectedNames);

    for (final category in categories) {
      final items = service.getPiecesByCategoryId(category.id);
      expect(
        items.length,
        greaterThanOrEqualTo(2),
        reason: 'Category ${category.name} should have at least 2 local pieces',
      );
    }
  });

  testWidgets('Tapping a category opens its relevant collection and detail view', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Waist Belts'));
    await tester.tap(find.text('Waist Belts'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryCollectionScreen), findsOneWidget);
    expect(find.text('Thanjavur Temple Oddiyanam'), findsOneWidget);
    expect(find.text('Bridal Kundan Kamarbandh'), findsOneWidget);

    await tester.tap(find.text('Thanjavur Temple Oddiyanam'));
    await tester.pumpAndSettle();

    expect(find.byType(JewelleryDetailScreen), findsOneWidget);
    expect(find.text('About This Piece'), findsOneWidget);
  });
}
