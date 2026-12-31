class JewelleryCraft {
  const JewelleryCraft({
    required this.id,
    required this.name,
    required this.origin,
    required this.era,
    required this.summary,
    required this.materials,
    required this.techniques,
    required this.signaturePieces,
  });

  final String id;
  final String name;
  final String origin;
  final String era;
  final String summary;
  final List<String> materials;
  final List<String> techniques;
  final List<String> signaturePieces;
}
