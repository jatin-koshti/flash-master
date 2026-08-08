import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/flashcard_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/stat_card_widget.dart';
import '../widgets/sync_status_badge.dart';
import 'card_editor_screen.dart';
import 'card_list_screen.dart';
import 'categories_screen.dart';
import 'quiz_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<FlashcardProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('FlashMaster'),
            Text(
              'Smart Flashcard Quiz',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
        ),
        actions: [
          SyncStatusBadge(
            status: provider.syncStatus,
            onTap: () async {
              final success = await provider.syncWithCloud();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Firebase Sync Completed Successfully!'
                          : 'Sync Failed: Stored Offline locally.',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () => themeProvider.toggleTheme(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.loadData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dashboard Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: StatCardWidget(
                            title: 'Total Cards',
                            value: '${provider.totalCardsCount}',
                            subtitle: 'Library',
                            icon: Icons.style_rounded,
                            color: Colors.indigo,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CardListScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCardWidget(
                            title: 'Mastered',
                            value: '${provider.masteredCardsCount}',
                            subtitle:
                                '${provider.overallMasteryRate.toStringAsFixed(0)}% Rate',
                            icon: Icons.workspace_premium_rounded,
                            color: Colors.teal,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const StatsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Quick Start Quiz Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.primary.withAlpha(200),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withAlpha(60),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ready for a Quiz Session?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            provider.selectedCategoryId == null
                                ? 'Study all ${provider.totalCardsCount} flashcards now'
                                : 'Study ${provider.filteredFlashcards.length} cards in selected category',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: theme.colorScheme.primary,
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Start Quiz Now'),
                            onPressed: provider.filteredFlashcards.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => QuizScreen(
                                          cards: provider.filteredFlashcards,
                                          categoryId:
                                              provider.selectedCategoryId,
                                        ),
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Decks / Categories Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Decks & Categories',
                          style: theme.textTheme.titleLarge,
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CategoriesScreen(),
                              ),
                            );
                          },
                          child: const Text('Manage Decks'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Category filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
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
                              isSelected:
                                  provider.selectedCategoryId == cat.id,
                              count: provider.getCardsCountForCategory(cat.id),
                              onTap: () =>
                                  provider.setSelectedCategory(cat.id),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Quick Cards Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Flashcards (${provider.filteredFlashcards.length})',
                          style: theme.textTheme.titleLarge,
                        ),
                        IconButton(
                          icon: const Icon(Icons.search_rounded),
                          tooltip: 'Search & Filter',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CardListScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Flashcards List Preview
                    if (provider.filteredFlashcards.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            Icon(
                              Icons.style_outlined,
                              size: 48,
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withAlpha(100),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No flashcards found in this category.',
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Create First Card'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CardEditorScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.filteredFlashcards.take(5).length,
                        itemBuilder: (context, index) {
                          final card = provider.filteredFlashcards[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Text(
                                card.question,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  card.answer,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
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
                                  const Icon(
                                      Icons.chevron_right_rounded),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CardEditorScreen(
                                      flashcard: card,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),

                    if (provider.filteredFlashcards.length > 5)
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CardListScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'View All ${provider.filteredFlashcards.length} Cards',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CardListScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_rounded),
            label: 'Flashcards',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_rounded),
            label: 'Decks',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Card'),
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
