import 'package:material_ui/material_ui.dart';

class JewelleryCategory {
  const JewelleryCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color accentColor;
}
