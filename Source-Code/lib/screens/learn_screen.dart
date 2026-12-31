import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_filter.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'category_collection_screen.dart';
import 'compare_screen.dart';
import 'jewellery_detail_screen.dart';
import 'learning_activities_screen.dart';

/// Explore screen with local search, multi-facet filters, sorting, clear-all,
/// empty-result guidance, and full detail navigation.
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
  JewelleryFilter _filter = JewelleryFilter.empty;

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

  void _resetAll() {
    _searchController.clear();
    setState(() => _filter = JewelleryFilter.empty);
  }

  Future<void> _openFilterSheet(OrnivaProvider provider) async {
    final result = await showModalBottomSheet<JewelleryFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return _FilterBottomSheet(
          initial: _filter,
          categories: provider.jewelleryCategories,
          craftStyles: _categories,
          regions: ['All', ...provider.regionalCollections.map((r) => r.region)],
        );
      },
    );
    if (result != null) {
      setState(() => _filter = result);
    }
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

    final filtered = provider.queryPieces(_filter);
    final activeBadges = _buildActiveFilterChips(provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Heritage'),
        actions: [
          IconButton(
            tooltip: 'Learning activities',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LearningActivitiesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.quiz_outlined),
          ),
          IconButton(
            tooltip: 'Compare jewellery',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CompareScreen(onOpenDesign: widget.onOpenDesign),
                ),
              );
            },
            icon: const Icon(Icons.compare_arrows_rounded),
          ),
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
              // Local search bar
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(
                  () => _filter = _filter.copyWith(query: value),
                ),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by name, category, region or material...',
                  prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                  suffixIcon: _filter.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _filter = _filter.copyWith(query: ''));
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Filter, Sort & Clear All controls
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _openFilterSheet(provider),
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(
                      _filter.activeFilterCount > 0
                          ? 'Filters (${_filter.activeFilterCount})'
                          : 'Filters',
                    ),
                  ),
                  PopupMenuButton<JewellerySort>(
                    tooltip: 'Sort jewellery',
                    initialValue: _filter.sort,
                    onSelected: (sort) => setState(
                      () => _filter = _filter.copyWith(sort: sort),
                    ),
                    itemBuilder: (_) => JewellerySort.values
                        .map(
                          (option) => PopupMenuItem(
                            value: option,
                            child: Row(
                              children: [
                                if (option == _filter.sort)
                                  Icon(Icons.check_rounded, size: 16, color: colors.primary)
                                else
                                  const SizedBox(width: 16),
                                const SizedBox(width: AppSpacing.sm),
                                Text(option.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: colors.outline, width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sort_rounded, size: 18, color: colors.primary),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Sort: ${_filter.sort.label}',
                            style: textTheme.labelLarge?.copyWith(color: colors.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_filter.hasActiveFilters)
                    TextButton.icon(
                      onPressed: _resetAll,
                      icon: const Icon(Icons.clear_all_rounded, size: 18),
                      label: const Text('Clear all'),
                    ),
                ],
              ),

              if (activeBadges.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: activeBadges,
                ),
              ],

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
                actionLabel: _filter.hasActiveFilters ? 'Reset filters' : null,
                onAction: _filter.hasActiveFilters ? _resetAll : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        selected: _filter.craftCategory == category,
                        label: Text(category),
                        onSelected: (_) => setState(
                          () => _filter = _filter.copyWith(craftCategory: category),
                        ),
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
                    final selected = _filter.region == region;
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
                        onSelected: (_) => setState(
                          () => _filter = _filter.copyWith(region: region),
                        ),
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
                          Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'No matching jewellery found',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _filter.query.trim().isNotEmpty
                                ? 'No items matched "${_filter.query.trim()}" with your selected filters. Try broadening your search or clearing filters.'
                                : 'No items match the current combination of filters. Try removing a filter or resetting all.',
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton.icon(
                            onPressed: _resetAll,
                            icon: const Icon(Icons.clear_all_rounded, size: 18),
                            label: const Text('Clear all filters'),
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

  List<Widget> _buildActiveFilterChips(OrnivaProvider provider) {
    final chips = <Widget>[];
    if (_filter.categoryId != 'All') {
      final label = provider.jewelleryCategories
          .where((c) => c.id == _filter.categoryId)
          .map((c) => c.name)
          .firstOrNull ??
          _filter.categoryId;
      chips.add(
        InputChip(
          label: Text('Type: $label'),
          onDeleted: () => setState(() => _filter = _filter.copyWith(categoryId: 'All')),
        ),
      );
    }
    if (_filter.craftCategory != 'All') {
      chips.add(
        InputChip(
          label: Text('Craft: ${_filter.craftCategory}'),
          onDeleted: () =>
              setState(() => _filter = _filter.copyWith(craftCategory: 'All')),
        ),
      );
    }
    if (_filter.region != 'All') {
      chips.add(
        InputChip(
          label: Text('Region: ${_filter.region}'),
          onDeleted: () => setState(() => _filter = _filter.copyWith(region: 'All')),
        ),
      );
    }
    if (_filter.material != 'All') {
      chips.add(
        InputChip(
          label: Text('Material: ${_filter.material}'),
          onDeleted: () => setState(() => _filter = _filter.copyWith(material: 'All')),
        ),
      );
    }
    return chips;
  }
}

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({
    required this.initial,
    required this.categories,
    required this.craftStyles,
    required this.regions,
  });

  final JewelleryFilter initial;
  final List<JewelleryCategory> categories;
  final List<String> craftStyles;
  final List<String> regions;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late JewelleryFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
            Row(
              children: [
                Expanded(
                  child: Text('Filter Jewellery', style: textTheme.headlineSmall),
                ),
                TextButton(
                  onPressed: () => setState(
                    () => _draft = JewelleryFilter(query: _draft.query),
                  ),
                  child: const Text('Clear all'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Jewellery Type', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _draft.categoryId == 'All',
                  onSelected: (_) =>
                      setState(() => _draft = _draft.copyWith(categoryId: 'All')),
                ),
                for (final cat in widget.categories)
                  ChoiceChip(
                    label: Text(cat.name),
                    selected: _draft.categoryId == cat.id,
                    onSelected: (_) =>
                        setState(() => _draft = _draft.copyWith(categoryId: cat.id)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Craft Style', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: widget.craftStyles.map((style) {
                return ChoiceChip(
                  label: Text(style),
                  selected: _draft.craftCategory == style,
                  onSelected: (_) =>
                      setState(() => _draft = _draft.copyWith(craftCategory: style)),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Region', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: widget.regions.map((region) {
                return ChoiceChip(
                  label: Text(region),
                  selected: _draft.region == region,
                  onSelected: (_) =>
                      setState(() => _draft = _draft.copyWith(region: region)),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Material', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: JewelleryFilter.materialKeywords.map((material) {
                return ChoiceChip(
                  label: Text(material),
                  selected: _draft.material == material,
                  onSelected: (_) =>
                      setState(() => _draft = _draft.copyWith(material: material)),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_draft),
                child: const Text('Apply filters'),
              ),
            ),
          ],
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
