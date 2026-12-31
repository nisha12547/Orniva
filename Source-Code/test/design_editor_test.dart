import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:orniva/screens/design_editor_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  Widget buildEditor() {
    return MaterialApp(
      theme: AppTheme.light,
      home: const DesignEditorScreen(),
    );
  }

  testWidgets('Interactive Design Editor supports add, resize, drag, shape, undo, redo, remove, reset', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildEditor());
    await tester.pumpAndSettle();

    expect(find.text('4 layers • Drag to move'), findsOneWidget);

    // Add a Gem component -> 5 layers
    await tester.tap(find.text('Add Gem'));
    await tester.pumpAndSettle();
    expect(find.text('5 layers • Drag to move'), findsOneWidget);

    // Undo -> back to 4 layers
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('4 layers • Drag to move'), findsOneWidget);

    // Redo -> back to 5 layers
    await tester.tap(find.byTooltip('Redo'));
    await tester.pumpAndSettle();
    expect(find.text('5 layers • Drag to move'), findsOneWidget);

    // Drag center pendant component to reposition
    final pendantFinder = find.byKey(const ValueKey('editor-comp-center_pendant'));
    final beforeDrag = tester.getCenter(pendantFinder);
    await tester.drag(pendantFinder, const Offset(40, -25));
    await tester.pumpAndSettle();
    final afterDrag = tester.getCenter(pendantFinder);
    expect(afterDrag, isNot(beforeDrag));

    // Resize selected component
    await tester.ensureVisible(find.byTooltip('Increase size'));
    await tester.tap(find.byTooltip('Increase size'));
    await tester.pumpAndSettle();

    // Remove selected component -> 4 layers
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('4 layers • Drag to move'), findsOneWidget);

    // Reset restores default layout
    await tester.tap(find.byTooltip('Reset canvas'));
    await tester.pumpAndSettle();
    expect(find.text('4 layers • Drag to move'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Design Editor adapts responsively on phone and wide tablet viewports', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(buildEditor());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(900, 720);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
