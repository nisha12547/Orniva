import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/jewellery_detail_screen.dart';
import 'package:orniva/screens/saved_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('SavedScreen allows revisiting, removing with Undo, and clearing favourites', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();
    await provider.toggleBookmark('jaipur_kundan_haar');
    await provider.toggleBookmark('kerala_palakka_mala');

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: ListenableBuilder(
          listenable: provider,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            home: SavedScreen(
              onExplore: () {},
              onOpenDesign: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved (2)'), findsOneWidget);
    expect(find.text('2 favourites saved offline'), findsOneWidget);
    expect(find.text('Jaipur Kundan Bridal Haar'), findsOneWidget);
    expect(find.text('Malabar Palakka Mala'), findsOneWidget);

    // Revisit item detail screen
    await tester.tap(find.text('Jaipur Kundan Bridal Haar'));
    await tester.pumpAndSettle();
    expect(find.byType(JewelleryDetailScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Remove with Undo restores the favourite
    await tester.tap(find.byTooltip('Remove from saved').first);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Saved (2)'), findsOneWidget);

    // Clear all confirmation
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('No saved jewellery yet'), findsOneWidget);
  });
}
