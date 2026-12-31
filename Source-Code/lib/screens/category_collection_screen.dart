import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_page_container.dart';
import 'jewellery_detail_screen.dart';

/// Displays the local jewellery collection belonging to a specific [JewelleryCategory].
class CategoryCollectionScreen extends StatefulWidget {
  const CategoryCollectionScreen({
    super.key,
    required this.category,
    required this.onOpenDesign,
  });

  final JewelleryCategory category;
  final VoidCallback onOpenDesign;

  @override
  State<CategoryCollectionScreen> createState() => _CategoryCollectionScreenState();
}

class _CategoryCollectionScreenState extends State<CategoryCollectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(OrnivaProvider provider, JewelleryPiece piece) {
    provider.markPieceViewed(piece.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JewelleryDetailScreen(
          piece: piece,
          onDesignSimilar: () {
            Navigator.of(context).pop();
            widget.onOpenDesign();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppSpacing.isWide(context);

    final allItems = provider.piecesForCategory(widget.category.id);
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? allItems
        : allItems.where((piece) {
            return piece.name.toLowerCase().contains(normalized) ||
                piece.region.toLowerCase().contains(normalized) ||
                piece.category.toLowerCase().contains(normalized) ||
                piece.metalLabel.toLowerCase().contains(normalized) ||
                piece.gemstoneLabel.toLowerCase().contains(normalized);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                  gradient: LinearGradient(
                    colors: [
                      widget.category.accentColor,
                      Color.lerp(widget.category.accentColor, AppColors.maroonDeep, 0.45)!,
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
                      child: Icon(
                        widget.category.icon,
                        color: AppColors.goldSoft,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.category.name,
                            style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.category.description,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.creamBackground.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              AppFormatters.pluralize(allItems.length, 'piece'),
                              style: const TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search ${widget.category.name.toLowerCase()}...',
                  prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, color: colors.onSurfaceVariant, size: 32),
                          const SizedBox(height: AppSpacing.sm),
                          Text('No matching ${widget.category.name.toLowerCase()}', style: textTheme.titleMedium),
                        ],
                      ),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 2 : 1,
                    crossAxisSpacing: AppSpacing.lg,
                    mainAxisSpacing: AppSpacing.lg,
                    mainAxisExtent: 288,
                  ),
                  itemBuilder: (context, index) {
                    final piece = filtered[index];
                    final isBookmarked = provider.bookmarks.contains(piece.id);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openDetail(provider, piece),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 158,
                              width: double.infinity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  JewelleryPhoto(piece: piece, fallbackIconSize: 32),
                                  Positioned(
                                    top: AppSpacing.sm,
                                    right: AppSpacing.sm,
                                    child: IconButton.filledTonal(
                                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                                      onPressed: () => provider.toggleBookmark(piece.id),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.black.withValues(alpha: 0.42),
                                        foregroundColor: isBookmarked
                                            ? AppColors.goldLight
                                            : Colors.white,
                                      ),
                                      icon: Icon(
                                        isBookmarked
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
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.48),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        piece.region,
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
                                            '${piece.metalLabel}  •  ${piece.gemstoneLabel}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelSmall?.copyWith(
                                              color: colors.secondary,
                                              fontWeight: FontWeight.w700,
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
