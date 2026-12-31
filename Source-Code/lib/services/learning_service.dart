import '../models/jewellery_craft.dart';
import '../models/quiz_question.dart';

/// Offline catalog of traditional jewellery learning content and quizzes.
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

  JewelleryCraft? findCraftById(String id) {
    for (final craft in crafts) {
      if (craft.id == id) return craft;
    }
    return null;
  }

  List<QuizQuestion> getQuizQuestions() => quizQuestions;
}
