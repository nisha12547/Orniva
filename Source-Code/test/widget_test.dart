import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/screens/onboarding_screen.dart';
import 'package:orniva/screens/splash_screen.dart';
import 'package:orniva/widgets/orniva_bottom_nav.dart';
import 'package:orniva/widgets/orniva_logo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });
  });

  testWidgets('Splash screen displays logo and transitions to onboarding on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const OrnivaApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OrnivaLogo), findsOneWidget);
    expect(find.text('ORNIVA'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Traditional Jewellery Exploration'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(OrnivaBottomNav), findsOneWidget);
  });

  testWidgets('Onboarding Next, Back, and Get started navigate all 3 screens', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const OrnivaApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    // Screen 1: Exploration
    expect(find.text('Traditional Jewellery Exploration'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Move to Screen 2: Learning
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Jewellery Learning Modules'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Move to Screen 3: Personal Designing
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Jewellery Designing'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(tester.takeException(), isNull);

    // Complete onboarding -> main 5-tab ORNIVA shell
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ORNIVA renders 5-section bottom navigation bar', (tester) async {
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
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
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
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
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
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

    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(840, 900);
    await tester.pumpAndSettle();
    expect(find.byType(OrnivaBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
