import 'package:material_ui/material_ui.dart';

enum DesignComponentType {
  gem('Gem', Icons.diamond_outlined),
  pearl('Pearl', Icons.circle_outlined),
  pendant('Pendant', Icons.auto_awesome_outlined),
  motif('Motif', Icons.local_florist_outlined),
  bead('Bead', Icons.grain_rounded),
  charm('Charm', Icons.star_outline_rounded);

  const DesignComponentType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Immutable placed jewellery component used by the interactive Design Editor.
class DesignComponent {
  const DesignComponent({
    required this.id,
    required this.type,
    required this.label,
    required this.x,
    required this.y,
    required this.scale,
    required this.color,
    required this.secondaryColor,
    required this.shape,
  });

  final String id;
  final DesignComponentType type;
  final String label;

  /// Normalized position (`0.0` to `1.0`) so placement stays responsive across screens.
  final double x;
  final double y;

  /// Scale factor clamped between `0.5` and `2.2`.
  final double scale;
  final Color color;
  final Color secondaryColor;
  final String shape;

  static const List<String> shapes = [
    'Round',
    'Diamond',
    'Teardrop',
    'Lotus',
    'Crescent',
    'Coin',
  ];

  DesignComponent copyWith({
    String? id,
    DesignComponentType? type,
    String? label,
    double? x,
    double? y,
    double? scale,
    Color? color,
    Color? secondaryColor,
    String? shape,
  }) {
    return DesignComponent(
      id: id ?? this.id,
      type: type ?? this.type,
      label: label ?? this.label,
      x: (x ?? this.x).clamp(0.08, 0.92),
      y: (y ?? this.y).clamp(0.10, 0.90),
      scale: (scale ?? this.scale).clamp(0.5, 2.2),
      color: color ?? this.color,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      shape: shape ?? this.shape,
    );
  }
}
