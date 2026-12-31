import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../services/learning_service.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';

/// Full editorial detail screen reached via navigation from Explore or Home.
class JewelleryDetailScreen extends StatelessWidget {
  const JewelleryDetailScreen({
    super.key,
    required this.piece,
    required this.onDesignSimilar,
  });

  final JewelleryPiece piece;
  final VoidCallback onDesignSimilar;

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final craft = const LearningService().findCraftById(piece.craftId);
    final isBookmarked = provider.bookmarks.contains(piece.id);
    final isCompleted = craft != null && provider.completedModules.contains(craft.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(piece.category),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark piece',
            onPressed: () => provider.toggleBookmark(piece.id),
            icon: Icon(
              isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isBookmarked ? colors.secondary : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'piece-photo-${piece.id}',
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    JewelleryPhoto(piece: piece, fallbackIconSize: 42),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.48),
                          ],
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.xl,
                      bottom: AppSpacing.lg,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.goldLight.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          '${piece.region.toUpperCase()}  •  ${piece.era.toUpperCase()}',
                          style: const TextStyle(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            OrnivaPageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(piece.name, style: textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Chip(
                        avatar: Icon(Icons.location_on_outlined, size: 16, color: colors.primary),
                        label: Text(piece.region),
                      ),
                      Chip(
                        avatar: Icon(Icons.layers_outlined, size: 16, color: colors.secondary),
                        label: Text(piece.metalLabel),
                      ),
                      Chip(
                        avatar: Icon(Icons.diamond_outlined, size: 16, color: colors.primary),
                        label: Text(piece.gemstoneLabel),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const OrnivaSectionHeader(title: 'About This Piece'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(piece.description, style: textTheme.bodyLarge),
                  const SizedBox(height: AppSpacing.xl),
                  OrnivaInfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailFactRow(
                          icon: Icons.place_outlined,
                          label: 'Origin & Region',
                          value: '${piece.origin} (${piece.region})',
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DetailFactRow(
                          icon: Icons.layers_outlined,
                          label: 'Material Composition',
                          value: piece.material,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DetailFactRow(
                          icon: Icons.history_edu_outlined,
                          label: 'History',
                          value: piece.history,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DetailFactRow(
                          icon: Icons.auto_awesome_outlined,
                          label: 'Cultural Significance',
                          value: piece.culturalSignificance,
                        ),
                        const Divider(height: AppSpacing.xl),
                        _DetailFactRow(
                          icon: Icons.celebration_outlined,
                          label: 'Traditional Usage',
                          value: piece.traditionalUsage,
                        ),
                      ],
                    ),
                  ),
                  if (craft != null) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    OrnivaSectionHeader(
                      title: 'Craft Tradition: ${craft.name}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OrnivaInfoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(craft.summary, style: textTheme.bodyMedium),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Traditional Materials',
                            style: textTheme.titleSmall?.copyWith(color: colors.primary),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: craft.materials
                                .map((m) => Chip(label: Text(m)))
                                .toList(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Artisan Techniques',
                            style: textTheme.titleSmall?.copyWith(color: colors.primary),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final tech in craft.techniques)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: colors.secondary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(child: Text(tech, style: textTheme.bodyMedium)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    children: [
                      if (craft != null) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isCompleted
                                ? null
                                : () => provider.markModuleCompleted(craft.id),
                            icon: Icon(
                              isCompleted
                                  ? Icons.verified_rounded
                                  : Icons.school_outlined,
                              size: 18,
                            ),
                            label: Text(isCompleted ? 'Completed' : 'Mark learned'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onDesignSimilar();
                          },
                          icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                          label: const Text('Design similar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailFactRow extends StatelessWidget {
  const _DetailFactRow({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.secondary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: 3),
              Text(value, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
