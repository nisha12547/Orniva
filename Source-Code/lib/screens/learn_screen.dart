import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'category_collection_screen.dart';
import 'jewellery_detail_screen.dart';

/// Explore screen showcasing traditional Indian jewellery with photos, filters, and detail navigation.
class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.onOpenDesign,
  });

  final VoidCallback onOpenDesign;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedRegion = 'All';

  static final List<String> _categories = ['All', ...JewelleryOptions.craftStyles];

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
          onDesignSimilar: widget.onOpenDesign,
        ),
      ),
    );
  }

  void _openCategory(JewelleryCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryCollectionScreen(
          category: category,
          onOpenDesign: widget.onOpenDesign,
        ),
      ),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = 'All';
      _selectedRegion = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppSpacing.isWide(context);
    final regionOptions = [
      'All',
      ...provider.regionalCollections.map((r) => r.region),
    ];

    final filtered = provider
        .searchPieces(_searchQuery, category: _selectedCategory)
        .where(
          (piece) =>
              _selectedRegion == 'All' ||
              piece.region.toLowerCase() == _selectedRegion.toLowerCase(),
        )
        .toList();

    final hasFilters =
        _searchQuery.trim().isNotEmpty || _selectedCategory != 'All' || _selectedRegion != 'All';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Heritage'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppFormatters.pluralize(filtered.length, 'piece'),
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search jewellery, region or gemstone...',
                  prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const OrnivaSectionHeader(title: 'Browse by Jewellery Type'),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: provider.jewelleryCategories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ActionChip(
                        avatar: Icon(cat.icon, size: 16, color: cat.accentColor),
                        label: Text(cat.name),
                        onPressed: () => _openCategory(cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              OrnivaSectionHeader(
                title: 'Categories',
                actionLabel: hasFilters ? 'Reset filters' : null,
                onAction: hasFilters ? _resetFilters : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        selected: _selectedCategory == category,
                        label: Text(category),
                        onSelected: (_) => setState(() => _selectedCategory = category),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: regionOptions.map((region) {
                    final selected = _selectedRegion == region;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        selected: selected,
                        label: Text(region == 'All' ? 'All Regions' : region),
                        avatar: region == 'All'
                            ? null
                            : Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: selected
                                    ? colors.onSecondaryContainer
                                    : colors.onSurfaceVariant,
                              ),
                        onSelected: (_) => setState(() => _selectedRegion = region),
                      ),
                    );
                  }).toList(),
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
                          Icon(Icons.search_off_rounded, size: 36, color: colors.onSurfaceVariant),
                          const SizedBox(height: AppSpacing.sm),
                          Text('No jewellery found', style: textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Try another search term, category, or region.',
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton(
                            onPressed: _resetFilters,
                            child: const Text('Reset filters'),
                          ),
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
                    mainAxisExtent: 316,
                  ),
                  itemBuilder: (context, index) {
                    final piece = filtered[index];
                    final isBookmarked = provider.bookmarks.contains(piece.id);
                    return _ExplorePieceCard(
                      piece: piece,
                      isBookmarked: isBookmarked,
                      onTap: () => _openDetail(provider, piece),
                      onToggleBookmark: () => provider.toggleBookmark(piece.id),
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

class _ExplorePieceCard extends StatelessWidget {
  const _ExplorePieceCard({
    required this.piece,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final JewelleryPiece piece;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 176,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'piece-photo-${piece.id}',
                    child: JewelleryPhoto(piece: piece, fallbackIconSize: 34),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: IconButton.filledTonal(
                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                      onPressed: onToggleBookmark,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.42),
                        foregroundColor: isBookmarked ? AppColors.goldLight : Colors.white,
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.48),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: AppColors.goldSoft),
                          const SizedBox(width: 4),
                          Text(
                            piece.region,
                            style: const TextStyle(
                              color: AppColors.goldSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            piece.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          piece.category,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.diamond_outlined, size: 14, color: colors.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${piece.metalLabel}  •  ${piece.gemstoneLabel}',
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
  }
}
