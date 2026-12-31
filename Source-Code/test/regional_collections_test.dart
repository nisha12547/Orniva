import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/screens/regional_collection_screen.dart';
import 'package:orniva/services/learning_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  test('All required Indian regional collections exist with >= 2 genuine examples each', () {
    const service = LearningService();
    final regions = service.getRegionalCollections();
    final regionNames = regions.map((r) => r.region).toSet();

    expect(
      regionNames,
      containsAll({
        'Tamil Nadu',
        'Kerala',
        'Karnataka',
        'Andhra Pradesh',
        'Rajasthan',
        'Gujarat',
        'Odisha',
        'West Bengal',
      }),
    );

    for (final region in regions) {
      final items = service.getPiecesByRegion(region.region);
      expect(
        items.length,
        greaterThanOrEqualTo(2),
        reason: 'Region ${region.region} should contain at least 2 traditional pieces',
      );
    }
  });

  testWidgets('Tapping Kerala opens its dedicated RegionalCollectionScreen', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Kerala'));
    await tester.tap(find.text('Kerala'));
    await tester.pumpAndSettle();

    expect(find.byType(RegionalCollectionScreen), findsOneWidget);
    expect(find.text('Kerala Heritage'), findsOneWidget);
    expect(find.text('Malabar Palakka Mala'), findsOneWidget);
    expect(find.text('Kerala Kasumala Coin Necklace'), findsOneWidget);
  });
}
