import 'package:material_ui/material_ui.dart';

import '../models/jewellery_craft.dart';
import '../models/jewellery_piece.dart';
import '../models/quiz_question.dart';

/// Offline catalog of traditional jewellery learning content, pieces, and quizzes.
class LearningService {
  const LearningService();

  static const List<JewelleryCraft> crafts = [
    JewelleryCraft(
      id: 'kundan',
      name: 'Kundan Jewellery',
      origin: 'Rajasthan & Gujarat',
      era: '16th Century (Mughal Era)',
      summary:
          'One of the oldest Indian jewellery traditions, Kundan sets uncut gemstones into a gold frame using hyper-pure 24K gold foil strips pressed around each stone.',
      materials: ['24K Gold Foil (Kundan)', 'Lac Core', 'Uncut Gemstones', 'Meenakari Backing'],
      techniques: ['Ghaat (frame shaping)', 'Paadh (lac filling)', 'Khudai (engraving)', 'Jadai (stone setting)'],
      signaturePieces: ['Bridal Haar', 'Maang Tikka', 'Passa', 'Choker Set'],
    ),
    JewelleryCraft(
      id: 'temple',
      name: 'Temple Jewellery',
      origin: 'Tamil Nadu & Andhra Pradesh',
      era: '9th Century (Chola & Pandya Era)',
      summary:
          'Originating as sacred adornments for deities and classical Bharatanatyam dancers, temple jewellery features richly sculpted motifs in antique matte gold.',
      materials: ['22K Gold or Gold-Plated Silver', 'Kemp Stones', 'Cultured Pearls'],
      techniques: ['Repoussé embossing', 'Fine chasing', 'Geru antique finishing'],
      signaturePieces: ['Oddiyanam (Waist Belt)', 'Vanki (Armlet)', 'Jhumkas', 'Lakshmi Haar'],
    ),
    JewelleryCraft(
      id: 'meenakari',
      name: 'Meenakari Enamelling',
      origin: 'Jaipur, Rajasthan',
      era: '17th Century',
      summary:
          'The vibrant art of fusing powdered colored glass onto engraved gold or silver surfaces, frequently used as the hidden reverse artwork of Kundan pieces.',
      materials: ['Mineral Oxide Enamels', '22K Gold / Silver Base', 'Natural Gum'],
      techniques: ['Fine metal engraving', 'Kiln firing per color layer', 'Buffing & polishing'],
      signaturePieces: ['Reversible Necklace', 'Enamel Bangles', 'Drop Earrings', 'Pendants'],
    ),
    JewelleryCraft(
      id: 'filigree',
      name: 'Tarakasi (Silver Filigree)',
      origin: 'Cuttack, Odisha',
      era: '15th Century',
      summary:
          'Delicate lace-like patterns crafted by twisting hair-thin silver wires into intricate botanical, peacock, and geometric motifs soldered inside a solid frame.',
      materials: ['Fine 92.5%+ Silver Wire', 'Natural Solder Powder'],
      techniques: ['Wire drawing', 'Twisting & curling', 'Charcoal blow-lamp soldering'],
      signaturePieces: ['Filigree Pendant', 'Bridal Anklets', 'Hair Pins', 'Statement Chokers'],
    ),
  ];

  static const List<JewelleryPiece> featuredPieces = [
    JewelleryPiece(
      id: 'jaipur_kundan_haar',
      name: 'Jaipur Kundan Bridal Haar',
      craftId: 'kundan',
      category: 'Kundan',
      region: 'Rajasthan',
      era: 'Mughal Era',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki',
      description:
          'A regal layered necklace crafted with hand-shaped gold frames filled with natural lac and reversible floral Meenakari work on the back.',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.diamond_outlined,
      imagePath: 'assets/images/jaipur_kundan_haar.jpg',
    ),
    JewelleryPiece(
      id: 'thanjavur_lakshmi_set',
      name: 'Thanjavur Lakshmi Haram',
      craftId: 'temple',
      category: 'Temple',
      region: 'Tamil Nadu',
      era: 'Chola Tradition',
      metalLabel: '22K Antique Gold',
      gemstoneLabel: 'Kemp Ruby',
      description:
          'Sculpted heritage pendant and coin-chain necklace finished in rich geru antique tone with cabochon Kemp stones.',
      accentColor: Color(0xFFB08427),
      icon: Icons.temple_hindu_outlined,
      imagePath: 'assets/images/thanjavur_lakshmi_set.jpg',
    ),
    JewelleryPiece(
      id: 'royal_meenakari_jhumka',
      name: 'Royal Meenakari Jhumkas',
      craftId: 'meenakari',
      category: 'Meenakari',
      region: 'Rajasthan',
      era: '17th Century',
      metalLabel: '22K Gold Base',
      gemstoneLabel: 'Emerald & Pearl',
      description:
          'Bell-shaped earrings painted with kiln-fired crimson and peacock-green enamel, bordered with delicate Basra pearl drops.',
      accentColor: Color(0xFF1E7B4F),
      icon: Icons.flare_outlined,
      imagePath: 'assets/images/royal_meenakari_jhumka.jpg',
    ),
    JewelleryPiece(
      id: 'cuttack_tarakasi_choker',
      name: 'Cuttack Tarakasi Choker',
      craftId: 'filigree',
      category: 'Filigree',
      region: 'Odisha',
      era: '15th Century',
      metalLabel: '92.5% Silver Wire',
      gemstoneLabel: 'Pearl Accents',
      description:
          'Airy handcrafted silver lacework formed from twisted micro-wires soldered into symmetrical lotus and paisley arches.',
      accentColor: Color(0xFF5D6A75),
      icon: Icons.grain_outlined,
      imagePath: 'assets/images/cuttack_tarakasi_choker.jpg',
    ),
    JewelleryPiece(
      id: 'kutch_tribal_hansli',
      name: 'Kutch Oxidised Hansli',
      craftId: 'kundan',
      category: 'Antique Tribal',
      region: 'Gujarat',
      era: 'Folk Heritage',
      metalLabel: 'Oxidised Silver',
      gemstoneLabel: 'Firoza Turquoise',
      description:
          'Bold sculpted collar torque inspired by desert folk motifs, inlaid with vibrant turquoise cabochons and hammered beading.',
      accentColor: Color(0xFF287C82),
      icon: Icons.radio_button_checked_outlined,
      imagePath: 'assets/images/kutch_tribal_hansli.jpg',
    ),
    JewelleryPiece(
      id: 'bikaneri_polki_tikka',
      name: 'Bikaneri Polki Maang Tikka',
      craftId: 'kundan',
      category: 'Polki',
      region: 'Gujarat',
      era: 'Royal Court',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki',
      description:
          'Radiant forehead ornament uniting raw uncut diamonds with fine pearl-stringed chains and a crescent drop.',
      accentColor: Color(0xFF8C4E2B),
      icon: Icons.auto_awesome_outlined,
      imagePath: 'assets/images/bikaneri_polki_tikka.jpg',
    ),
  ];

  static const List<RegionalCollection> regionalCollections = [
    RegionalCollection(
      id: 'rajasthan',
      region: 'Rajasthan',
      tagline: 'Jaipur Kundan & Meenakari',
      specialty: 'Royal enamelled bridal sets',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.fort_outlined,
    ),
    RegionalCollection(
      id: 'tamil_nadu',
      region: 'Tamil Nadu',
      tagline: 'Thanjavur Temple Gold',
      specialty: 'Sculpted deity & Kemp motifs',
      accentColor: Color(0xFFB08427),
      icon: Icons.temple_hindu_outlined,
    ),
    RegionalCollection(
      id: 'odisha',
      region: 'Odisha',
      tagline: 'Cuttack Tarakasi',
      specialty: 'Fine silver wire filigree',
      accentColor: Color(0xFF5D6A75),
      icon: Icons.grain_outlined,
    ),
    RegionalCollection(
      id: 'gujarat',
      region: 'Gujarat',
      tagline: 'Kutch & Jadau Bridal',
      specialty: 'Statement silver & Polki work',
      accentColor: Color(0xFF287C82),
      icon: Icons.wb_sunny_outlined,
    ),
  ];

  static const List<QuizQuestion> quizQuestions = [
    QuizQuestion(
      id: 'q1',
      craftId: 'kundan',
      question: 'Which material acts as the inner core inside hollow Kundan frames?',
      options: ['Resin', 'Natural Lac', 'Wax', 'Copper wire'],
      correctIndex: 1,
      explanation: 'Paadh fills hollow Kundan frames with natural lac to support gemstone setting.',
    ),
    QuizQuestion(
      id: 'q2',
      craftId: 'temple',
      question: 'Temple jewellery is historically associated with which classical art form?',
      options: ['Kathak', 'Bharatanatyam', 'Manipuri', 'Chhau'],
      correctIndex: 1,
      explanation: 'South Indian temple jewellery traditionally adorns deities and Bharatanatyam dancers.',
    ),
    QuizQuestion(
      id: 'q3',
      craftId: 'meenakari',
      question: 'What creates the bright colors in traditional Jaipur Meenakari?',
      options: ['Acrylic paint', 'Lacquer dye', 'Fused mineral enamel glass', 'Fabric pigment'],
      correctIndex: 2,
      explanation: 'Powdered mineral oxide enamels are kiln-fired layer by layer onto engraved metal.',
    ),
  ];

  List<JewelleryCraft> getAllCrafts() => crafts;

  List<JewelleryPiece> getFeaturedPieces() => featuredPieces;

  List<RegionalCollection> getRegionalCollections() => regionalCollections;

  JewelleryCraft? findCraftById(String id) {
    for (final craft in crafts) {
      if (craft.id == id) return craft;
    }
    return null;
  }

  JewelleryPiece? findPieceById(String id) {
    for (final piece in featuredPieces) {
      if (piece.id == id) return piece;
    }
    return null;
  }

  List<JewelleryPiece> getPiecesByRegion(String region) {
    final target = region.toLowerCase();
    return featuredPieces
        .where((piece) => piece.region.toLowerCase() == target)
        .toList();
  }

  List<JewelleryPiece> searchPieces(String query, {String? category}) {
    final normalized = query.trim().toLowerCase();
    return featuredPieces.where((piece) {
      final matchesCategory = category == null ||
          category == 'All' ||
          piece.category.toLowerCase() == category.toLowerCase();
      if (!matchesCategory) return false;
      if (normalized.isEmpty) return true;
      return piece.name.toLowerCase().contains(normalized) ||
          piece.region.toLowerCase().contains(normalized) ||
          piece.category.toLowerCase().contains(normalized) ||
          piece.metalLabel.toLowerCase().contains(normalized) ||
          piece.gemstoneLabel.toLowerCase().contains(normalized) ||
          piece.description.toLowerCase().contains(normalized);
    }).toList();
  }

  List<QuizQuestion> getQuizQuestions() => quizQuestions;
}
