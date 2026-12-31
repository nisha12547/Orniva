import 'dart:convert';

enum QuizMode {
  mcq('heritage_mcq', 'Heritage Quiz', 'Multiple-choice questions on crafts, materials, and history.'),
  identify('identify_jewellery', 'Identify the Jewellery', 'Recognise genuine traditional Indian pieces from photographs.'),
  regional('regional_quiz', 'Regional Traditions', 'Match iconic ornaments to their Indian states and regions.');

  const QuizMode(this.id, this.title, this.subtitle);

  final String id;
  final String title;
  final String subtitle;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.craftId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.mode = 'heritage_mcq',
    this.imagePath,
  });

  final String id;
  final String craftId;
  final String mode;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? imagePath;

  Map<String, Object?> toSqlMap() {
    return {
      'id': id,
      'mode': mode,
      'craft_id': craftId,
      'question': question,
      'options_json': jsonEncode(options),
      'correct_index': correctIndex,
      'explanation': explanation,
      'image_path': imagePath,
    };
  }

  factory QuizQuestion.fromSqlMap(Map<String, Object?> row) {
    final decoded = jsonDecode(row['options_json'] as String? ?? '[]');
    final options = decoded is List ? decoded.map((e) => e.toString()).toList() : <String>[];
    return QuizQuestion(
      id: row['id'] as String? ?? '',
      craftId: row['craft_id'] as String? ?? 'kundan',
      mode: row['mode'] as String? ?? 'heritage_mcq',
      question: row['question'] as String? ?? '',
      options: options,
      correctIndex: (row['correct_index'] as int?) ?? 0,
      explanation: row['explanation'] as String? ?? '',
      imagePath: row['image_path'] as String?,
    );
  }
}

class QuizResultRecord {
  const QuizResultRecord({
    required this.id,
    required this.mode,
    required this.score,
    required this.total,
    required this.completedAt,
  });

  final String id;
  final String mode;
  final int score;
  final int total;
  final DateTime completedAt;

  Map<String, Object?> toSqlMap() {
    return {
      'id': id,
      'mode': mode,
      'score': score,
      'total': total,
      'completed_at': completedAt.toIso8601String(),
    };
  }

  factory QuizResultRecord.fromSqlMap(Map<String, Object?> row) {
    return QuizResultRecord(
      id: row['id'] as String? ?? '',
      mode: row['mode'] as String? ?? 'heritage_mcq',
      score: (row['score'] as int?) ?? 0,
      total: (row['total'] as int?) ?? 1,
      completedAt: DateTime.tryParse(row['completed_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
