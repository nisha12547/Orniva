import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../widgets/jewellery_categories_grid.dart';
import '../widgets/jewellery_detail_sheet.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_logo.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'category_collection_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onExploreLearn,
    required this.onOpenDesign,
  });

  final VoidCallback onExploreLearn;
  final VoidCallback onOpenDesign;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  static final List<String> _categories = ['All', ...JewelleryOptions.craftStyles];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPiece(OrnivaProvider provider, JewelleryPiece piece) {
    provider.markPieceViewed(piece.id);
    showJewelleryDetailSheet(
      context: context,
      piece: piece,
      onExplore: widget.onExploreLearn,
      onDesignSimilar: widget.onOpenDesign,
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

  void _openRegionSheet(OrnivaProvider provider, RegionalCollection region) {
    final pieces = provider.piecesForRegion(region.region);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colors = Theme.of(sheetContext).colorScheme;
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
                Text('${region.region} Collection', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${region.tagline}  •  ${region.specialty}',
                  style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final piece in pieces) ...[
                  OrnivaInfoCard(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openPiece(provider, piece);
                    },
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: piece.accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Icon(piece.icon, color: piece.accentColor),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(piece.name, style: textTheme.titleMedium),
                              Text(
                                '${piece.category} • ${piece.gemstoneLabel}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      widget.onExploreLearn();
                    },
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: Text('Explore ${region.region} heritage'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning, Artisan';
    if (hour < 17) return 'Good afternoon, Artisan';
    return 'Good evening, Artisan';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = OrnivaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = AppSpacing.isWide(context);

    final filteredPieces = provider.searchPieces(
      _searchQuery,
      category: _selectedCategory,
    );
    final recentlyViewed = provider.recentlyViewedPieces;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Welcome message header
              Row(
                children: [
                  OrnivaLogo(size: 46, onDark: isDark),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          AppConstants.appName,
                          style: textTheme.headlineMedium?.copyWith(letterSpacing: 2.0),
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
                    icon: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. Interactive search bar
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search Kundan, Temple, region or gemstone...',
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
              const SizedBox(height: AppSpacing.xl),

              // 3. Design Studio shortcut hero card
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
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
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.goldLight.withValues(alpha: 0.55),
                              ),
                            ),
                            child: const Text(
                              'DESIGN STUDIO SHORTCUT',
                              style: TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Text(
                              'Create your signature heirloom piece',
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Blend metals, gemstones, motifs, and craft styles offline.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.creamBackground.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: widget.onOpenDesign,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.creamBackground,
                                  foregroundColor: AppColors.maroonDeep,
                                ),
                                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                                label: const Text('Open Design Studio'),
                              ),
                              for (final quick in const ['Choker', 'Jhumka', 'Bangle'])
                                ActionChip(
                                  label: Text(quick),
                                  onPressed: widget.onOpenDesign,
                                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                                  side: BorderSide(
                                    color: AppColors.goldLight.withValues(alpha: 0.5),
                                  ),
                                  labelStyle: const TextStyle(
                                    color: AppColors.goldSoft,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      right: -28,
                      top: -28,
                      child: IgnorePointer(
                        child: CustomPaint(
                          size: Size(156, 156),
                          painter: _JewelleryOrnamentPainter(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 4. Jewellery Categories (8 collections)
              const OrnivaSectionHeader(title: 'Jewellery Categories'),
              const SizedBox(height: AppSpacing.md),
              JewelleryCategoriesGrid(onSelectCategory: _openCategory),
              const SizedBox(height: AppSpacing.xxl),

              // 5. Popular craft styles (interactive filter chips)
              OrnivaSectionHeader(
                title: 'Popular Categories',
                actionLabel: _selectedCategory == 'All' ? null : 'Reset',
                onAction: _selectedCategory == 'All'
                    ? null
                    : () => setState(() => _selectedCategory = 'All'),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final selected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        selected: selected,
                        label: Text(category),
                        onSelected: (_) => setState(() => _selectedCategory = category),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 5. Featured jewellery (filtered live by search + category)
              OrnivaSectionHeader(
                title: _searchQuery.trim().isNotEmpty
                    ? 'Search Results (${filteredPieces.length})'
                    : 'Featured Jewellery',
                actionLabel: 'Explore all',
                onAction: widget.onExploreLearn,
              ),
              const SizedBox(height: AppSpacing.md),
              if (filteredPieces.isEmpty)
                OrnivaInfoCard(
                  child: Row(
                    children: [
                      Icon(Icons.search_off_rounded, color: colors.onSurfaceVariant),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'No pieces match "$_searchQuery" in $_selectedCategory.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCategory = 'All';
                          });
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 214,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredPieces.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final piece = filteredPieces[index];
                      final isBookmarked = provider.bookmarks.contains(piece.id);
                      return SizedBox(
                        width: 212,
                        child: _FeaturedPieceCard(
                          piece: piece,
                          isBookmarked: isBookmarked,
                          onTap: () => _openPiece(provider, piece),
                          onToggleBookmark: () => provider.toggleBookmark(piece.id),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.xxl),

              // 6. Regional collections
              OrnivaSectionHeader(
                title: 'Regional Collections',
                actionLabel: 'View all',
                onAction: widget.onExploreLearn,
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.regionalCollections.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  mainAxisExtent: 112,
                ),
                itemBuilder: (context, index) {
                  final region = provider.regionalCollections[index];
                  return OrnivaInfoCard(
                    onTap: () => _openRegionSheet(provider, region),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: region.accentColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              ),
                              child: Icon(
                                region.icon,
                                size: 18,
                                color: region.accentColor,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              region.region,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              region.tagline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 7. Recently viewed (offline persisted)
              OrnivaSectionHeader(
                title: 'Recently Viewed',
                actionLabel: recentlyViewed.isEmpty ? null : 'Clear',
                onAction: recentlyViewed.isEmpty ? null : provider.clearRecentlyViewed,
              ),
              const SizedBox(height: AppSpacing.md),
              if (recentlyViewed.isEmpty)
                OrnivaInfoCard(
                  onTap: filteredPieces.isEmpty
                      ? null
                      : () => _openPiece(provider, filteredPieces.first),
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
                          Icons.history_rounded,
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your viewing history is empty', style: textTheme.titleMedium),
                            Text(
                              'Tap any featured jewellery piece to view details and track it here.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: recentlyViewed.map((piece) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: OrnivaInfoCard(
                        onTap: () => _openPiece(provider, piece),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: piece.accentColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(piece.icon, color: piece.accentColor),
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
                                    style: textTheme.titleMedium,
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
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedPieceCard extends StatelessWidget {
  const _FeaturedPieceCard({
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
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 108,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    piece.accentColor,
                    Color.lerp(piece.accentColor, AppColors.maroonDeep, 0.4)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  JewelleryPhoto(piece: piece, fallbackIconSize: 26),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton(
                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                      visualDensity: VisualDensity.compact,
                      onPressed: onToggleBookmark,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked ? AppColors.goldLight : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        piece.category,
                        style: const TextStyle(
                          color: AppColors.goldSoft,
                          fontSize: 10,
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      piece.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '${piece.region} • ${piece.gemstoneLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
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

class _JewelleryOrnamentPainter extends CustomPainter {
  const _JewelleryOrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(center, 64, ringPaint);
    canvas.drawCircle(center, 44, ringPaint);

    final diamond = Path()
      ..moveTo(center.dx, center.dy - 56)
      ..lineTo(center.dx + 56, center.dy)
      ..lineTo(center.dx, center.dy + 56)
      ..lineTo(center.dx - 56, center.dy)
      ..close();
    canvas.drawPath(diamond, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
