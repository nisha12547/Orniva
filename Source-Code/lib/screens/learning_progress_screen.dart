import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../models/quiz_question.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'jewellery_detail_screen.dart';
import 'learning_activities_screen.dart';
import 'quiz_session_screen.dart';

/// Live offline dashboard showing completed activities, quiz scores,
/// saved jewellery, recently viewed items, and learning statistics.
class LearningProgressScreen extends StatelessWidget {
  const LearningProgressScreen({
    super.key,
    this.onOpenExplore,
    this.onOpenDesign,
    this.onOpenSaved,
  });

  final VoidCallback? onOpenExplore;
  final VoidCallback? onOpenDesign;
  final VoidCallback? onOpenSaved;

  void _openPiece(BuildContext context, OrnivaProvider provider, JewelleryPiece piece) {
    provider.markPieceViewed(piece.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JewelleryDetailScreen(
          piece: piece,
          onDesignSimilar: onOpenDesign ?? () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final stats = provider.learningStats;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppSpacing.isWide(context);

    final savedPieces = provider.bookmarks
        .map(provider.findPieceById)
        .whereType<JewelleryPiece>()
        .toList();
    final recentPieces = provider.recentlyViewedPieces;
    final recentQuizAttempts = provider.quizResults.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Progress'),
        actions: [
          IconButton(
            tooltip: 'Open quizzes',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LearningActivitiesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.quiz_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Overall progress hero card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.maroonDeep,
                      AppColors.maroon,
                      AppColors.goldDeep,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.14),
                            border: Border.all(
                              color: AppColors.goldLight.withValues(alpha: 0.7),
                            ),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.goldSoft,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CURRENT RANK',
                                style: TextStyle(
                                  color: AppColors.goldSoft,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                ),
                              ),
                              Text(
                                stats.rankTitle,
                                style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${stats.overallPercent}%',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.goldLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: stats.overallProgress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        color: AppColors.goldLight,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${stats.completedMilestones} of ${stats.totalMilestones} heritage milestones completed  •  Stored offline',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.creamBackground.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 2. Learning Statistics Grid
              const OrnivaSectionHeader(title: 'Learning Statistics'),
              const SizedBox(height: AppSpacing.md),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isWide ? 4 : 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: isWide ? 1.35 : 1.45,
                children: [
                  _StatCard(
                    icon: Icons.school_outlined,
                    color: colors.primary,
                    value: '${stats.completedCrafts}/${stats.totalCrafts}',
                    label: 'Crafts learned',
                  ),
                  _StatCard(
                    icon: Icons.quiz_outlined,
                    color: colors.secondary,
                    value: '${stats.completedQuizModes}/${stats.totalQuizModes}',
                    label: 'Quizzes done',
                  ),
                  _StatCard(
                    icon: Icons.percent_rounded,
                    color: const Color(0xFF1E7B4F),
                    value: '${stats.totalAccuracyPercent}%',
                    label: 'Quiz accuracy',
                  ),
                  _StatCard(
                    icon: Icons.bookmark_outline_rounded,
                    color: colors.primary,
                    value: '${stats.savedJewelleryCount}',
                    label: 'Saved items',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 3. Quiz Scores Breakdown
              OrnivaSectionHeader(
                title: 'Quiz Scores',
                actionLabel: 'Take quiz',
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningActivitiesScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              OrnivaInfoCard(
                child: Column(
                  children: [
                    for (var i = 0; i < QuizMode.values.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.xl),
                      Builder(
                        builder: (context) {
                          final mode = QuizMode.values[i];
                          final questions = provider.questionsForMode(mode);
                          final best = provider.quizScores[mode.id];
                          final ratio = (best == null || questions.isEmpty)
                              ? 0.0
                              : (best / questions.length).clamp(0.0, 1.0);
                          return InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(mode.title, style: textTheme.titleSmall?.copyWith(color: colors.onSurface)),
                                    ),
                                    Text(
                                      best != null ? 'Best: $best/${questions.length}' : 'Not started',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: best != null ? colors.secondary : colors.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 6,
                                    color: colors.secondary,
                                    backgroundColor: colors.outlineVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 4. Completed Craft Activities
              const OrnivaSectionHeader(title: 'Craft Modules'),
              const SizedBox(height: AppSpacing.sm),
              OrnivaInfoCard(
                child: Column(
                  children: [
                    for (var i = 0; i < provider.crafts.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.lg),
                      Builder(
                        builder: (context) {
                          final craft = provider.crafts[i];
                          final done = provider.completedModules.contains(craft.id);
                          return Row(
                            children: [
                              Icon(
                                done
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: done ? const Color(0xFF1E7B4F) : colors.onSurfaceVariant,
                                size: 22,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(craft.name, style: textTheme.titleSmall?.copyWith(color: colors.onSurface)),
                                    Text('${craft.origin} • ${craft.era}', style: textTheme.bodySmall),
                                  ],
                                ),
                              ),
                              if (!done)
                                TextButton(
                                  onPressed: () => provider.markModuleCompleted(craft.id),
                                  child: const Text('Complete'),
                                )
                              else
                                Text(
                                  'Done',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFF1E7B4F),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 5. Saved Jewellery
              OrnivaSectionHeader(
                title: 'Saved Jewellery (${savedPieces.length})',
                actionLabel: onOpenSaved == null ? null : 'View all',
                onAction: onOpenSaved,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (savedPieces.isEmpty)
                OrnivaInfoCard(
                  onTap: onOpenExplore,
                  child: Text(
                    'No jewellery saved yet. Bookmark pieces in Explore to track favourites here.',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              else
                SizedBox(
                  height: 146,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: savedPieces.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final piece = savedPieces[index];
                      return _MiniPieceCard(
                        piece: piece,
                        onTap: () => _openPiece(context, provider, piece),
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.xxl),

              // 6. Recently Viewed Items
              OrnivaSectionHeader(
                title: 'Recently Viewed (${recentPieces.length})',
                actionLabel: recentPieces.isEmpty ? null : 'Clear',
                onAction: recentPieces.isEmpty ? null : provider.clearRecentlyViewed,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (recentPieces.isEmpty)
                OrnivaInfoCard(
                  onTap: onOpenExplore,
                  child: Text(
                    'Items you open in Home or Explore will appear here automatically.',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              else
                Column(
                  children: recentPieces.map((piece) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: OrnivaInfoCard(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        onTap: () => _openPiece(context, provider, piece),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: JewelleryPhoto(piece: piece, fallbackIconSize: 20),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    piece.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall?.copyWith(color: colors.onSurface),
                                  ),
                                  Text(
                                    '${piece.region} • ${piece.category}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

              if (recentQuizAttempts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                OrnivaSectionHeader(
                  title: 'Recent Quiz Attempts (${stats.totalQuizAttempts})',
                ),
                const SizedBox(height: AppSpacing.sm),
                OrnivaInfoCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < recentQuizAttempts.length; i++) ...[
                        if (i > 0) const Divider(height: AppSpacing.lg),
                        Builder(
                          builder: (context) {
                            final record = recentQuizAttempts[i];
                            final title = QuizMode.values
                                .where((m) => m.id == record.mode)
                                .map((m) => m.title)
                                .firstOrNull ??
                                record.mode;
                            return Row(
                              children: [
                                Icon(Icons.history_rounded, color: colors.secondary, size: 18),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(title, style: textTheme.titleSmall?.copyWith(color: colors.onSurface)),
                                      Text(AppFormatters.shortDate(record.completedAt), style: textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${record.score}/${record.total}',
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return OrnivaInfoCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniPieceCard extends StatelessWidget {
  const _MiniPieceCard({required this.piece, required this.onTap});

  final JewelleryPiece piece;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 88,
                width: double.infinity,
                child: JewelleryPhoto(piece: piece, fallbackIconSize: 22),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        piece.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
