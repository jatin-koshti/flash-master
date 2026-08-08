class StudySession {
  final String id;
  final String? categoryId;
  final int totalCards;
  final int correctCards;
  final int durationSeconds;
  final DateTime completedAt;

  StudySession({
    required this.id,
    this.categoryId,
    required this.totalCards,
    required this.correctCards,
    required this.durationSeconds,
    DateTime? completedAt,
  }) : completedAt = completedAt ?? DateTime.now();

  double get scorePercentage =>
      totalCards == 0 ? 0.0 : (correctCards / totalCards) * 100.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'totalCards': totalCards,
      'correctCards': correctCards,
      'durationSeconds': durationSeconds,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String?,
      totalCards: map['totalCards'] as int,
      correctCards: map['correctCards'] as int,
      durationSeconds: map['durationSeconds'] as int,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : DateTime.now(),
    );
  }
}
