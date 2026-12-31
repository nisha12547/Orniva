import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/models/quiz_question.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/screens/learning_activities_screen.dart';
import 'package:orniva/screens/quiz_session_screen.dart';
import 'package:orniva/theme/app_theme.dart';

void main() {
  testWidgets('Learning Activities Hub launches quiz with immediate feedback and saves final score', (tester) async {
    tester.view.physicalSize = const Size(420, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: ListenableBuilder(
          listenable: provider,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light,
            home: const LearningActivitiesScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Heritage Quiz'), findsOneWidget);
    expect(find.text('Identify the Jewellery'), findsOneWidget);
    expect(find.text('Regional Traditions'), findsOneWidget);

    await tester.tap(find.text('Heritage Quiz'));
    await tester.pumpAndSettle();

    // Wrong answer immediately reveals correct answer & explanation
    await tester.tap(find.text('Resin'));
    await tester.pumpAndSettle();
    expect(find.text('Correct answer: Natural Lac'), findsOneWidget);
    expect(find.textContaining('Paadh fills hollow Kundan frames'), findsOneWidget);

    // Answer remaining questions
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bharatanatyam'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fused mineral enamel glass'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fine wire work'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sixteen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Final Score'));
    await tester.pumpAndSettle();

    expect(find.text('Final Score: 4 / 5'), findsOneWidget);
    expect(provider.quizScores[QuizMode.mcq.id], 4);
    expect(find.text('Master Artisan'), findsOneWidget);
  });

  testWidgets('Identify the Jewellery renders photograph and options', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = OrnivaProvider();
    await provider.initialize();

    await tester.pumpWidget(
      OrnivaScope(
        provider: provider,
        child: MaterialApp(
          theme: AppTheme.light,
          home: QuizSessionScreen(
            mode: QuizMode.identify,
            questions: provider.questionsForMode(QuizMode.identify),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Jaipur Kundan Bridal Haar'), findsOneWidget);
  });
}
