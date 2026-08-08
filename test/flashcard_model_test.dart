import 'package:flutter_test/flutter_test.dart';
import 'package:flashmaster/models/flashcard.dart';

void main() {
  group('Flashcard Model Tests', () {
    test('Flashcard toMap and fromMap serialization', () {
      final card = Flashcard(
        id: 'test_id_1',
        question: 'What is Dart?',
        answer: 'A client-optimized programming language for multi-platform apps.',
        categoryId: 'cat_flutter',
        difficulty: 'Easy',
        isFavorite: true,
        masteryLevel: 75,
        timesReviewed: 4,
        timesCorrect: 3,
      );

      final map = card.toMap();

      expect(map['id'], equals('test_id_1'));
      expect(map['question'], equals('What is Dart?'));
      expect(map['isFavorite'], equals(1));

      final restoredCard = Flashcard.fromMap(map);

      expect(restoredCard.id, equals(card.id));
      expect(restoredCard.question, equals(card.question));
      expect(restoredCard.answer, equals(card.answer));
      expect(restoredCard.isFavorite, isTrue);
      expect(restoredCard.masteryLevel, equals(75));
    });

    test('Accuracy rate computation', () {
      final card = Flashcard(
        id: 'test_2',
        question: 'Q',
        answer: 'A',
        categoryId: 'cat_1',
        timesReviewed: 10,
        timesCorrect: 8,
      );

      expect(card.accuracyRate, equals(80.0));
    });

    test('Mastery status check', () {
      final cardMastered = Flashcard(
        id: 'test_3',
        question: 'Q',
        answer: 'A',
        categoryId: 'cat_1',
        masteryLevel: 85,
      );

      final cardUnmastered = Flashcard(
        id: 'test_4',
        question: 'Q',
        answer: 'A',
        categoryId: 'cat_1',
        masteryLevel: 40,
      );

      expect(cardMastered.isMastered, isTrue);
      expect(cardUnmastered.isMastered, isFalse);
    });
  });
}
