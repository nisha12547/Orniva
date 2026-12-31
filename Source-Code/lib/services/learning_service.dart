import 'package:material_ui/material_ui.dart';

import '../models/jewellery_category.dart';
import '../models/jewellery_craft.dart';
import '../models/jewellery_piece.dart';
import '../models/quiz_question.dart';

/// Structured offline seed data for ORNIVA's local SQLite database.
class LearningService {
  const LearningService();

  static const List<JewelleryCategory> jewelleryCategories = [
    JewelleryCategory(
      id: 'necklaces',
      name: 'Necklaces',
      description: 'Layered haars, temple harams, chokers, and heritage torques.',
      icon: Icons.diamond_outlined,
      accentColor: Color(0xFF7A1E2C),
    ),
    JewelleryCategory(
      id: 'earrings',
      name: 'Earrings',
      description: 'Meenakari jhumkas, chandbalis, and ornate bridal ear drops.',
      icon: Icons.flare_outlined,
      accentColor: Color(0xFF1E7B4F),
    ),
    JewelleryCategory(
      id: 'bangles',
      name: 'Bangles',
      description: 'Hand-enamelled kadas, bridal choodas, and sculpted gold cuffs.',
      icon: Icons.radio_button_unchecked_rounded,
      accentColor: Color(0xFFB08427),
    ),
    JewelleryCategory(
      id: 'rings',
      name: 'Rings',
      description: 'Navaratna talismans, arsi mirror rings, and filigree bands.',
      icon: Icons.adjust_rounded,
      accentColor: Color(0xFF8C4E2B),
    ),
    JewelleryCategory(
      id: 'anklets',
      name: 'Anklets',
      description: 'Silver ghungroo payals and sculpted tribal ankle cuffs.',
      icon: Icons.grain_outlined,
      accentColor: Color(0xFF5D6A75),
    ),
    JewelleryCategory(
      id: 'waist_belts',
      name: 'Waist Belts',
      description: 'Sacred temple oddiyanams and regal bridal kamarbandhs.',
      icon: Icons.horizontal_rule_rounded,
      accentColor: Color(0xFF9B1B30),
    ),
    JewelleryCategory(
      id: 'head_ornaments',
      name: 'Head Ornaments',
      description: 'Maang tikkas, Nizami passas, and pearl-draped matha pattis.',
      icon: Icons.auto_awesome_outlined,
      accentColor: Color(0xFF287C82),
    ),
    JewelleryCategory(
      id: 'bridal_jewellery',
      name: 'Bridal Jewellery',
      description: 'Complete ceremonial suites crafted for timeless wedding rituals.',
      icon: Icons.workspace_premium_outlined,
      accentColor: Color(0xFF6B1D2A),
    ),
  ];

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
    // Necklaces
    JewelleryPiece(
      id: 'jaipur_kundan_haar',
      name: 'Jaipur Kundan Bridal Haar',
      craftId: 'kundan',
      categoryId: 'necklaces',
      category: 'Kundan',
      origin: 'Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: 'Mughal Era',
      material: '24K hyper-pure gold foil, natural lac core, uncut polki diamonds, and enamel backing',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki',
      description:
          'A regal layered necklace crafted with hand-shaped gold frames filled with natural lac and reversible floral Meenakari work on the back.',
      history:
          'Flourished under royal Mughal and Rajput patronage in the 16th century, when master goldsmiths perfected cold-setting uncut stones without prongs.',
      culturalSignificance:
          'Symbolizes royal grace, prosperity, and generational blessing passed from mothers to brides.',
      traditionalUsage:
          'Worn as the centerpiece necklace during weddings, ceremonial processions, and festive royal occasions.',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.diamond_outlined,
      imagePath: 'assets/images/jaipur_kundan_haar.jpg',
    ),
    JewelleryPiece(
      id: 'thanjavur_lakshmi_set',
      name: 'Thanjavur Lakshmi Haram',
      craftId: 'temple',
      categoryId: 'necklaces',
      category: 'Temple',
      origin: 'Thanjavur & Nagercoil, Tamil Nadu',
      region: 'Tamil Nadu',
      era: 'Chola Tradition',
      material: '22K antique matte gold with deep crimson Kemp cabochons and freshwater pearl drops',
      metalLabel: '22K Antique Gold',
      gemstoneLabel: 'Kemp Ruby',
      description:
          'Sculpted heritage pendant and coin-chain necklace finished in rich geru antique tone with cabochon Kemp stones.',
      history:
          'Originated in 9th-century Chola and Pandya temples to adorn sacred bronze deities before being adapted for classical performers and brides.',
      culturalSignificance:
          'Invokes Goddess Lakshmi for abundance, protection, and auspicious beginnings.',
      traditionalUsage:
          'Essential in South Indian muhurtham weddings, Bharatanatyam recitals, and temple festivals.',
      accentColor: Color(0xFFB08427),
      icon: Icons.temple_hindu_outlined,
      imagePath: 'assets/images/thanjavur_lakshmi_set.jpg',
    ),
    JewelleryPiece(
      id: 'cuttack_tarakasi_choker',
      name: 'Cuttack Tarakasi Choker',
      craftId: 'filigree',
      categoryId: 'necklaces',
      category: 'Filigree',
      origin: 'Cuttack, Odisha',
      region: 'Odisha',
      era: '15th Century',
      material: '92.5% fine drawn silver wire with natural solder powder and subtle pearl accents',
      metalLabel: '92.5% Silver Wire',
      gemstoneLabel: 'Pearl Accents',
      description:
          'Airy handcrafted silver lacework formed from twisted micro-wires soldered into symmetrical lotus and paisley arches.',
      history:
          'Developed along Odisha’s maritime trade routes over 500 years ago and recently honored with a Geographical Indication (GI) tag.',
      culturalSignificance:
          'Celebrates precision craftsmanship, purity of silver, and the lotus motif symbolizing serenity.',
      traditionalUsage:
          'Worn by Odissi dancers, brides, and connoisseurs during Durga Puja and cultural ceremonies.',
      accentColor: Color(0xFF5D6A75),
      icon: Icons.grain_outlined,
      imagePath: 'assets/images/cuttack_tarakasi_choker.jpg',
    ),
    JewelleryPiece(
      id: 'kutch_tribal_hansli',
      name: 'Kutch Oxidised Hansli',
      craftId: 'kundan',
      categoryId: 'necklaces',
      category: 'Antique Tribal',
      origin: 'Bhuj & Kutch, Gujarat',
      region: 'Gujarat',
      era: 'Folk Heritage',
      material: 'Hand-hammered oxidised sterling silver with Firoza turquoise cabochons and bead drops',
      metalLabel: 'Oxidised Silver',
      gemstoneLabel: 'Firoza Turquoise',
      description:
          'Bold sculpted collar torque inspired by desert folk motifs, inlaid with vibrant turquoise cabochons and hammered beading.',
      history:
          'Crafted by pastoral communities across Kutch and Saurashtra as wearable family wealth passed across generations.',
      culturalSignificance:
          'Represents strength, identity, and protection from the desert elements and ill fortune.',
      traditionalUsage:
          'Styled during Navratri, folk weddings, and seasonal community celebrations.',
      accentColor: Color(0xFF287C82),
      icon: Icons.radio_button_checked_outlined,
      imagePath: 'assets/images/kutch_tribal_hansli.jpg',
    ),

    // Earrings
    JewelleryPiece(
      id: 'royal_meenakari_jhumka',
      name: 'Royal Meenakari Jhumkas',
      craftId: 'meenakari',
      categoryId: 'earrings',
      category: 'Meenakari',
      origin: 'Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: '17th Century',
      material: '22K gold base coated with kiln-fired mineral oxide enamels and Basra pearl drops',
      metalLabel: '22K Gold Base',
      gemstoneLabel: 'Emerald & Pearl',
      description:
          'Bell-shaped earrings painted with kiln-fired crimson and peacock-green enamel, bordered with delicate Basra pearl drops.',
      history:
          'Introduced to Jaipur by Raja Man Singh I, blending Persian enamel artistry with iconic bell-shaped Indian jhumkas.',
      culturalSignificance:
          'The rhythmic sway of the bell silhouette symbolizes joy, musicality, and feminine elegance.',
      traditionalUsage:
          'Paired with sarees and lehengas for weddings, Diwali gatherings, and dance recitals.',
      accentColor: Color(0xFF1E7B4F),
      icon: Icons.flare_outlined,
      imagePath: 'assets/images/royal_meenakari_jhumka.jpg',
    ),
    JewelleryPiece(
      id: 'chettinad_kemp_chandbali',
      name: 'Chettinad Kemp Chandbalis',
      craftId: 'temple',
      categoryId: 'earrings',
      category: 'Temple',
      origin: 'Karaikudi, Tamil Nadu',
      region: 'Tamil Nadu',
      era: '19th Century',
      material: '22K matte antique gold with crimson Kemp stones and hand-strung pearl tassels',
      metalLabel: '22K Matte Gold',
      gemstoneLabel: 'Kemp Ruby & Pearl',
      description:
          'Crescent heritage earrings set with deep crimson Kemp cabochons and hand-strung pearl tassels.',
      history:
          'Popularized among merchant families of Chettinad who blended Deccan crescent motifs with South Indian temple stone setting.',
      culturalSignificance:
          'The crescent moon symbolizes calm radiance, grace, and celestial balance.',
      traditionalUsage:
          'Worn for bridal receptions, Pongal festivities, and classical concerts.',
      accentColor: Color(0xFF9B1B30),
      icon: Icons.flare_outlined,
      imagePath: 'assets/images/chettinad_kemp_chandbali.jpg',
    ),

    // Bangles
    JewelleryPiece(
      id: 'jaipur_meenakari_kada',
      name: 'Jaipur Meenakari Kada Pair',
      craftId: 'meenakari',
      categoryId: 'bangles',
      category: 'Meenakari',
      origin: 'Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: 'Royal Court',
      material: '22K gold with inner peacock enamelwork, lac backing, and outer polki rim',
      metalLabel: '22K Gold',
      gemstoneLabel: 'Enamel & Polki',
      description:
          'Twin hinged heirloom bangles featuring peacock enamelwork inside and shimmering uncut gemstone borders outside.',
      history:
          'Traditionally commissioned in pairs by royal households so wearers carried hidden miniature paintings against their wrists.',
      culturalSignificance:
          'Circular kadas signify unbroken harmony, married bliss, and strength.',
      traditionalUsage:
          'Essential anchors of bridal bangle stacks and milestone family gifts.',
      accentColor: Color(0xFFB08427),
      icon: Icons.radio_button_unchecked_rounded,
      imagePath: 'assets/images/jaipur_meenakari_kada.jpg',
    ),
    JewelleryPiece(
      id: 'hyderabadi_polki_chooda',
      name: 'Hyderabadi Polki Chooda',
      craftId: 'kundan',
      categoryId: 'bangles',
      category: 'Polki',
      origin: 'Ahmedabad & Hyderabad',
      region: 'Gujarat',
      era: 'Nizami Era',
      material: '24K gold foil bezel settings over lac core with uncut polki diamonds and cultured pearls',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki',
      description:
          'A celebratory bridal bangle stack combining lac-core craft with rows of bezel-set uncut diamonds and pearls.',
      history:
          'Born from the exchange between Gujarati lac artisans and Deccan royal jewelers during the 18th century.',
      culturalSignificance:
          'Represents fertility, celebration, and lifelong warmth for newlyweds.',
      traditionalUsage:
          'Presented by the bride’s maternal family during wedding rituals and worn throughout the first festival cycle.',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.radio_button_unchecked_rounded,
      imagePath: 'assets/images/hyderabadi_polki_chooda.jpg',
    ),

    // Rings
    JewelleryPiece(
      id: 'navaratna_signet_ring',
      name: 'Navaratna Heritage Ring',
      craftId: 'kundan',
      categoryId: 'rings',
      category: 'Kundan',
      origin: 'Kumbakonam, Tamil Nadu',
      region: 'Tamil Nadu',
      era: 'Classical Era',
      material: '22K gold bezel set with nine traditional gems surrounding a central ruby',
      metalLabel: '22K Gold',
      gemstoneLabel: 'Nine Sacred Gems',
      description:
          'Traditional auspicious ring uniting nine planetary gemstones framed in chased antique gold.',
      history:
          'Documented in ancient Sanskrit lapidary texts linking each gemstone to celestial bodies and seasonal harmony.',
      culturalSignificance:
          'Revered as a protective talisman symbolizing cosmic balance, wisdom, and well-being.',
      traditionalUsage:
          'Worn daily as an heirloom blessing or gifted during milestone ceremonies.',
      accentColor: Color(0xFF8C4E2B),
      icon: Icons.adjust_rounded,
      imagePath: 'assets/images/navaratna_signet_ring.jpg',
    ),
    JewelleryPiece(
      id: 'rajasthani_arsi_ring',
      name: 'Rajasthani Arsi Mirror Ring',
      craftId: 'meenakari',
      categoryId: 'rings',
      category: 'Meenakari',
      origin: 'Udaipur & Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: 'Mughal Era',
      material: '24K gold foil, polished miniature mirror glass, ruby cabochons, and enamel petals',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Mirror & Ruby',
      description:
          'Statement bridal thumb ring centered with a delicate bezel-set mirror surrounded by red and emerald Meenakari petals.',
      history:
          'Historically worn by queens and veiled brides so they could discreetly glance at their reflection and surroundings.',
      culturalSignificance:
          'Celebrates poise, self-reflection, and royal bridal tradition.',
      traditionalUsage:
          'Worn on the thumb during wedding rituals, sangeet evenings, and ceremonial portraits.',
      accentColor: Color(0xFF9B1B30),
      icon: Icons.adjust_rounded,
      imagePath: 'assets/images/rajasthani_arsi_ring.jpg',
    ),

    // Anklets
    JewelleryPiece(
      id: 'cuttack_ghungroo_payal',
      name: 'Cuttack Silver Ghungroo Payal',
      craftId: 'filigree',
      categoryId: 'anklets',
      category: 'Filigree',
      origin: 'Cuttack, Odisha',
      region: 'Odisha',
      era: '16th Century',
      material: '92.5% sterling silver braided links with clustered hand-cast chiming bells',
      metalLabel: '92.5% Silver',
      gemstoneLabel: 'Silver Chiming Beads',
      description:
          'Flexible braided silver filigree anklets edged with clustered miniature bells that chime softly with movement.',
      history:
          'Silver anklets have adorned dancers and households across eastern India for centuries, prized for cooling strength and artistry.',
      culturalSignificance:
          'The gentle chime marks auspicious arrivals and celebrates rhythm and vitality.',
      traditionalUsage:
          'Worn daily in silver, at weddings, and during Odissi or folk dance performances.',
      accentColor: Color(0xFF5D6A75),
      icon: Icons.grain_outlined,
      imagePath: 'assets/images/cuttack_ghungroo_payal.jpg',
    ),
    JewelleryPiece(
      id: 'kutch_tribal_anklet',
      name: 'Kutch Tribal Kada Anklet',
      craftId: 'kundan',
      categoryId: 'anklets',
      category: 'Antique Tribal',
      origin: 'Kutch, Gujarat',
      region: 'Gujarat',
      era: 'Folk Heritage',
      material: 'Heavy oxidised sterling silver with granulated beading and Firoza turquoise inlay',
      metalLabel: 'Oxidised Silver',
      gemstoneLabel: 'Firoza Inlay',
      description:
          'Sculptural hinged ankle cuff crafted by desert silversmiths with bold granulation and turquoise stone accents.',
      history:
          'Heirloom anklets made with screw-pin clasps designed to endure long seasonal journeys across Gujarat.',
      culturalSignificance:
          'Denotes lineage, craftsmanship pride, and enduring family heritage.',
      traditionalUsage:
          'Worn during village weddings, harvest fairs, and folk celebrations.',
      accentColor: Color(0xFF287C82),
      icon: Icons.grain_outlined,
      imagePath: 'assets/images/kutch_tribal_anklet.jpg',
    ),

    // Waist Belts
    JewelleryPiece(
      id: 'thanjavur_oddiyanam',
      name: 'Thanjavur Temple Oddiyanam',
      craftId: 'temple',
      categoryId: 'waist_belts',
      category: 'Temple',
      origin: 'Thanjavur, Tamil Nadu',
      region: 'Tamil Nadu',
      era: 'Chola Tradition',
      material: '22K antique gold repoussé plates inlaid with Kemp rubies and emerald cabochons',
      metalLabel: '22K Antique Gold',
      gemstoneLabel: 'Kemp & Emerald',
      description:
          'Sacred bridal and dance waist belt featuring embossed peacock arches and a sculpted lotus central clasp.',
      history:
          'Inspired by sculpted temple waist ornaments documented in Chola bronzes and Pallava stone reliefs.',
      culturalSignificance:
          'Anchors the bridal drape and symbolizes stability, prosperity, and divine energy.',
      traditionalUsage:
          'Secured over Kanchipuram silk sarees during weddings and Bharatanatyam recitals.',
      accentColor: Color(0xFFB08427),
      icon: Icons.horizontal_rule_rounded,
      imagePath: 'assets/images/thanjavur_oddiyanam.jpg',
    ),
    JewelleryPiece(
      id: 'bridal_kundan_kamarbandh',
      name: 'Bridal Kundan Kamarbandh',
      craftId: 'kundan',
      categoryId: 'waist_belts',
      category: 'Kundan',
      origin: 'Jodhpur & Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: 'Royal Court',
      material: '24K gold foil articulated floral links with uncut polki stones and pearl fringe',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki & Pearl',
      description:
          'Articulated floral-link waist ornament strung with cascading pearl drops designed to drape gracefully over silk sarees.',
      history:
          'Adopted in Rajput royal courts to balance voluminous ceremonial skirts and ornate odhnis.',
      culturalSignificance:
          'Traditionally regarded as a protective emblem of grace and household stewardship.',
      traditionalUsage:
          'Styled over bridal lehengas and sarees during weddings and grand festivals.',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.horizontal_rule_rounded,
      imagePath: 'assets/images/bridal_kundan_kamarbandh.jpg',
    ),

    // Head Ornaments
    JewelleryPiece(
      id: 'bikaneri_polki_tikka',
      name: 'Bikaneri Polki Maang Tikka',
      craftId: 'kundan',
      categoryId: 'head_ornaments',
      category: 'Polki',
      origin: 'Bikaner, Rajasthan & Gujarat border',
      region: 'Gujarat',
      era: 'Royal Court',
      material: '24K gold foil crescent setting with uncut polki diamonds and three-strand pearl chain',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Uncut Polki',
      description:
          'Radiant forehead ornament uniting raw uncut diamonds with fine pearl-stringed chains and a crescent drop.',
      history:
          'Worn across western and northern India since medieval court eras as part of the sixteen traditional bridal adornments.',
      culturalSignificance:
          'Rests at the ajna chakra (center of the forehead) symbolizing wisdom, intuition, and auspicious union.',
      traditionalUsage:
          'Pinned along the center hair parting for weddings, engagements, and festive occasions.',
      accentColor: Color(0xFF8C4E2B),
      icon: Icons.auto_awesome_outlined,
      imagePath: 'assets/images/bikaneri_polki_tikka.jpg',
    ),
    JewelleryPiece(
      id: 'nizami_pearl_passa',
      name: 'Nizami Pearl Passa',
      craftId: 'kundan',
      categoryId: 'head_ornaments',
      category: 'Polki',
      origin: 'Jaipur & Deccan Courts',
      region: 'Rajasthan',
      era: 'Nizami Era',
      material: '24K gold foil fan motif radiating multi-strand natural Basra pearls and polki',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Basra Pearl & Polki',
      description:
          'Fan-shaped side head ornament radiating strands of natural pearls from an uncut diamond crest.',
      history:
          'Perfected in the Mughal and Nizami courts where pearl trading enriched royal bridal headwear.',
      culturalSignificance:
          'Signifies poetic dignity, heritage elegance, and ceremonial distinction.',
      traditionalUsage:
          'Draped diagonally on the left side of the head during bridal ceremonies and festive receptions.',
      accentColor: Color(0xFF287C82),
      icon: Icons.auto_awesome_outlined,
      imagePath: 'assets/images/nizami_pearl_passa.jpg',
    ),

    // Bridal Jewellery
    JewelleryPiece(
      id: 'rajasthani_solah_shringar',
      name: 'Rajasthani Solah Shringar Set',
      craftId: 'kundan',
      categoryId: 'bridal_jewellery',
      category: 'Kundan',
      origin: 'Jaipur, Rajasthan',
      region: 'Rajasthan',
      era: 'Heritage Bridal',
      material: '24K gold foil Kundan frames, uncut polki diamonds, ruby accents, and Meenakari backs',
      metalLabel: '24K Gold Foil',
      gemstoneLabel: 'Polki & Meenakari',
      description:
          'Complete royal bridal suite uniting a layered haar, choker, jhumkas, maang tikka, and matching hathphool.',
      history:
          'Rooted in the classical concept of Solah Shringar—sixteen traditional adornments celebrating the bride’s new chapter.',
      culturalSignificance:
          'Honors family lineage, blessing, beauty, and sacred celebration across generations.',
      traditionalUsage:
          'Worn throughout North Indian wedding ceremonies, pheras, and ceremonial portraits.',
      accentColor: Color(0xFF6B1D2A),
      icon: Icons.workspace_premium_outlined,
      imagePath: 'assets/images/rajasthani_solah_shringar.jpg',
    ),
    JewelleryPiece(
      id: 'muhurtham_temple_suite',
      name: 'Muhurtham Temple Bridal Suite',
      craftId: 'temple',
      categoryId: 'bridal_jewellery',
      category: 'Temple',
      origin: 'Nagercoil & Thanjavur, Tamil Nadu',
      region: 'Tamil Nadu',
      era: 'Heritage Bridal',
      material: '22K antique matte gold crafted with deep crimson Kemp stones and freshwater pearls',
      metalLabel: '22K Antique Gold',
      gemstoneLabel: 'Kemp Ruby & Pearl',
      description:
          'Coordinated South Indian wedding heirloom ensemble pairing a Lakshmi haram, mango mala, oddiyanam, and jhumkas.',
      history:
          'Passed through generations of South Indian households and renewed by master repoussé goldsmiths before weddings.',
      culturalSignificance:
          'Blends devotion, prosperity, and ancestral warmth during the sacred muhurtham hour.',
      traditionalUsage:
          'Paired with silk Kanchipuram sarees for wedding vows, naming ceremonies, and major family milestones.',
      accentColor: Color(0xFFB08427),
      icon: Icons.workspace_premium_outlined,
      imagePath: 'assets/images/muhurtham_temple_suite.jpg',
    ),

    // Kerala (Malabar Heritage)
    JewelleryPiece(
      id: 'kerala_palakka_mala',
      name: 'Malabar Palakka Mala',
      craftId: 'temple',
      categoryId: 'necklaces',
      category: 'Temple',
      origin: 'Thrissur & Kozhikode, Kerala',
      region: 'Kerala',
      era: '18th Century',
      material: '22K yellow gold links set with glossy leaf-shaped emerald green glass or enamel cabochons',
      metalLabel: '22K Yellow Gold',
      gemstoneLabel: 'Palakka Emerald',
      description:
          'Iconic Kerala necklace lined with verdant leaf-shaped palakka motifs that echo the lush monsoon foliage of Malabar.',
      history:
          'Treasured across Nair and Syrian Christian households of Kerala, handcrafted by Thrissur goldsmith guilds.',
      culturalSignificance:
          'Green palakka leaves symbolize fertility, renewal, harmony, and nature’s abundance.',
      traditionalUsage:
          'Styled over crisp ivory Kasavu sarees for Onam, Vishu, and traditional Kerala weddings.',
      accentColor: Color(0xFF1E7B4F),
      icon: Icons.eco_outlined,
      imagePath: 'assets/images/kerala_palakka_mala.jpg',
    ),
    JewelleryPiece(
      id: 'kerala_kasumala',
      name: 'Kerala Kasumala Coin Necklace',
      craftId: 'temple',
      categoryId: 'necklaces',
      category: 'Temple',
      origin: 'Thrissur, Kerala',
      region: 'Kerala',
      era: 'Classical Era',
      material: '22K solid gold overlapping stamped Lakshmi coins linked along a flexible braided spine',
      metalLabel: '22K Solid Gold',
      gemstoneLabel: 'Stamped Gold Coins',
      description:
          'Graceful collar of overlapping embossed gold coins designed to shimmer seamlessly against the neckline.',
      history:
          'Evolved from historic trade-coin necklaces worn in coastal Malabar ports into Kerala’s quintessential bridal heirloom.',
      culturalSignificance:
          'Each coin represents Goddess Lakshmi’s blessing of financial security and lasting fortune.',
      traditionalUsage:
          'A centerpiece ornament during Kerala bridal ceremonies and auspicious family occasions.',
      accentColor: Color(0xFFB08427),
      icon: Icons.monetization_on_outlined,
      imagePath: 'assets/images/kerala_kasumala.jpg',
    ),

    // Karnataka (Kodava & Mysore Heritage)
    JewelleryPiece(
      id: 'coorg_jomale_necklace',
      name: 'Coorg Jomale Bead Necklace',
      craftId: 'temple',
      categoryId: 'necklaces',
      category: 'Temple',
      origin: 'Kodagu (Coorg), Karnataka',
      region: 'Karnataka',
      era: 'Folk Heritage',
      material: 'Ribbed hollow 22K gold beads alternating with coral stones strung on black silk cord',
      metalLabel: '22K Gold Beads',
      gemstoneLabel: 'Coral & Black Silk',
      description:
          'Distinguished Kodava necklace pairing handcrafted gold beads with vibrant red coral and a slender waist tassel.',
      history:
          'Crafted by Kodagu hereditary artisans for centuries to celebrate warrior-clan heritage and highland traditions.',
      culturalSignificance:
          'Represents marital honor, courage, and deep cultural pride among Kodava families.',
      traditionalUsage:
          'Worn over draped Kodagu sarees during weddings, Puthari harvest festival, and Kailpodh.',
      accentColor: Color(0xFF9B1B30),
      icon: Icons.spa_outlined,
      imagePath: 'assets/images/coorg_jomale_necklace.jpg',
    ),
    JewelleryPiece(
      id: 'mysore_manga_mala',
      name: 'Mysore Manga Mala',
      craftId: 'temple',
      categoryId: 'bridal_jewellery',
      category: 'Temple',
      origin: 'Mysuru, Karnataka',
      region: 'Karnataka',
      era: 'Wodeyar Era',
      material: '22K gold paisley mango-bud links studded with Kemp rubies and uncut diamond clusters',
      metalLabel: '22K Gold',
      gemstoneLabel: 'Kemp & Uncut Stones',
      description:
          'Regal necklace shaped from repeating mango-blossom motifs inspired by Mysore palace frescoes and temple carvings.',
      history:
          'Patronized by the Wodeyar court of Mysore, uniting royal gem-setting finesse with classic South Indian symbolism.',
      culturalSignificance:
          'The paisley mango motif represents growth, auspiciousness, and eternal love.',
      traditionalUsage:
          'Worn with Mysore silk sarees during Dasara celebrations, engagements, and bridal muhurthams.',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.workspace_premium_outlined,
      imagePath: 'assets/images/mysore_manga_mala.jpg',
    ),

    // Andhra Pradesh (Nakshi & Vaddanam Craft)
    JewelleryPiece(
      id: 'andhra_nakshi_haram',
      name: 'Andhra Nakshi Mango Haram',
      craftId: 'temple',
      categoryId: 'necklaces',
      category: 'Temple',
      origin: 'Machilipatnam & Vijayawada, Andhra Pradesh',
      region: 'Andhra Pradesh',
      era: 'Vijayanagara Era',
      material: '22K deep-relief repoussé gold inlaid with ruby Kemp cabochons and emerald droplets',
      metalLabel: '22K Nakshi Gold',
      gemstoneLabel: 'Ruby & Emerald',
      description:
          'Dramatic long haram sculpted in high-relief Nakshi technique depicting lush peacocks, lotuses, and mango motifs.',
      history:
          'Perfected by Andhra Nakshi artisans during the Vijayanagara empire using hand-hammered pitch chasing.',
      culturalSignificance:
          'Celebrates sculptural storytelling and devotion passed down across coastal and Rayalaseema lineages.',
      traditionalUsage:
          'Worn in layered stacks during Telugu weddings, Kuchipudi performances, and Ugadi.',
      accentColor: Color(0xFF8C4E2B),
      icon: Icons.temple_hindu_outlined,
      imagePath: 'assets/images/andhra_nakshi_haram.jpg',
    ),
    JewelleryPiece(
      id: 'andhra_peacock_vaddanam',
      name: 'Bridal Peacock Vaddanam',
      craftId: 'temple',
      categoryId: 'waist_belts',
      category: 'Temple',
      origin: 'Tirupati & Guntur, Andhra Pradesh',
      region: 'Andhra Pradesh',
      era: 'Heritage Bridal',
      material: '22K sculpted antique gold hinged belt with dancing peacock reliefs and Kemp stones',
      metalLabel: '22K Antique Gold',
      gemstoneLabel: 'Kemp & Pearl',
      description:
          'Heirloom bridal waist belt anchored by twin sculpted peacocks framing an embossed floral medallion.',
      history:
          'Long prized in Telugu bridal trousseaus as a masterwork of dimensional Nakshi goldsmithing.',
      culturalSignificance:
          'Peacocks signify beauty, auspicious rain, and joyful prosperity in married life.',
      traditionalUsage:
          'Fastened over Uppada or Dharmavaram silk sarees during the wedding ceremony.',
      accentColor: Color(0xFFB08427),
      icon: Icons.horizontal_rule_rounded,
      imagePath: 'assets/images/andhra_peacock_vaddanam.jpg',
    ),

    // West Bengal (Kolkata Gold Filigree & Bridal)
    JewelleryPiece(
      id: 'bengal_shankha_pola_set',
      name: 'Bengali Shankha-Pola & Chur',
      craftId: 'filigree',
      categoryId: 'bangles',
      category: 'Filigree',
      origin: 'Kolkata & Bishnupur, West Bengal',
      region: 'West Bengal',
      era: 'Classical Tradition',
      material: 'Hand-carved white conch shell (shankha), red coral (pola), and 22K gold filigree band',
      metalLabel: '22K Gold & Shell',
      gemstoneLabel: 'Conch & Coral',
      description:
          'Iconic Bengali bridal wrist trio combining carved white conch, crimson coral bangles, and delicate gold trim.',
      history:
          'Rooted in centuries-old coastal Bengal traditions linking sacred conch craft with Kolkata’s fine goldsmiths.',
      culturalSignificance:
          'White and red symbolize purity, strength, auspicious marriage, and lifelong vitality.',
      traditionalUsage:
          'Presented during Bengali wedding rituals and worn daily alongside festive gold churs.',
      accentColor: Color(0xFF9B1B30),
      icon: Icons.radio_button_unchecked_rounded,
      imagePath: 'assets/images/bengal_shankha_pola_set.jpg',
    ),
    JewelleryPiece(
      id: 'kolkata_gold_sitahar',
      name: 'Kolkata Gold Filigree Sitahar',
      craftId: 'filigree',
      categoryId: 'necklaces',
      category: 'Filigree',
      origin: 'Bowbazar, Kolkata, West Bengal',
      region: 'West Bengal',
      era: '19th Century',
      material: '22K featherlight hand-cut gold filigree links with fine granulation and floral drops',
      metalLabel: '22K Filigree Gold',
      gemstoneLabel: 'Gold Granulation',
      description:
          'Sweeping multi-strand heritage necklace known for remarkably airy, lace-like Bengali gold craftsmanship.',
      history:
          'Created by master karigars of Kolkata’s historic Bowbazar workshops renowned for razor-fine piercing and wirework.',
      culturalSignificance:
          'A treasured family heirloom symbolizing poetic grace, artistry, and enduring legacy.',
      traditionalUsage:
          'Paired with red Banarasi or Baluchari sarees during Bengali weddings and Durga Puja.',
      accentColor: Color(0xFFB08427),
      icon: Icons.diamond_outlined,
      imagePath: 'assets/images/kolkata_gold_sitahar.jpg',
    ),
  ];

  static const List<RegionalCollection> regionalCollections = [
    RegionalCollection(
      id: 'tamil_nadu',
      region: 'Tamil Nadu',
      tagline: 'Thanjavur Temple Gold',
      specialty: 'Sculpted deity & Kemp motifs',
      accentColor: Color(0xFFB08427),
      icon: Icons.temple_hindu_outlined,
    ),
    RegionalCollection(
      id: 'kerala',
      region: 'Kerala',
      tagline: 'Malabar Palakka & Kasumala',
      specialty: 'Emerald leaf & gold coin work',
      accentColor: Color(0xFF1E7B4F),
      icon: Icons.eco_outlined,
    ),
    RegionalCollection(
      id: 'karnataka',
      region: 'Karnataka',
      tagline: 'Mysore & Kodava Heritage',
      specialty: 'Jomale beads & Manga Mala',
      accentColor: Color(0xFF8C4E2B),
      icon: Icons.spa_outlined,
    ),
    RegionalCollection(
      id: 'andhra_pradesh',
      region: 'Andhra Pradesh',
      tagline: 'Nakshi Haram & Vaddanam',
      specialty: 'High-relief peacock sculpting',
      accentColor: Color(0xFF9B1B30),
      icon: Icons.wb_sunny_outlined,
    ),
    RegionalCollection(
      id: 'rajasthan',
      region: 'Rajasthan',
      tagline: 'Jaipur Kundan & Meenakari',
      specialty: 'Royal enamelled bridal sets',
      accentColor: Color(0xFF7A1E2C),
      icon: Icons.fort_outlined,
    ),
    RegionalCollection(
      id: 'gujarat',
      region: 'Gujarat',
      tagline: 'Kutch & Jadau Bridal',
      specialty: 'Statement silver & Polki work',
      accentColor: Color(0xFF287C82),
      icon: Icons.auto_awesome_outlined,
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
      id: 'west_bengal',
      region: 'West Bengal',
      tagline: 'Kolkata Filigree & Shankha',
      specialty: 'Lace-fine gold & bridal bangles',
      accentColor: Color(0xFF6B1D2A),
      icon: Icons.workspace_premium_outlined,
    ),
  ];

  static const List<QuizQuestion> quizQuestions = [
    // Mode 1: Multiple-Choice Heritage Quiz
    QuizQuestion(
      id: 'q_mcq_1',
      mode: 'heritage_mcq',
      craftId: 'kundan',
      question: 'Which material acts as the inner core inside hollow Kundan frames?',
      options: ['Resin', 'Natural Lac', 'Wax', 'Copper wire'],
      correctIndex: 1,
      explanation: 'Paadh fills hollow Kundan frames with natural lac to support gemstone setting.',
    ),
    QuizQuestion(
      id: 'q_mcq_2',
      mode: 'heritage_mcq',
      craftId: 'temple',
      question: 'Temple jewellery is historically associated with which classical art form?',
      options: ['Kathak', 'Bharatanatyam', 'Manipuri', 'Chhau'],
      correctIndex: 1,
      explanation: 'South Indian temple jewellery traditionally adorns deities and Bharatanatyam dancers.',
    ),
    QuizQuestion(
      id: 'q_mcq_3',
      mode: 'heritage_mcq',
      craftId: 'meenakari',
      question: 'What creates the bright colors in traditional Jaipur Meenakari?',
      options: ['Acrylic paint', 'Lacquer dye', 'Fused mineral enamel glass', 'Fabric pigment'],
      correctIndex: 2,
      explanation: 'Powdered mineral oxide enamels are kiln-fired layer by layer onto engraved metal.',
    ),
    QuizQuestion(
      id: 'q_mcq_4',
      mode: 'heritage_mcq',
      craftId: 'filigree',
      question: 'What does "Tarakasi" literally refer to in Odisha silver craftsmanship?',
      options: ['Stone carving', 'Fine wire work', 'Coin stamping', 'Gold plating'],
      correctIndex: 1,
      explanation: 'Tarakasi twists hair-thin 92.5% silver wires into intricate botanical and lotus lacework.',
    ),
    QuizQuestion(
      id: 'q_mcq_5',
      mode: 'heritage_mcq',
      craftId: 'kundan',
      question: 'How many traditional bridal adornments make up "Solah Shringar"?',
      options: ['Eight', 'Twelve', 'Sixteen', 'Twenty-one'],
      correctIndex: 2,
      explanation: 'Solah literally means sixteen, honoring the classic bridal adornment tradition.',
    ),

    // Mode 2: Identify the Jewellery (genuine local museum photos)
    QuizQuestion(
      id: 'q_id_1',
      mode: 'identify_jewellery',
      craftId: 'kundan',
      question: 'Identify this museum necklace featuring uncut stones and pearl drops:',
      options: ['Cuttack Tarakasi Choker', 'Jaipur Kundan Bridal Haar', 'Kerala Kasumala', 'Coorg Jomale'],
      correctIndex: 1,
      imagePath: 'assets/images/jaipur_kundan_haar.jpg',
      explanation: 'This is a Kundan necklace set with uncut gemstones, pearl drops, and enamel backing.',
    ),
    QuizQuestion(
      id: 'q_id_2',
      mode: 'identify_jewellery',
      craftId: 'meenakari',
      question: 'Which traditional bell-shaped earring style is shown here?',
      options: ['Jhumka Earrings', 'Arsi Ring', 'Maang Tikka', 'Oddiyanam'],
      correctIndex: 0,
      imagePath: 'assets/images/royal_meenakari_jhumka.jpg',
      explanation: 'These classic gold bell earrings with dangling pearl drops are traditional Jhumkas.',
    ),
    QuizQuestion(
      id: 'q_id_3',
      mode: 'identify_jewellery',
      craftId: 'temple',
      question: 'What type of traditional South Indian ornament is pictured below?',
      options: ['Hair Comb', 'Waist Belt (Oddiyanam)', 'Ankle Cuff', 'Nose Ring'],
      correctIndex: 1,
      imagePath: 'assets/images/thanjavur_oddiyanam.jpg',
      explanation: 'This ornate gold and ruby waist belt is a traditional Tamil Oddiyanam.',
    ),
    QuizQuestion(
      id: 'q_id_4',
      mode: 'identify_jewellery',
      craftId: 'kundan',
      question: 'Which bridal ornament is worn on the forehead or hair parting?',
      options: ['Maang Tikka / Head Ornament', 'Payal Anklet', 'Bangle Kada', 'Sitahar'],
      correctIndex: 0,
      imagePath: 'assets/images/bikaneri_polki_tikka.jpg',
      explanation: 'This gold, ruby, and emerald ornament with dangling pearl drops is a classic head ornament.',
    ),
    QuizQuestion(
      id: 'q_id_5',
      mode: 'identify_jewellery',
      craftId: 'filigree',
      question: 'Which heirloom wrist ornament is shown in this photograph?',
      options: ['Kamarbandh', 'Heritage Kada Bangle', 'Jomale Necklace', 'Chandbali'],
      correctIndex: 1,
      imagePath: 'assets/images/jaipur_meenakari_kada.jpg',
      explanation: 'This sculpted 19th-century gold Kada with sapphires is a classic Indian bangle.',
    ),

    // Mode 3: Regional Jewellery Questions
    QuizQuestion(
      id: 'q_reg_1',
      mode: 'regional_quiz',
      craftId: 'temple',
      question: 'The lush green leaf-shaped Palakka Mala belongs to which Indian state?',
      options: ['Rajasthan', 'Kerala', 'Odisha', 'Gujarat'],
      correctIndex: 1,
      explanation: 'Malabar Palakka Malas are iconic Kerala heirlooms worn with ivory Kasavu sarees.',
    ),
    QuizQuestion(
      id: 'q_reg_2',
      mode: 'regional_quiz',
      craftId: 'temple',
      question: 'Which region is famed for the Kodava Jomale bead necklace?',
      options: ['West Bengal', 'Karnataka', 'Tamil Nadu', 'Assam'],
      correctIndex: 1,
      explanation: 'The Jomale necklace is crafted by hereditary artisans in Kodagu (Coorg), Karnataka.',
    ),
    QuizQuestion(
      id: 'q_reg_3',
      mode: 'regional_quiz',
      craftId: 'temple',
      question: 'High-relief Nakshi Mango Harams and Peacock Vaddanams originate from:',
      options: ['Andhra Pradesh', 'Punjab', 'Himachal Pradesh', 'Goa'],
      correctIndex: 0,
      explanation: 'Andhra Pradesh goldsmiths perfected deep-relief Nakshi sculpting during the Vijayanagara era.',
    ),
    QuizQuestion(
      id: 'q_reg_4',
      mode: 'regional_quiz',
      craftId: 'filigree',
      question: 'Where is the GI-tagged silver filigree craft Tarakasi produced?',
      options: ['Jaipur, Rajasthan', 'Cuttack, Odisha', 'Mysuru, Karnataka', 'Thrissur, Kerala'],
      correctIndex: 1,
      explanation: 'Cuttack in Odisha is India’s historic hub for delicate Tarakasi silver filigree.',
    ),
    QuizQuestion(
      id: 'q_reg_5',
      mode: 'regional_quiz',
      craftId: 'filigree',
      question: 'Which state celebrates the bridal Shankha-Pola conch and coral bangle trio?',
      options: ['Gujarat', 'West Bengal', 'Tamil Nadu', 'Rajasthan'],
      correctIndex: 1,
      explanation: 'Shankha (white conch) and Pola (red coral) bangles paired with gold churs are iconic in West Bengal.',
    ),
  ];

  List<JewelleryCategory> getJewelleryCategories() => jewelleryCategories;

  JewelleryCategory? findCategoryById(String id) {
    for (final category in jewelleryCategories) {
      if (category.id == id) return category;
    }
    return null;
  }

  List<JewelleryPiece> getPiecesByCategoryId(String categoryId) {
    return featuredPieces
        .where((piece) => piece.categoryId == categoryId)
        .toList();
  }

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
          piece.origin.toLowerCase().contains(normalized) ||
          piece.material.toLowerCase().contains(normalized) ||
          piece.history.toLowerCase().contains(normalized) ||
          piece.culturalSignificance.toLowerCase().contains(normalized) ||
          piece.traditionalUsage.toLowerCase().contains(normalized) ||
          piece.category.toLowerCase().contains(normalized) ||
          piece.categoryId.toLowerCase().contains(normalized) ||
          piece.metalLabel.toLowerCase().contains(normalized) ||
          piece.gemstoneLabel.toLowerCase().contains(normalized) ||
          piece.description.toLowerCase().contains(normalized);
    }).toList();
  }

  List<QuizQuestion> getQuizQuestions({String? mode}) {
    if (mode == null) return quizQuestions;
    return quizQuestions.where((q) => q.mode == mode).toList();
  }
}
