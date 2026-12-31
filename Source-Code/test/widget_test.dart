import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ORNIVA app shell renders navigation', (tester) async {
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();

    expect(find.text('ORNIVA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Design'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('ORNIVA navigates between tabs', (tester) async {
    await tester.pumpWidget(const OrnivaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Learn Heritage'), findsOneWidget);

    await tester.tap(find.text('Design'));
    await tester.pumpAndSettle();
    expect(find.text('Design Studio'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Collection'), findsOneWidget);
  });
}
