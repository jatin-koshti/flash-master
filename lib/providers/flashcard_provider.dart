import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';
import '../models/flashcard.dart';
import '../models/study_session.dart';
import '../services/database_helper.dart';
import '../services/firebase_service.dart';

class FlashcardProvider extends ChangeNotifier {
  List<Flashcard> _flashcards = [];
  List<Category> _categories = [];
  List<StudySession> _studySessions = [];

  bool _isLoading = false;
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showFavoritesOnly = false;

  final FirebaseSyncService _syncService = FirebaseSyncService();

  List<Category> get categories => List.unmodifiable(_categories);
  List<StudySession> get studySessions => List.unmodifiable(_studySessions);

  bool get isLoading => _isLoading;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get showFavoritesOnly => _showFavoritesOnly;
  SyncStatus get syncStatus => _syncService.currentStatus;

  List<Flashcard> get allFlashcards => List.unmodifiable(_flashcards);

  /// Filtered flashcards list based on selected category, search query, and favorites filter.
  List<Flashcard> get filteredFlashcards {
    return _flashcards.where((card) {
      final matchesCategory = _selectedCategoryId == null ||
          card.categoryId == _selectedCategoryId;
      final matchesFavorite = !_showFavoritesOnly || card.isFavorite;
      final matchesSearch = _searchQuery.isEmpty ||
          card.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          card.answer.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesFavorite && matchesSearch;
    }).toList();
  }

  // --- STATS COMPUTATION ---

  int get totalCardsCount => _flashcards.length;

  int get masteredCardsCount =>
      _flashcards.where((c) => c.isMastered).length;

  int get learningCardsCount =>
      _flashcards.where((c) => !c.isMastered).length;

  int get favoritesCount =>
      _flashcards.where((c) => c.isFavorite).length;

  double get overallMasteryRate {
    if (_flashcards.isEmpty) return 0.0;
    final totalMastery =
        _flashcards.fold<int>(0, (sum, card) => sum + card.masteryLevel);
    return totalMastery / _flashcards.length;
  }

  int getCardsCountForCategory(String categoryId) {
    return _flashcards.where((c) => c.categoryId == categoryId).length;
  }

  double getMasteryRateForCategory(String categoryId) {
    final catCards =
        _flashcards.where((c) => c.categoryId == categoryId).toList();
    if (catCards.isEmpty) return 0.0;
    final total = catCards.fold<int>(0, (sum, card) => sum + card.masteryLevel);
    return total / catCards.length;
  }

  // --- INITIALIZATION ---

  FlashcardProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _categories = await DatabaseHelper.instance.getAllCategories();
    _flashcards = await DatabaseHelper.instance.getAllFlashcards();
    _studySessions = await DatabaseHelper.instance.getAllStudySessions();

    _isLoading = false;
    notifyListeners();
  }

  // --- FILTER SETTERS ---

  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleShowFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  // --- FLASHCARD ACTIONS ---

  Future<void> addFlashcard(Flashcard card) async {
    await DatabaseHelper.instance.insertFlashcard(card);
    await loadData();
  }

  Future<void> updateFlashcard(Flashcard card) async {
    await DatabaseHelper.instance.updateFlashcard(card);
    await loadData();
  }

  Future<void> deleteFlashcard(String id) async {
    await DatabaseHelper.instance.deleteFlashcard(id);
    await loadData();
  }

  Future<void> toggleFavorite(String id) async {
    final card = _flashcards.firstWhere((c) => c.id == id);
    await DatabaseHelper.instance.toggleFavorite(id, card.isFavorite);
    await loadData();
  }

  Future<void> recordReview(String id, bool gotIt) async {
    await DatabaseHelper.instance.updateMastery(id, gotIt);
    await loadData();
  }

  // --- CATEGORY ACTIONS ---

  Future<void> addCategory(Category category) async {
    await DatabaseHelper.instance.insertCategory(category);
    await loadData();
  }

  Future<void> updateCategory(Category category) async {
    await DatabaseHelper.instance.updateCategory(category);
    await loadData();
  }

  Future<void> deleteCategory(String id) async {
    if (_selectedCategoryId == id) {
      _selectedCategoryId = null;
    }
    await DatabaseHelper.instance.deleteCategory(id);
    await loadData();
  }

  // --- STUDY SESSIONS ---

  Future<void> recordStudySession({
    String? categoryId,
    required int totalCards,
    required int correctCards,
    required int durationSeconds,
  }) async {
    final session = StudySession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      categoryId: categoryId,
      totalCards: totalCards,
      correctCards: correctCards,
      durationSeconds: durationSeconds,
    );
    await DatabaseHelper.instance.insertStudySession(session);
    await loadData();
  }

  // --- CLOUD SYNC ---

  Future<bool> syncWithCloud() async {
    final success = await _syncService.syncData(
      flashcards: _flashcards,
      categories: _categories,
    );
    notifyListeners();
    return success;
  }
}
