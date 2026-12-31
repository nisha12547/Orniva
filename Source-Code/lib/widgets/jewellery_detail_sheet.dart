import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';

/// Opens a polished modal bottom sheet for inspecting a jewellery piece.
Future<void> showJewelleryDetailSheet({
  required BuildContext context,
  required JewelleryPiece piece,
  required VoidCallback onExplore,
  required VoidCallback onDesignSimilar,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return _JewelleryDetailContent(
        piece: piece,
        onExplore: () {
          Navigator.of(sheetContext).pop();
          onExplore();
        },
        onDesignSimilar: () {
          Navigator.of(sheetContext).pop();
          onDesignSimilar();
        },
      );
    },
  );
}

class _JewelleryDetailContent extends StatelessWidget {
  const _JewelleryDetailContent({
    required this.piece,
    required this.onExplore,
    required this.onDesignSimilar,
  });

  final JewelleryPiece piece;
  final VoidCallback onExplore;
  final VoidCallback onDesignSimilar;

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isBookmarked = provider.bookmarks.contains(piece.id);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 152,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                gradient: LinearGradient(
                  colors: [
                    piece.accentColor,
                    Color.lerp(piece.accentColor, AppColors.maroonDeep, 0.45)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(
                          color: AppColors.goldLight.withValues(alpha: 0.7),
                          width: 1.8,
                        ),
                      ),
                      child: Icon(piece.icon, color: AppColors.goldSoft, size: 36),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.md,
                    right: AppSpacing.md,
                    child: IconButton.filledTonal(
                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark piece',
                      onPressed: () => provider.toggleBookmark(piece.id),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.35),
                        foregroundColor: isBookmarked ? AppColors.goldLight : Colors.white,
                      ),
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        piece.category.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.goldSoft,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(piece.name, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${piece.region}  •  ${piece.era}',
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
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
            const SizedBox(height: AppSpacing.lg),
            Text(piece.description, style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onExplore,
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: const Text('Explore craft'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onDesignSimilar,
                    icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                    label: const Text('Design similar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
