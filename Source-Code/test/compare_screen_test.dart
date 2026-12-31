import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/compare_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('CompareScreen compares origin, materials, design, history, cultural significance', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();

    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const CompareScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Compare Jewellery'), findsOneWidget);
    expect(find.text('Origin & Region'), findsOneWidget);
    expect(find.text('Materials'), findsOneWidget);
    expect(find.text('Design'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Cultural Significance'), findsOneWidget);
    expect(find.text('Traditional Uses'), findsOneWidget);

    // Swap A and B
    await tester.tap(find.byTooltip('Swap items'));
    await tester.pumpAndSettle();
    expect(find.text('A • Thanjavur Lakshmi Haram'), findsWidgets);

    // Pick a different item via searchable modal picker
    await tester.tap(find.text('Change').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tarakasi');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuttack Tarakasi Choker'));
    await tester.pumpAndSettle();

    expect(find.text('Cuttack Tarakasi Choker'), findsOneWidget);
    expect(find.text('B • Cuttack Tarakasi Choker'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CompareScreen renders cleanly without overflow on narrow Android phone', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const CompareScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
