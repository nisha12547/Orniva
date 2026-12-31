import 'dart:convert';

/// Custom jewellery design concept with full customisation details stored offline in SQLite.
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
    this.beadId = 'pearl',
    this.pendant = 'Lotus Drop',
    this.pattern = 'Smooth',
    this.decorations = const ['Sparkles'],
    this._updatedAt,
  });

  final String id;
  final String name;
  final String pieceType;
  final String craftStyle;
  final String metalId;
  final String gemstoneId;
  final String beadId;
  final String pendant;
  final String pattern;
  final List<String> decorations;
  final String motif;
  final String notes;
  final DateTime createdAt;
  final DateTime? _updatedAt;

  DateTime get updatedAt => _updatedAt ?? createdAt;

  JewelleryDesign copyWith({
    String? id,
    String? name,
    String? pieceType,
    String? craftStyle,
    String? metalId,
    String? gemstoneId,
    String? beadId,
    String? pendant,
    String? pattern,
    List<String>? decorations,
    String? motif,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JewelleryDesign(
      id: id ?? this.id,
      name: name ?? this.name,
      pieceType: pieceType ?? this.pieceType,
      craftStyle: craftStyle ?? this.craftStyle,
      metalId: metalId ?? this.metalId,
      gemstoneId: gemstoneId ?? this.gemstoneId,
      beadId: beadId ?? this.beadId,
      pendant: pendant ?? this.pendant,
      pattern: pattern ?? this.pattern,
      decorations: decorations ?? List<String>.from(this.decorations),
      motif: motif ?? this.motif,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? _updatedAt,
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
      'beadId': beadId,
      'pendant': pendant,
      'pattern': pattern,
      'decorations': decorations,
      'motif': motif,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory JewelleryDesign.fromJson(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    final updated = DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? created;
    final rawDecor = json['decorations'];
    final decor = rawDecor is List
        ? rawDecor.map((e) => e.toString()).toList()
        : const <String>['Sparkles'];

    return JewelleryDesign(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled Design',
      pieceType: json['pieceType'] as String? ?? 'Necklace',
      craftStyle: json['craftStyle'] as String? ?? 'Kundan',
      metalId: json['metalId'] as String? ?? 'gold_22k',
      gemstoneId: json['gemstoneId'] as String? ?? 'ruby',
      beadId: json['beadId'] as String? ?? 'pearl',
      pendant: json['pendant'] as String? ?? 'Lotus Drop',
      pattern: json['pattern'] as String? ?? 'Smooth',
      decorations: decor,
      motif: json['motif'] as String? ?? 'Lotus',
      notes: json['notes'] as String? ?? '',
      createdAt: created,
      updatedAt: updated,
    );
  }

  Map<String, Object?> toSqlMap() {
    return {
      'id': id,
      'name': name,
      'piece_type': pieceType,
      'craft_style': craftStyle,
      'metal_id': metalId,
      'gemstone_id': gemstoneId,
      'bead_id': beadId,
      'pendant': pendant,
      'pattern': pattern,
      'decorations_json': jsonEncode(decorations),
      'motif': motif,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory JewelleryDesign.fromSqlMap(Map<String, Object?> row) {
    final created =
        DateTime.tryParse(row['created_at'] as String? ?? '') ?? DateTime.now();
    final updated = DateTime.tryParse(row['updated_at'] as String? ?? '') ?? created;
    List<String> decor = const ['Sparkles'];
    final rawDecor = row['decorations_json'] as String?;
    if (rawDecor != null && rawDecor.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawDecor);
        if (decoded is List) {
          decor = decoded.map((e) => e.toString()).toList();
        }
      } on FormatException {
        decor = const [];
      }
    }

    return JewelleryDesign(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? 'Untitled Design',
      pieceType: row['piece_type'] as String? ?? 'Necklace',
      craftStyle: row['craft_style'] as String? ?? 'Kundan',
      metalId: row['metal_id'] as String? ?? 'gold_22k',
      gemstoneId: row['gemstone_id'] as String? ?? 'ruby',
      beadId: row['bead_id'] as String? ?? 'pearl',
      pendant: row['pendant'] as String? ?? 'Lotus Drop',
      pattern: row['pattern'] as String? ?? 'Smooth',
      decorations: decor,
      motif: row['motif'] as String? ?? 'Lotus',
      notes: row['notes'] as String? ?? '',
      createdAt: created,
      updatedAt: updated,
    );
  }
}
