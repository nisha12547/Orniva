import 'package:material_ui/material_ui.dart';

/// Structured offline jewellery record persisted in local SQLite.
class JewelleryPiece {
  const JewelleryPiece({
    required this.id,
    required this.name,
    required this.craftId,
    required this.categoryId,
    required this.category,
    required this.origin,
    required this.region,
    required this.era,
    required this.material,
    required this.metalLabel,
    required this.gemstoneLabel,
    required this.description,
    required this.history,
    required this.culturalSignificance,
    required this.traditionalUsage,
    required this.accentColor,
    required this.icon,
    required this.imagePath,
  });

  final String id;
  final String name;
  final String craftId;
  final String categoryId;
  final String category;
  final String origin;
  final String region;
  final String era;
  final String material;
  final String metalLabel;
  final String gemstoneLabel;
  final String description;
  final String history;
  final String culturalSignificance;
  final String traditionalUsage;
  final Color accentColor;
  final IconData icon;
  final String imagePath;

  String get iconKey => _iconToKey(icon);

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'craft_id': craftId,
      'category_id': categoryId,
      'category': category,
      'origin': origin,
      'region': region,
      'era': era,
      'material': material,
      'metal_label': metalLabel,
      'gemstone_label': gemstoneLabel,
      'description': description,
      'history': history,
      'cultural_significance': culturalSignificance,
      'traditional_usage': traditionalUsage,
      'accent_color': accentColor.toARGB32(),
      'icon_key': iconKey,
      'image_path': imagePath,
    };
  }

  factory JewelleryPiece.fromMap(Map<String, Object?> map) {
    return JewelleryPiece(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      craftId: map['craft_id'] as String? ?? 'kundan',
      categoryId: map['category_id'] as String? ?? 'necklaces',
      category: map['category'] as String? ?? 'Kundan',
      origin: map['origin'] as String? ?? '',
      region: map['region'] as String? ?? '',
      era: map['era'] as String? ?? '',
      material: map['material'] as String? ?? '',
      metalLabel: map['metal_label'] as String? ?? '',
      gemstoneLabel: map['gemstone_label'] as String? ?? '',
      description: map['description'] as String? ?? '',
      history: map['history'] as String? ?? '',
      culturalSignificance: map['cultural_significance'] as String? ?? '',
      traditionalUsage: map['traditional_usage'] as String? ?? '',
      accentColor: Color((map['accent_color'] as int?) ?? 0xFF7A1E2C),
      icon: _keyToIcon(map['icon_key'] as String? ?? 'diamond'),
      imagePath: map['image_path'] as String? ?? 'assets/images/jaipur_kundan_haar.jpg',
    );
  }

  static String _iconToKey(IconData icon) {
    if (icon == Icons.temple_hindu_outlined) return 'temple';
    if (icon == Icons.flare_outlined) return 'flare';
    if (icon == Icons.grain_outlined) return 'grain';
    if (icon == Icons.radio_button_checked_outlined) return 'torque';
    if (icon == Icons.radio_button_unchecked_rounded) return 'bangle';
    if (icon == Icons.adjust_rounded) return 'ring';
    if (icon == Icons.horizontal_rule_rounded) return 'belt';
    if (icon == Icons.auto_awesome_outlined) return 'sparkle';
    if (icon == Icons.workspace_premium_outlined) return 'bridal';
    return 'diamond';
  }

  static IconData _keyToIcon(String key) {
    return switch (key) {
      'temple' => Icons.temple_hindu_outlined,
      'flare' => Icons.flare_outlined,
      'grain' => Icons.grain_outlined,
      'torque' => Icons.radio_button_checked_outlined,
      'bangle' => Icons.radio_button_unchecked_rounded,
      'ring' => Icons.adjust_rounded,
      'belt' => Icons.horizontal_rule_rounded,
      'sparkle' => Icons.auto_awesome_outlined,
      'bridal' => Icons.workspace_premium_outlined,
      _ => Icons.diamond_outlined,
    };
  }
}

class RegionalCollection {
  const RegionalCollection({
    required this.id,
    required this.region,
    required this.tagline,
    required this.specialty,
    required this.accentColor,
    required this.icon,
  });

  final String id;
  final String region;
  final String tagline;
  final String specialty;
  final Color accentColor;
  final IconData icon;
}
