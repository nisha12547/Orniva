import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_logo.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'learning_activities_screen.dart';
import 'learning_progress_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final bestScoreTotal = provider.quizScores.values.fold<int>(0, (sum, s) => sum + s);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OrnivaInfoCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Row(
                  children: [
                    OrnivaLogo(
                      size: 62,
                      onDark: Theme.of(context).brightness == Brightness.dark,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ORNIVA Artisan',
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Offline Heritage Learner & Designer',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              OrnivaSectionHeader(
                title: 'Learning Progress',
                actionLabel: 'View dashboard',
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningProgressScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningProgressScreen(),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            provider.learningStats.rankTitle,
                            style: textTheme.titleSmall?.copyWith(color: colors.secondary),
                          ),
                        ),
                        Text(
                          '${provider.learningStats.overallPercent}% complete',
                          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: provider.learningStats.overallProgress,
                        minHeight: 7,
                        color: colors.secondary,
                        backgroundColor: colors.outlineVariant,
                      ),
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.verified_outlined,
                      label: 'Crafts completed',
                      value: '${provider.completedModules.length} / ${provider.crafts.length}',
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Saved designs',
                      value: AppFormatters.pluralize(provider.designs.length, 'Design'),
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.bookmark_outline,
                      label: 'Bookmarked crafts',
                      value: '${provider.bookmarks.length}',
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.workspace_premium_outlined,
                      label: 'Best quiz points',
                      value: '$bestScoreTotal',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningActivitiesScreen(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Icon(Icons.quiz_outlined, color: colors.secondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Learning Activities', style: textTheme.titleMedium),
                          Text(
                            'Multiple-choice, Identify the Jewellery & Regional quizzes',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const OrnivaSectionHeader(title: 'Appearance'),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme mode',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined, size: 18),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined, size: 18),
                            label: Text('Auto'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined, size: 18),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {provider.themeMode},
                        onSelectionChanged: (selection) {
                          provider.setThemeMode(selection.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              OrnivaInfoCard(
                child: Row(
                  children: [
                    Icon(Icons.offline_pin_outlined, color: colors.secondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppConstants.appName} v${AppConstants.appVersion}',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            '100% offline • Stored locally on this device',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Breathing room for floating center bottom nav button
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: textTheme.bodyLarge)),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(color: colors.primary),
        ),
      ],
    );
  }
}
