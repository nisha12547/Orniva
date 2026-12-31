class DesignBaseTemplate {
  const DesignBaseTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pieceType,
    required this.craftStyle,
    required this.metalId,
    required this.gemstoneId,
    required this.beadId,
    required this.pendant,
    required this.pattern,
    required this.decorations,
    required this.motif,
    required this.imagePath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String pieceType;
  final String craftStyle;
  final String metalId;
  final String gemstoneId;
  final String beadId;
  final String pendant;
  final String pattern;
  final Set<String> decorations;
  final String motif;
  final String imagePath;
}

/// Curated ready-made traditional base designs backed by genuine local photos.
abstract final class DesignTemplates {
  static const List<DesignBaseTemplate> presets = [
    DesignBaseTemplate(
      id: 'base_kundan_haar',
      title: 'Royal Kundan Haar',
      subtitle: 'Gold Foil • Polki',
      pieceType: 'Necklace',
      craftStyle: 'Kundan',
      metalId: 'gold_24k',
      gemstoneId: 'polki',
      beadId: 'pearl',
      pendant: 'Lotus Drop',
      pattern: 'Beaded Rim',
      decorations: {'Sparkles', 'Halo Frame', 'Double Chain'},
      motif: 'Lotus',
      imagePath: 'assets/images/jaipur_kundan_haar.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_temple_haram',
      title: 'Lakshmi Temple Collar',
      subtitle: 'Copper • Kemp',
      pieceType: 'Choker',
      craftStyle: 'Temple',
      metalId: 'copper',
      gemstoneId: 'ruby',
      beadId: 'gold_drop',
      pendant: 'Temple Coin',
      pattern: 'Engraved',
      decorations: {'Royal Crest', 'Side Pearls'},
      motif: 'Temple Arch',
      imagePath: 'assets/images/thanjavur_lakshmi_set.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_meenakari_jhumka',
      title: 'Jaipur Bell Jhumkas',
      subtitle: '22K Gold • Emerald',
      pieceType: 'Jhumka Earrings',
      craftStyle: 'Meenakari',
      metalId: 'gold_22k',
      gemstoneId: 'emerald',
      beadId: 'pearl',
      pendant: 'Teardrop',
      pattern: 'Filigree',
      decorations: {'Sparkles', 'Side Pearls'},
      motif: 'Peacock',
      imagePath: 'assets/images/royal_meenakari_jhumka.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_royal_kada',
      title: 'Sapphire Heritage Kada',
      subtitle: 'Rose Gold • Sapphire',
      pieceType: 'Bangle',
      craftStyle: 'Temple',
      metalId: 'rose_gold',
      gemstoneId: 'sapphire',
      beadId: 'gold_drop',
      pendant: 'Diamond',
      pattern: 'Braided',
      decorations: {'Halo Frame', 'Double Chain'},
      motif: 'Floral Vine',
      imagePath: 'assets/images/jaipur_meenakari_kada.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_arsi_ring',
      title: 'Mughal Signet Ring',
      subtitle: 'Gold Foil • Emerald',
      pieceType: 'Ring',
      craftStyle: 'Kundan',
      metalId: 'gold_24k',
      gemstoneId: 'emerald',
      beadId: 'none',
      pendant: 'Diamond',
      pattern: 'Beaded Rim',
      decorations: {'Sparkles', 'Halo Frame'},
      motif: 'Sunburst',
      imagePath: 'assets/images/navaratna_signet_ring.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_silver_payal',
      title: 'Tarakasi Ghungroo Payal',
      subtitle: 'Silver • Turquoise',
      pieceType: 'Anklet',
      craftStyle: 'Filigree',
      metalId: 'silver',
      gemstoneId: 'turquoise',
      beadId: 'pearl',
      pendant: 'Crescent',
      pattern: 'Filigree',
      decorations: {'Double Chain', 'Side Pearls'},
      motif: 'Paisley (Mango)',
      imagePath: 'assets/images/cuttack_ghungroo_payal.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_temple_belt',
      title: 'Tamil Oddiyanam Belt',
      subtitle: '22K Gold • Ruby',
      pieceType: 'Waist Belt',
      craftStyle: 'Temple',
      metalId: 'gold_22k',
      gemstoneId: 'ruby',
      beadId: 'gold_drop',
      pendant: 'Temple Coin',
      pattern: 'Engraved',
      decorations: {'Royal Crest', 'Halo Frame'},
      motif: 'Peacock',
      imagePath: 'assets/images/thanjavur_oddiyanam.jpg',
    ),
    DesignBaseTemplate(
      id: 'base_polki_tikka',
      title: 'Bikaneri Maang Tikka',
      subtitle: 'Rose Gold • Pearl',
      pieceType: 'Maang Tikka',
      craftStyle: 'Polki',
      metalId: 'rose_gold',
      gemstoneId: 'polki',
      beadId: 'pearl',
      pendant: 'Crescent',
      pattern: 'Beaded Rim',
      decorations: {'Sparkles', 'Royal Crest'},
      motif: 'Lotus',
      imagePath: 'assets/images/bikaneri_polki_tikka.jpg',
    ),
  ];
}
