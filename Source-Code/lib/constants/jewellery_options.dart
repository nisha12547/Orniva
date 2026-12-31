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
      label: '22K Gold',
      swatch: Color(0xFFC99A2E),
      subtitle: 'Classic heritage yellow gold finish',
    ),
    JewelleryOption(
      id: 'silver',
      label: 'Silver',
      swatch: Color(0xFFC8CED4),
      subtitle: 'Bright polished sterling silver',
    ),
    JewelleryOption(
      id: 'rose_gold',
      label: 'Rose Gold',
      swatch: Color(0xFFD89A8B),
      subtitle: 'Warm blush copper-gold alloy',
    ),
    JewelleryOption(
      id: 'gold_24k',
      label: 'Kundan Foil',
      swatch: Color(0xFFE5C054),
      subtitle: 'High-karat Jaipur foil finish',
    ),
    JewelleryOption(
      id: 'silver_oxidised',
      label: 'Oxidised',
      swatch: Color(0xFF6E7780),
      subtitle: 'Darkened antique tribal patina',
    ),
    JewelleryOption(
      id: 'copper',
      label: 'Copper',
      swatch: Color(0xFFB46943),
      subtitle: 'Warm temple antique bronze tone',
    ),
  ];

  static const List<JewelleryOption> gemstones = [
    JewelleryOption(id: 'ruby', label: 'Kemp Ruby', swatch: Color(0xFF9B1B30)),
    JewelleryOption(id: 'emerald', label: 'Emerald', swatch: Color(0xFF1E7B4F)),
    JewelleryOption(id: 'sapphire', label: 'Sapphire', swatch: Color(0xFF214E8C)),
    JewelleryOption(id: 'polki', label: 'Uncut Polki', swatch: Color(0xFFE2E8EE)),
    JewelleryOption(id: 'turquoise', label: 'Firoza', swatch: Color(0xFF28A3A8)),
    JewelleryOption(id: 'amethyst', label: 'Amethyst', swatch: Color(0xFF7B4397)),
  ];

  static const List<JewelleryOption> beads = [
    JewelleryOption(id: 'pearl', label: 'Basra Pearl', swatch: Color(0xFFF6EFE4)),
    JewelleryOption(id: 'gold_drop', label: 'Gold Drops', swatch: Color(0xFFD4A73A)),
    JewelleryOption(id: 'coral', label: 'Coral Beads', swatch: Color(0xFFD95B43)),
    JewelleryOption(id: 'ruby_bead', label: 'Ruby Drops', swatch: Color(0xFF9B1B30)),
    JewelleryOption(id: 'emerald_bead', label: 'Emerald Drops', swatch: Color(0xFF1E7B4F)),
    JewelleryOption(id: 'none', label: 'No Beads', swatch: Color(0xFF78716C)),
  ];

  static const List<String> pendants = [
    'Lotus Drop',
    'Teardrop',
    'Crescent',
    'Diamond',
    'Temple Coin',
    'None',
  ];

  static const List<String> patterns = [
    'Smooth',
    'Filigree',
    'Engraved',
    'Braided',
    'Beaded Rim',
  ];

  static const List<String> decorativeElements = [
    'Sparkles',
    'Halo Frame',
    'Side Pearls',
    'Royal Crest',
    'Double Chain',
  ];

  static const List<String> craftStyles = [
    'Kundan',
    'Temple',
    'Meenakari',
    'Filigree',
    'Antique Tribal',
    'Polki',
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
