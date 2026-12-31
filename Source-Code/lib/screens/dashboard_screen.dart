import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onExploreLearn,
    required this.onOpenDesign,
  });

  final VoidCallback onExploreLearn;
  final VoidCallback onOpenDesign;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = OrnivaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = AppSpacing.isWide(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: colors.secondary.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(Icons.diamond_outlined, color: colors.primary, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: textTheme.headlineMedium?.copyWith(letterSpacing: 2.0),
                        ),
                        Text(
                          AppConstants.appTagline,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
                    onPressed: () => provider.setThemeMode(
                      isDark ? ThemeMode.light : ThemeMode.dark,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.onSecondaryContainer,
                    ),
                    icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldLight.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              border: Border.all(
                                color: AppColors.goldLight.withValues(alpha: 0.55),
                              ),
                            ),
                            child: const Text(
                              'HERITAGE & CRAFT',
                              style: TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Text(
                              'Learn traditional jewellery and craft your own designs',
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Offline-first studio for Kundan, Temple, Meenakari & Tarakasi artistry.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.creamBackground.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton.icon(
                                onPressed: onExploreLearn,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.creamBackground,
                                  foregroundColor: AppColors.maroonDeep,
                                ),
                                icon: const Icon(Icons.menu_book, size: 18),
                                label: const Text('Start learning'),
                              ),
                              OutlinedButton.icon(
                                onPressed: onOpenDesign,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.goldSoft,
                                  side: BorderSide(
                                    color: AppColors.goldLight.withValues(alpha: 0.75),
                                  ),
                                ),
                                icon: const Icon(Icons.auto_awesome, size: 18),
                                label: const Text('Open studio'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      right: -24,
                      top: -24,
                      child: IgnorePointer(
                        child: CustomPaint(
                          size: Size(160, 160),
                          painter: _JewelleryOrnamentPainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const OrnivaSectionHeader(title: 'Overview'),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 520 ? 4 : 2;
                  final spacing = AppSpacing.md;
                  final tileWidth =
                      (constraints.maxWidth - spacing * (crossAxisCount - 1)) / crossAxisCount;
                  final stats = [
                    (
                      icon: Icons.menu_book_outlined,
                      color: colors.primary,
                      value: AppFormatters.pluralize(provider.crafts.length, 'Craft'),
                      label: 'Heritage modules',
                      onTap: onExploreLearn,
                    ),
                    (
                      icon: Icons.verified_outlined,
                      color: colors.secondary,
                      value: '${provider.completedModules.length}/${provider.crafts.length}',
                      label: 'Completed',
                      onTap: onExploreLearn,
                    ),
                    (
                      icon: Icons.auto_awesome_outlined,
                      color: colors.primary,
                      value: AppFormatters.pluralize(provider.designs.length, 'Design'),
                      label: 'Saved offline',
                      onTap: onOpenDesign,
                    ),
                    (
                      icon: Icons.bookmark_outline,
                      color: colors.secondary,
                      value: '${provider.bookmarks.length}',
                      label: 'Bookmarked',
                      onTap: onExploreLearn,
                    ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: stats
                        .map(
                          (item) => SizedBox(
                            width: tileWidth,
                            child: OrnivaInfoCard(
                              onTap: item.onTap,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(item.icon, color: item.color, size: 22),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    item.value,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(item.label, style: textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              OrnivaSectionHeader(
                title: 'Heritage Traditions',
                actionLabel: 'Explore all',
                onAction: onExploreLearn,
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.crafts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 2 : 1,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  mainAxisExtent: 92,
                ),
                itemBuilder: (context, index) {
                  final craft = provider.crafts[index];
                  return OrnivaInfoCard(
                    onTap: onExploreLearn,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Icon(
                            Icons.workspace_premium_outlined,
                            color: colors.onSecondaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                craft.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${craft.origin} • ${craft.era}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JewelleryOrnamentPainter extends CustomPainter {
  const _JewelleryOrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(center, 66, ringPaint);
    canvas.drawCircle(center, 46, ringPaint);

    final diamond = Path()
      ..moveTo(center.dx, center.dy - 58)
      ..lineTo(center.dx + 58, center.dy)
      ..lineTo(center.dx, center.dy + 58)
      ..lineTo(center.dx - 58, center.dy)
      ..close();
    canvas.drawPath(diamond, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
