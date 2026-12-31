import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_page_container.dart';
import 'jewellery_detail_screen.dart';

/// Displays traditional jewellery pieces and heritage notes for a specific Indian region.
class RegionalCollectionScreen extends StatelessWidget {
  const RegionalCollectionScreen({
    super.key,
    required this.collection,
    required this.onOpenDesign,
  });

  final RegionalCollection collection;
  final VoidCallback onOpenDesign;

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppSpacing.isWide(context);
    final pieces = provider.piecesForRegion(collection.region);

    return Scaffold(
      appBar: AppBar(title: Text('${collection.region} Heritage')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                  gradient: LinearGradient(
                    colors: [
                      collection.accentColor,
                      Color.lerp(collection.accentColor, AppColors.maroonDeep, 0.45)!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(
                          color: AppColors.goldLight.withValues(alpha: 0.7),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(collection.icon, color: AppColors.goldSoft, size: 28),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.region,
                            style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            collection.tagline,
                            style: textTheme.titleSmall?.copyWith(color: AppColors.goldSoft),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${collection.specialty}  •  ${AppFormatters.pluralize(pieces.length, 'piece')}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.creamBackground.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pieces.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 2 : 1,
                  crossAxisSpacing: AppSpacing.lg,
                  mainAxisSpacing: AppSpacing.lg,
                  mainAxisExtent: 300,
                ),
                itemBuilder: (context, index) {
                  final piece = pieces[index];
                  final isSaved = provider.bookmarks.contains(piece.id);
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        provider.markPieceViewed(piece.id);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => JewelleryDetailScreen(
                              piece: piece,
                              onDesignSimilar: () {
                                Navigator.of(context).pop();
                                onOpenDesign();
                              },
                            ),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 162,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                JewelleryPhoto(piece: piece, fallbackIconSize: 32),
                                Positioned(
                                  top: AppSpacing.sm,
                                  right: AppSpacing.sm,
                                  child: IconButton.filledTonal(
                                    tooltip: isSaved ? 'Remove from saved' : 'Save piece',
                                    onPressed: () => provider.toggleBookmark(piece.id),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black.withValues(alpha: 0.42),
                                      foregroundColor: isSaved
                                          ? AppColors.goldLight
                                          : Colors.white,
                                    ),
                                    icon: Icon(
                                      isSaved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: AppSpacing.sm,
                                  bottom: AppSpacing.sm,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.48),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      piece.era,
                                      style: const TextStyle(
                                        color: AppColors.goldSoft,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    piece.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    piece.origin,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Expanded(
                                    child: Text(
                                      piece.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${piece.metalLabel} • ${piece.gemstoneLabel}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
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
