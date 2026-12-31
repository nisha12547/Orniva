import 'package:material_ui/material_ui.dart';

class JewelleryPiece {
  const JewelleryPiece({
    required this.id,
    required this.name,
    required this.craftId,
    required this.categoryId,
    required this.category,
    required this.region,
    required this.era,
    required this.metalLabel,
    required this.gemstoneLabel,
    required this.description,
    required this.accentColor,
    required this.icon,
    required this.imagePath,
  });

  final String id;
  final String name;
  final String craftId;
  final String categoryId;
  final String category;
  final String region;
  final String era;
  final String metalLabel;
  final String gemstoneLabel;
  final String description;
  final Color accentColor;
  final IconData icon;
  final String imagePath;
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
