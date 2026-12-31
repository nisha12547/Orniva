class JewelleryDesign {
  const JewelleryDesign({
    required this.id,
    required this.name,
    required this.pieceType,
    required this.craftStyle,
    required this.metalId,
    required this.gemstoneId,
    required this.motif,
    required this.notes,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String pieceType;
  final String craftStyle;
  final String metalId;
  final String gemstoneId;
  final String motif;
  final String notes;
  final DateTime createdAt;

  JewelleryDesign copyWith({
    String? id,
    String? name,
    String? pieceType,
    String? craftStyle,
    String? metalId,
    String? gemstoneId,
    String? motif,
    String? notes,
    DateTime? createdAt,
  }) {
    return JewelleryDesign(
      id: id ?? this.id,
      name: name ?? this.name,
      pieceType: pieceType ?? this.pieceType,
      craftStyle: craftStyle ?? this.craftStyle,
      metalId: metalId ?? this.metalId,
      gemstoneId: gemstoneId ?? this.gemstoneId,
      motif: motif ?? this.motif,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pieceType': pieceType,
      'craftStyle': craftStyle,
      'metalId': metalId,
      'gemstoneId': gemstoneId,
      'motif': motif,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory JewelleryDesign.fromJson(Map<String, dynamic> json) {
    return JewelleryDesign(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled Design',
      pieceType: json['pieceType'] as String? ?? 'Necklace',
      craftStyle: json['craftStyle'] as String? ?? 'Kundan',
      metalId: json['metalId'] as String? ?? 'gold_22k',
      gemstoneId: json['gemstoneId'] as String? ?? 'ruby',
      motif: json['motif'] as String? ?? 'Lotus',
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
