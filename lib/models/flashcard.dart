class Flashcard {
  final String id;
  final String question;
  final String answer;
  final String categoryId;
  final String difficulty; // 'Easy', 'Medium', 'Hard'
  final bool isFavorite;
  final int masteryLevel; // 0 (Not learned) to 100 (Mastered)
  final int timesReviewed;
  final int timesCorrect;
  final DateTime createdAt;
  final DateTime? lastReviewedAt;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.categoryId,
    this.difficulty = 'Medium',
    this.isFavorite = false,
    this.masteryLevel = 0,
    this.timesReviewed = 0,
    this.timesCorrect = 0,
    DateTime? createdAt,
    this.lastReviewedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get accuracyRate =>
      timesReviewed == 0 ? 0.0 : (timesCorrect / timesReviewed) * 100.0;

  bool get isMastered => masteryLevel >= 80;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'categoryId': categoryId,
      'difficulty': difficulty,
      'isFavorite': isFavorite ? 1 : 0,
      'masteryLevel': masteryLevel,
      'timesReviewed': timesReviewed,
      'timesCorrect': timesCorrect,
      'createdAt': createdAt.toIso8601String(),
      'lastReviewedAt': lastReviewedAt?.toIso8601String(),
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] as String,
      question: map['question'] as String,
      answer: map['answer'] as String,
      categoryId: map['categoryId'] as String,
      difficulty: map['difficulty'] as String? ?? 'Medium',
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      masteryLevel: map['masteryLevel'] as int? ?? 0,
      timesReviewed: map['timesReviewed'] as int? ?? 0,
      timesCorrect: map['timesCorrect'] as int? ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      lastReviewedAt: map['lastReviewedAt'] != null
          ? DateTime.parse(map['lastReviewedAt'] as String)
          : null,
    );
  }

  Flashcard copyWith({
    String? id,
    String? question,
    String? answer,
    String? categoryId,
    String? difficulty,
    bool? isFavorite,
    int? masteryLevel,
    int? timesReviewed,
    int? timesCorrect,
    DateTime? createdAt,
    DateTime? lastReviewedAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      categoryId: categoryId ?? this.categoryId,
      difficulty: difficulty ?? this.difficulty,
      isFavorite: isFavorite ?? this.isFavorite,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      timesReviewed: timesReviewed ?? this.timesReviewed,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      createdAt: createdAt ?? this.createdAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }
}
