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
import 'compare_screen.dart';

/// Detailed jewellery information screen with large zoomable photograph,
/// full heritage metadata, and persistent offline Save option.
class JewelleryDetailScreen extends StatelessWidget {
  const JewelleryDetailScreen({
    super.key,
    required this.piece,
    required this.onDesignSimilar,
  });

  final JewelleryPiece piece;
  final VoidCallback onDesignSimilar;

  void _openPhotoViewer(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: JewelleryPhoto(
                    piece: piece,
                    fit: BoxFit.contain,
                    fallbackIconSize: 64,
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: IconButton.filledTonal(
                      tooltip: 'Close viewer',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      'Pinch or scroll to zoom  •  ${piece.name}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleSave(BuildContext context, OrnivaProvider provider) async {
    final wasSaved = provider.bookmarks.contains(piece.id);
    await provider.toggleBookmark(piece.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasSaved
                ? '${piece.name} removed from Saved Collection'
                : '${piece.name} saved to your collection',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.toggleBookmark(piece.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final craft = const LearningService().findCraftById(piece.craftId);
    final isSaved = provider.bookmarks.contains(piece.id);
    final isCompleted = craft != null && provider.completedModules.contains(craft.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            title: Text(piece.category),
            actions: [
              IconButton(
                tooltip: 'Compare with another piece',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CompareScreen(
                        initialFirstPieceId: piece.id,
                        onOpenDesign: onDesignSimilar,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.compare_arrows_rounded),
              ),
              IconButton(
                tooltip: isSaved ? 'Remove from saved' : 'Save piece',
                onPressed: () => _toggleSave(context, provider),
                icon: Icon(
                  isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isSaved ? colors.secondary : null,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: () => _openPhotoViewer(context),
                child: Hero(
                  tag: 'piece-photo-${piece.id}',
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      JewelleryPhoto(piece: piece, fallbackIconSize: 50),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.62),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        right: AppSpacing.lg,
                        bottom: AppSpacing.lg,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.zoom_in_rounded, size: 15, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'Tap to zoom',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.xl,
                        bottom: AppSpacing.lg,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.goldLight.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            '${piece.region.toUpperCase()}  •  ${piece.era.toUpperCase()}',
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
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, 110),
              child: OrnivaPageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(piece.name, style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Origin: ${piece.origin}',
                      style: textTheme.titleSmall?.copyWith(color: colors.secondary),
                    ),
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
                    const OrnivaSectionHeader(title: 'Overview'),
                    const SizedBox(height: AppSpacing.sm),
                    Text(piece.description, style: textTheme.bodyLarge),
                    const SizedBox(height: AppSpacing.xl),
                    OrnivaInfoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailFactRow(
                            icon: Icons.place_outlined,
                            label: 'Origin',
                            value: '${piece.origin} (${piece.region})',
                          ),
                          const Divider(height: AppSpacing.xl),
                          _DetailFactRow(
                            icon: Icons.history_edu_outlined,
                            label: 'Historical Background',
                            value: piece.history,
                          ),
                          const Divider(height: AppSpacing.xl),
                          _DetailFactRow(
                            icon: Icons.layers_outlined,
                            label: 'Materials',
                            value: piece.material,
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
                            label: 'Traditional Uses',
                            value: piece.traditionalUsage,
                          ),
                        ],
                      ),
                    ),
                    if (craft != null) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      OrnivaSectionHeader(
                        title: 'Craft Tradition: ${craft.name}',
                        actionLabel: isCompleted ? 'Learned' : 'Mark learned',
                        onAction: isCompleted
                            ? null
                            : () => provider.markModuleCompleted(craft.id),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OrnivaInfoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(craft.summary, style: textTheme.bodyMedium),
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
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: isSaved
                    ? FilledButton.tonalIcon(
                        onPressed: () => _toggleSave(context, provider),
                        icon: const Icon(Icons.bookmark_rounded, size: 18),
                        label: const Text('Saved'),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => _toggleSave(context, provider),
                        icon: const Icon(Icons.bookmark_border_rounded, size: 18),
                        label: const Text('Save'),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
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
