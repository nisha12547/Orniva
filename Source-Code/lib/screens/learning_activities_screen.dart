import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/quiz_question.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'quiz_session_screen.dart';

/// Hub hosting all 3 interactive offline jewellery learning activities.
class LearningActivitiesScreen extends StatelessWidget {
  const LearningActivitiesScreen({super.key});

  IconData _iconForMode(QuizMode mode) {
    return switch (mode) {
      QuizMode.mcq => Icons.quiz_outlined,
      QuizMode.identify => Icons.image_search_outlined,
      QuizMode.regional => Icons.public_outlined,
    };
  }

  Color _accentForMode(QuizMode mode) {
    return switch (mode) {
      QuizMode.mcq => AppColors.maroon,
      QuizMode.identify => AppColors.gold,
      QuizMode.regional => const Color(0xFF1E7B4F),
    };
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final recentResults = provider.quizResults.take(5).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Activities')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OrnivaSectionHeader(title: 'Interactive Quizzes'),
              const SizedBox(height: AppSpacing.md),
              for (final mode in QuizMode.values) ...[
                Builder(
                  builder: (context) {
                    final questions = provider.questionsForMode(mode);
                    final best = provider.quizScores[mode.id];
                    final accent = _accentForMode(mode);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: OrnivaInfoCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => QuizSessionScreen(
                                mode: mode,
                                questions: questions,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(_iconForMode(mode), color: accent, size: 26),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(mode.title, style: textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(mode.subtitle, style: textTheme.bodySmall),
                                  const SizedBox(height: 6),
                                  Text(
                                    best != null
                                        ? '${questions.length} questions  •  Best: $best/${questions.length}'
                                        : '${questions.length} questions  •  Not attempted yet',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.play_arrow_rounded, color: colors.primary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
              if (recentResults.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const OrnivaSectionHeader(title: 'Recent Scores (Saved Locally)'),
                const SizedBox(height: AppSpacing.sm),
                OrnivaInfoCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < recentResults.length; i++) ...[
                        if (i > 0) const Divider(height: AppSpacing.lg),
                        Builder(
                          builder: (context) {
                            final r = recentResults[i];
                            final modeTitle = QuizMode.values
                                .where((m) => m.id == r.mode)
                                .map((m) => m.title)
                                .firstOrNull ??
                                r.mode;
                            return Row(
                              children: [
                                Icon(Icons.emoji_events_outlined, color: colors.secondary, size: 20),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(modeTitle, style: textTheme.titleSmall?.copyWith(color: colors.onSurface)),
                                      Text(AppFormatters.shortDate(r.completedAt), style: textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${r.score}/${r.total}',
                                  style: textTheme.titleMedium?.copyWith(color: colors.primary),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
