import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';
import '../widgets/category_chip.dart';
import 'card_editor_screen.dart';

class CardListScreen extends StatelessWidget {
  const CardListScreen({super.key});

  Category? _getCategoryForCard(Flashcard card, List<Category> categories) {
    try {
      return categories.firstWhere((cat) => cat.id == card.categoryId);
    } catch (_) {
      return null;
    }
  }

  void _confirmDelete(BuildContext context, Flashcard card) {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Flashcard'),
          content: Text(
            'Are you sure you want to delete "${card.question}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                provider.deleteFlashcard(card.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Flashcard deleted')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<FlashcardProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Flashcards'),
        actions: [
          IconButton(
            icon: Icon(
              provider.showFavoritesOnly
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: provider.showFavoritesOnly ? Colors.amber : null,
            ),
            tooltip: 'Filter Favorites',
            onPressed: () => provider.toggleShowFavoritesOnly(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar Input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search questions or answers...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: provider.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => provider.setSearchQuery(''),
                      )
                    : null,
              ),
              onChanged: (val) => provider.setSearchQuery(val),
            ),
          ),

          // Categories Filter Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                CategoryChip(
                  label: 'All Decks',
                  icon: Icons.folder_open_rounded,
                  color: theme.colorScheme.primary,
                  isSelected: provider.selectedCategoryId == null,
                  count: provider.totalCardsCount,
                  onTap: () => provider.setSelectedCategory(null),
                ),
                ...provider.categories.map((Category cat) {
                  return CategoryChip(
                    label: cat.name,
                    icon: cat.iconData,
                    color: cat.color,
                    isSelected: provider.selectedCategoryId == cat.id,
                    count: provider.getCardsCountForCategory(cat.id),
                    onTap: () => provider.setSelectedCategory(cat.id),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Flashcards List View
          Expanded(
            child: provider.filteredFlashcards.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: theme.textTheme.bodyMedium?.color
                              ?.withAlpha(100),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No flashcards match your filter.',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.filteredFlashcards.length,
                    itemBuilder: (context, index) {
                      final card = provider.filteredFlashcards[index];
                      final category =
                          _getCategoryForCard(card, provider.categories);
                      final catColor =
                          category?.color ?? theme.colorScheme.primary;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top badge bar
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: catColor.withAlpha(25),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          category?.iconData ??
                                              Icons.folder_rounded,
                                          size: 14,
                                          color: catColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          category?.name ?? 'General',
                                          style: TextStyle(
                                            color: catColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Row(
                                    children: [
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(4),
                                        icon: Icon(
                                          card.isFavorite
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          color: card.isFavorite
                                              ? Colors.amber
                                              : null,
                                        ),
                                        onPressed: () =>
                                            provider.toggleFavorite(card.id),
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(4),
                                        icon: const Icon(Icons.edit_rounded),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  CardEditorScreen(
                                                flashcard: card,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(4),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () =>
                                            _confirmDelete(context, card),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // Question Text
                              Text(
                                card.question,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              // Answer Text
                              Text(
                                card.answer,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: theme.textTheme.bodyMedium?.color,
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Card Footer Metrics
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Difficulty: ${card.difficulty}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    'Mastery: ${card.masteryLevel}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: card.isMastered
                                          ? Colors.teal
                                          : Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add_rounded),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CardEditorScreen()),
          );
        },
      ),
    );
  }
}
