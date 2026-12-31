import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/design_screen.dart';
import 'package:orniva/screens/my_designs_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('My Designs screen allows duplicate, reopen/edit, and confirmed delete', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();
    await provider.addDesign(
      JewelleryDesign(
        id: 'ui_1',
        name: 'Emerald Temple Haar',
        pieceType: 'Necklace',
        craftStyle: 'Temple',
        metalId: 'gold_22k',
        gemstoneId: 'emerald',
        beadId: 'pearl',
        pendant: 'Lotus Drop',
        pattern: 'Engraved',
        decorations: const ['Sparkles'],
        motif: 'Lotus',
        notes: 'Festive piece',
        createdAt: DateTime(2026, 12, 31),
      ),
    );

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: ListenableBuilder(
          listenable: provider,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            home: const MyDesignsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Designs (1)'), findsOneWidget);
    expect(find.text('Emerald Temple Haar'), findsOneWidget);

    // Duplicate
    await tester.tap(find.byTooltip('Duplicate design'));
    await tester.pumpAndSettle();
    expect(find.text('My Designs (2)'), findsOneWidget);
    expect(find.text('Emerald Temple Haar (Copy)'), findsOneWidget);

    // Reopen / Edit
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.byType(DesignScreen), findsOneWidget);
    expect(find.text('Edit Design'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Confirmed delete
    await tester.tap(find.byTooltip('Delete design').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete design?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('My Designs (1)'), findsOneWidget);
  });
}
