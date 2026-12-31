import 'package:material_ui/material_ui.dart';

class JewelleryOption {
  const JewelleryOption({
    required this.id,
    required this.label,
    required this.swatch,
    this.subtitle = '',
  });

  final String id;
  final String label;
  final Color swatch;
  final String subtitle;
}

abstract final class JewelleryOptions {
  static const List<JewelleryOption> metals = [
    JewelleryOption(
      id: 'gold_22k',
      label: '22K Antique Gold',
      swatch: Color(0xFFC99A2E),
      subtitle: 'Classic South & North Indian heritage finish',
    ),
    JewelleryOption(
      id: 'gold_24k',
      label: 'Kundan Gold Foil',
      swatch: Color(0xFFE0B84C),
      subtitle: 'Pure refined foil setting used in Jaipur Kundan',
    ),
    JewelleryOption(
      id: 'silver_oxidised',
      label: 'Oxidised Silver',
      swatch: Color(0xFF7D858C),
      subtitle: 'Rajasthani & tribal handcrafted patina',
    ),
    JewelleryOption(
      id: 'rose_gold',
      label: 'Matte Temple Gold',
      swatch: Color(0xFFB37D4E),
      subtitle: 'Deep geru-toned temple jewellery finish',
    ),
  ];

  static const List<JewelleryOption> gemstones = [
    JewelleryOption(id: 'ruby', label: 'Kemp Ruby', swatch: Color(0xFF9B1B30)),
    JewelleryOption(id: 'emerald', label: 'Emerald', swatch: Color(0xFF1E7B4F)),
    JewelleryOption(id: 'pearl', label: 'Basra Pearl', swatch: Color(0xFFF3ECE1)),
    JewelleryOption(id: 'polki', label: 'Uncut Polki', swatch: Color(0xFFDCE4EC)),
    JewelleryOption(id: 'turquoise', label: 'Firoza', swatch: Color(0xFF28A3A8)),
  ];

  static const List<String> craftStyles = [
    'Kundan',
    'Temple',
    'Meenakari',
    'Polki',
    'Filigree',
    'Antique Tribal',
  ];

  static const List<String> pieceTypes = [
    'Necklace',
    'Choker',
    'Jhumka Earrings',
    'Bangle',
    'Ring',
    'Anklet',
    'Waist Belt',
    'Maang Tikka',
  ];

  static const List<String> motifs = [
    'Lotus',
    'Peacock',
    'Paisley (Mango)',
    'Temple Arch',
    'Floral Vine',
    'Sunburst',
  ];
}
