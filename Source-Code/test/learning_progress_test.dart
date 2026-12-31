import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/learning_progress_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('LearningProgressScreen updates statistics automatically as user learns', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();

    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: ListenableBuilder(
          listenable: provider,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            home: const LearningProgressScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initial state: 0% complete
    expect(find.text('0%'), findsWidgets);
    expect(find.text('Rising Apprentice'), findsOneWidget);
    expect(find.text('0/4'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);

    // Complete 1 craft directly from the dashboard
    await tester.ensureVisible(find.text('Complete').first);
    await tester.tap(find.text('Complete').first);
    await tester.pumpAndSettle();

    expect(find.text('1/4'), findsOneWidget);

    // Save jewellery, record recently viewed, and finish a quiz -> stats update automatically
    await provider.toggleBookmark('jaipur_kundan_haar');
    await provider.markPieceViewed('kerala_palakka_mala');
    await provider.recordQuizScore(QuizMode.mcq.id, 4, total: 5);
    await tester.pumpAndSettle();

    expect(find.text('Saved Jewellery (1)'), findsOneWidget);
    expect(find.text('Recently Viewed (1)'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget); // 4/5 quiz accuracy
    expect(find.text('Best: 4/5'), findsOneWidget);
    expect(find.text('29%'), findsOneWidget); // 2 of 7 milestones completed
    expect(find.text('Craft Explorer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
