import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/flashcard_provider.dart';
import '../widgets/stat_card_widget.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<FlashcardProvider>(context);

    final totalCards = provider.totalCardsCount;
    final masteredCards = provider.masteredCardsCount;
    final learningCards = provider.learningCardsCount;
    final masteryRate = provider.overallMasteryRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Analytics & Progress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mastery Progress Header Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Circular progress indicator
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: masteryRate / 100.0,
                          strokeWidth: 9,
                          backgroundColor: Colors.teal.withAlpha(30),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.teal),
                        ),
                        Center(
                          child: Text(
                            '${masteryRate.toStringAsFixed(0)}%',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: Colors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overall Mastery',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$masteredCards of $totalCards flashcards mastered',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          masteryRate >= 80
                              ? '🏆 Excellent Progress!'
                              : (masteryRate >= 50
                                  ? '📈 Good Effort! Keep practicing.'
                                  : '💪 Getting Started!'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Stat Cards Grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatCardWidget(
                  title: 'Mastered Cards',
                  value: '$masteredCards',
                  subtitle: 'Completed',
                  icon: Icons.workspace_premium_rounded,
                  color: Colors.teal,
                ),
                StatCardWidget(
                  title: 'In Learning',
                  value: '$learningCards',
                  subtitle: 'Review Queue',
                  icon: Icons.auto_graph_rounded,
                  color: Colors.orange,
                ),
                StatCardWidget(
                  title: 'Total Cards',
                  value: '$totalCards',
                  subtitle: 'Database',
                  icon: Icons.style_rounded,
                  color: Colors.indigo,
                ),
                StatCardWidget(
                  title: 'Favorites',
                  value: '${provider.favoritesCount}',
                  subtitle: 'Starred',
                  icon: Icons.star_rounded,
                  color: Colors.amber,
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Category Progress Breakdown
            Text(
              'Progress by Category',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            ...provider.categories.map((Category cat) {
              final catCardsCount = provider.getCardsCountForCategory(cat.id);
              final catMastery = provider.getMasteryRateForCategory(cat.id);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(cat.iconData, color: cat.color, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              cat.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${catMastery.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: cat.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: catMastery / 100.0,
                        backgroundColor: cat.color.withAlpha(30),
                        valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$catCardsCount cards in deck',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Recent Quiz Sessions History
            Text(
              'Recent Study Sessions (${provider.studySessions.length})',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            if (provider.studySessions.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: Text(
                    'No study sessions recorded yet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.studySessions.take(5).length,
                itemBuilder: (context, index) {
                  final session = provider.studySessions[index];
                  final accuracy = session.scorePercentage;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: accuracy >= 70
                            ? Colors.teal.withAlpha(30)
                            : Colors.orange.withAlpha(30),
                        child: Icon(
                          accuracy >= 70 ? Icons.check : Icons.refresh,
                          color: accuracy >= 70 ? Colors.teal : Colors.orange,
                        ),
                      ),
                      title: Text(
                        'Quiz Session (${session.correctCards}/${session.totalCards} Correct)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Completed in ${session.durationSeconds}s on ${session.completedAt.toString().substring(0, 16)}',
                      ),
                      trailing: Text(
                        '${accuracy.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: accuracy >= 70 ? Colors.teal : Colors.orange,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
