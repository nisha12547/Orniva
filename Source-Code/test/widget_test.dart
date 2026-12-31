import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/widgets/orniva_bottom_nav.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ORNIVA renders 5-section bottom navigation bar', (tester) async {
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();

    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('ORNIVA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Design Studio'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('ORNIVA navigates smoothly across all 5 tabs', (tester) async {
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Heritage'), findsOneWidget);

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();
    expect(find.text('Create custom jewellery concepts'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Collection'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('ORNIVA Artisan'), findsOneWidget);
  });

  testWidgets('Theme toggle switches light and dark themes', (tester) async {
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();

    final toggleButton = find.byIcon(Icons.dark_mode_outlined);
    expect(toggleButton, findsOneWidget);

    await tester.tap(toggleButton);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('Bottom navigation remains responsive on phone and wide Android screens', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Narrow Android phone viewport
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);

    // Wide Android tablet/foldable viewport
    tester.view.physicalSize = const Size(840, 900);
    await tester.pumpAndSettle();
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
