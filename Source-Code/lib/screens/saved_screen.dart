import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import 'design_screen.dart';
import 'jewellery_detail_screen.dart';
import 'my_designs_screen.dart';

/// Displays saved heritage pieces and custom designs stored offline on device.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.onExplore,
    required this.onOpenDesign,
  });

  final VoidCallback onExplore;
  final VoidCallback onOpenDesign;

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final savedPieces = provider.bookmarks
        .map(provider.findPieceById)
        .whereType<JewelleryPiece>()
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved Collection'),
          actions: [
            IconButton(
              tooltip: 'My Designs',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyDesignsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.folder_special_outlined),
            ),
          ],
          bottom: TabBar(
            labelColor: colors.primary,
            unselectedLabelColor: colors.onSurfaceVariant,
            indicatorColor: colors.secondary,
            tabs: [
              Tab(text: 'Saved (${savedPieces.length})'),
              Tab(text: 'Designs (${provider.designs.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Saved heritage jewellery pieces
            if (savedPieces.isEmpty)
              OrnivaPageContainer(
                child: OrnivaEmptyState(
                  icon: Icons.bookmark_outline,
                  title: 'No saved jewellery yet',
                  message:
                      'Open any jewellery piece and tap Save to build your offline collection.',
                  actionLabel: 'Explore Heritage',
                  onAction: onExplore,
                ),
              )
            else
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
                child: OrnivaPageContainer(
                  child: Column(
                    children: savedPieces.map((piece) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: OrnivaInfoCard(
                          padding: EdgeInsets.zero,
                          onTap: () {
                            provider.markPieceViewed(piece.id);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => JewelleryDetailScreen(
                                  piece: piece,
                                  onDesignSimilar: onOpenDesign,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 108,
                                height: 108,
                                child: JewelleryPhoto(piece: piece, fallbackIconSize: 28),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        piece.category.toUpperCase(),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.secondary,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        piece.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${piece.region} • ${piece.metalLabel}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove from saved',
                                onPressed: () => provider.toggleBookmark(piece.id),
                                icon: const Icon(
                                  Icons.bookmark_remove_outlined,
                                  color: AppColors.maroon,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

            // Tab 2: Custom designs from Design Studio (with edit, duplicate, delete)
            if (provider.designs.isEmpty)
              OrnivaPageContainer(
                child: OrnivaEmptyState(
                  icon: Icons.auto_awesome_outlined,
                  title: 'No custom designs yet',
                  message:
                      'Create your own traditional jewellery concepts in the Design Studio.',
                  actionLabel: 'Open Design Studio',
                  onAction: onOpenDesign,
                ),
              )
            else
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
                child: OrnivaPageContainer(
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyDesignsScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.folder_special_outlined, size: 18),
                          label: const Text('Manage all in My Designs'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final design in provider.designs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: OrnivaInfoCard(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DesignScreen(editingDesign: design),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: colors.secondaryContainer,
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                  ),
                                  child: Icon(Icons.auto_awesome_rounded, color: colors.primary),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(design.name, style: textTheme.titleMedium),
                                      Text(
                                        '${design.craftStyle} • ${design.pieceType} • ${AppFormatters.shortDate(design.updatedAt)}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Duplicate design',
                                  onPressed: () => provider.duplicateDesign(design),
                                  icon: const Icon(Icons.copy_outlined, size: 18),
                                ),
                                IconButton(
                                  tooltip: 'Delete design',
                                  onPressed: () => provider.deleteDesign(design.id),
                                  icon: Icon(Icons.delete_outline_rounded, color: colors.error),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
