import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/database/local_database.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/profile_screen.dart';
import 'package:orniva/services/design_service.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('ProfileScreen edits details, persists prefs, toggles notifications, shows privacy, and resets', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final provider = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs)),
    );
    await provider.initialize();

    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: ListenableBuilder(
          listenable: provider,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.buildLight(
              useClassicSerif: provider.userPreferences.useClassicSerif,
            ),
            darkTheme: AppTheme.buildDark(
              useClassicSerif: provider.userPreferences.useClassicSerif,
            ),
            themeMode: provider.themeMode,
            home: ProfileScreen(
              imagePickerOverride: (_) async => '/mock/device/avatar.jpg',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Edit user details
    await tester.tap(find.byTooltip('Edit profile details'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Display name'),
      'Aaravi Deshmukh',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Aaravi Deshmukh'), findsOneWidget);

    // Pick profile photo -> persists path immediately
    await tester.tap(find.byIcon(Icons.camera_alt_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from Gallery'));
    await tester.pumpAndSettle();
    expect(provider.userPreferences.profileImagePath, '/mock/device/avatar.jpg');

    // Toggle classic serif font off & toggle quiz reminder on
    await tester.ensureVisible(find.text('Classic heritage serif headings'));
    await tester.tap(find.text('Classic heritage serif headings'));
    await tester.pumpAndSettle();
    expect(provider.userPreferences.useClassicSerif, isFalse);

    await tester.ensureVisible(find.text('Quiz practice reminders'));
    await tester.tap(find.text('Quiz practice reminders'));
    await tester.pumpAndSettle();
    expect(provider.userPreferences.notifyQuizReminder, isTrue);

    // Verify SharedPreferences persistence across simulated restart
    final reloaded = OrnivaProvider(
      designService: DesignService(LocalDatabase(prefs: prefs)),
    );
    await reloaded.initialize();
    expect(reloaded.userPreferences.displayName, 'Aaravi Deshmukh');
    expect(reloaded.userPreferences.profileImagePath, '/mock/device/avatar.jpg');
    expect(reloaded.userPreferences.useClassicSerif, isFalse);
    expect(reloaded.userPreferences.notifyQuizReminder, isTrue);

    // Privacy Information dialog
    await tester.ensureVisible(find.text('Privacy Information'));
    await tester.tap(find.text('Privacy Information'));
    await tester.pumpAndSettle();
    expect(find.textContaining('100% offline-first'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Reset Preferences restores defaults
    await tester.ensureVisible(find.text('Reset Preferences'));
    await tester.tap(find.text('Reset Preferences'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(find.text('ORNIVA Artisan'), findsOneWidget);
    expect(provider.userPreferences.useClassicSerif, isTrue);
    expect(provider.userPreferences.profileImagePath, isNull);
  });
}
