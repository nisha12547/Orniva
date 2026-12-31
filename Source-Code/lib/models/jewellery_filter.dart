import 'jewellery_piece.dart';

enum JewellerySort {
  featured('Featured'),
  nameAsc('Name A–Z'),
  nameDesc('Name Z–A'),
  regionAsc('Region A–Z'),
  materialAsc('Material A–Z');

  const JewellerySort(this.label);

  final String label;
}

/// Pure local multi-facet filter and sorting specification (zero backend APIs).
class JewelleryFilter {
  const JewelleryFilter({
    this.query = '',
    this.craftCategory = 'All',
    this.categoryId = 'All',
    this.region = 'All',
    this.material = 'All',
    this.sort = JewellerySort.featured,
  });

  static const empty = JewelleryFilter();

  static const List<String> materialKeywords = [
    'All',
    'Gold',
    'Silver',
    'Polki',
    'Kemp',
    'Pearl',
    'Emerald',
    'Turquoise',
  ];

  final String query;
  final String craftCategory;
  final String categoryId;
  final String region;
  final String material;
  final JewellerySort sort;

  int get activeFilterCount {
    var count = 0;
    if (craftCategory != 'All') count++;
    if (categoryId != 'All') count++;
    if (region != 'All') count++;
    if (material != 'All') count++;
    return count;
  }

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      activeFilterCount > 0 ||
      sort != JewellerySort.featured;

  JewelleryFilter copyWith({
    String? query,
    String? craftCategory,
    String? categoryId,
    String? region,
    String? material,
    JewellerySort? sort,
  }) {
    return JewelleryFilter(
      query: query ?? this.query,
      craftCategory: craftCategory ?? this.craftCategory,
      categoryId: categoryId ?? this.categoryId,
      region: region ?? this.region,
      material: material ?? this.material,
      sort: sort ?? this.sort,
    );
  }

  List<JewelleryPiece> apply(List<JewelleryPiece> items) {
    final normalizedQuery = query.trim().toLowerCase();
    final normalizedMaterial = material.toLowerCase();

    final filtered = items.where((piece) {
      if (craftCategory != 'All' &&
          piece.category.toLowerCase() != craftCategory.toLowerCase()) {
        return false;
      }
      if (categoryId != 'All' && piece.categoryId != categoryId) {
        return false;
      }
      if (region != 'All' &&
          piece.region.toLowerCase() != region.toLowerCase()) {
        return false;
      }
      if (material != 'All') {
        final combinedMaterial =
            '${piece.material} ${piece.metalLabel} ${piece.gemstoneLabel}'
                .toLowerCase();
        if (!combinedMaterial.contains(normalizedMaterial)) {
          return false;
        }
      }
      if (normalizedQuery.isEmpty) return true;

      return piece.name.toLowerCase().contains(normalizedQuery) ||
          piece.category.toLowerCase().contains(normalizedQuery) ||
          piece.categoryId.replaceAll('_', ' ').toLowerCase().contains(normalizedQuery) ||
          piece.region.toLowerCase().contains(normalizedQuery) ||
          piece.origin.toLowerCase().contains(normalizedQuery) ||
          piece.material.toLowerCase().contains(normalizedQuery) ||
          piece.metalLabel.toLowerCase().contains(normalizedQuery) ||
          piece.gemstoneLabel.toLowerCase().contains(normalizedQuery) ||
          piece.description.toLowerCase().contains(normalizedQuery) ||
          piece.history.toLowerCase().contains(normalizedQuery) ||
          piece.culturalSignificance.toLowerCase().contains(normalizedQuery) ||
          piece.traditionalUsage.toLowerCase().contains(normalizedQuery);
    }).toList();

    switch (sort) {
      case JewellerySort.featured:
        break;
      case JewellerySort.nameAsc:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case JewellerySort.nameDesc:
        filtered.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
      case JewellerySort.regionAsc:
        filtered.sort((a, b) {
          final cmp = a.region.toLowerCase().compareTo(b.region.toLowerCase());
          return cmp != 0 ? cmp : a.name.compareTo(b.name);
        });
      case JewellerySort.materialAsc:
        filtered.sort((a, b) {
          final cmp = a.metalLabel.toLowerCase().compareTo(b.metalLabel.toLowerCase());
          return cmp != 0 ? cmp : a.name.compareTo(b.name);
        });
    }

    return filtered;
  }
}
