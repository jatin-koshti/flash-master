import '../models/category.dart';
import '../models/flashcard.dart';

class AppConstants {
  static const String appName = 'FlashMaster';
  static const String appTagline = 'Simple Flashcards';

  static final List<Category> defaultCategories = [
    Category(
      id: 'cat_math',
      name: 'Basic Math',
      colorValue: 0xFF2196F3, // Colors.blue
      iconName: 'calculate',
    ),
    Category(
      id: 'cat_science',
      name: 'Basic Science',
      colorValue: 0xFF4CAF50, // Colors.green
      iconName: 'science',
    ),
  ];

  static final List<Flashcard> defaultFlashcards = [
    Flashcard(
      id: 'fc_1',
      question: 'What is 2 + 2?',
      answer: '4',
      categoryId: 'cat_math',
      difficulty: 'Easy',
      isFavorite: true,
      masteryLevel: 100,
      timesReviewed: 5,
      timesCorrect: 5,
    ),
    Flashcard(
      id: 'fc_2',
      question: 'What is 5 x 5?',
      answer: '25',
      categoryId: 'cat_math',
      difficulty: 'Easy',
      masteryLevel: 80,
      timesReviewed: 3,
      timesCorrect: 2,
    ),
    Flashcard(
      id: 'fc_3',
      question: 'What color is the sky on a clear day?',
      answer: 'Blue',
      categoryId: 'cat_science',
      difficulty: 'Easy',
      isFavorite: true,
      masteryLevel: 90,
      timesReviewed: 10,
      timesCorrect: 9,
    ),
    Flashcard(
      id: 'fc_4',
      question: 'What do plants need to grow?',
      answer: 'Sunlight and water',
      categoryId: 'cat_science',
      difficulty: 'Easy',
      masteryLevel: 80,
      timesReviewed: 2,
      timesCorrect: 1,
    ),
  ];
}
