import 'dart:async';
import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';
import '../widgets/flip_card_widget.dart';

class QuizScreen extends StatefulWidget {
  final List<Flashcard> cards;
  final String? categoryId;

  const QuizScreen({
    super.key,
    required this.cards,
    this.categoryId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  bool _showAnswer = false;
  int _correctCount = 0;

  Timer? _timer;
  int _durationSeconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _durationSeconds++;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextCard() {
    if (_currentIndex < widget.cards.length - 1) {
      setState(() {
        _currentIndex++;
        _showAnswer = false;
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _previousCard() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _showAnswer = false;
      });
    }
  }

  void _toggleShowAnswer() {
    setState(() {
      _showAnswer = !_showAnswer;
    });
  }

  void _rateAnswer(bool gotIt) async {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    final card = widget.cards[_currentIndex];

    await provider.recordReview(card.id, gotIt);

    setState(() {
      if (gotIt) _correctCount++;
    });

    _nextCard();
  }

  void _showCompletionDialog() {
    _timer?.cancel();
    final provider = Provider.of<FlashcardProvider>(context, listen: false);

    // Save session in SQLite
    provider.recordStudySession(
      categoryId: widget.categoryId,
      totalCards: widget.cards.length,
      correctCards: _correctCount,
      durationSeconds: _durationSeconds,
    );

    final scorePercent = widget.cards.isEmpty
        ? 0.0
        : (_correctCount / widget.cards.length) * 100.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 56,
                color: Colors.amber,
              ),
              SizedBox(height: 12),
              Text(
                'Session Complete!',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Great job practicing!',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Score', style: TextStyle(fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '${scorePercent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Correct', style: TextStyle(fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '$_correctCount / ${widget.cards.length}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Time', style: TextStyle(fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '${_durationSeconds}s',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go home
              },
              child: const Text('Home Dashboard'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _currentIndex = 0;
                  _showAnswer = false;
                  _correctCount = 0;
                  _durationSeconds = 0;
                });
                _startTimer();
              },
              child: const Text('Restart Quiz'),
            ),
          ],
        );
      },
    );
  }

  Category? _getCategoryForCard(Flashcard card, List<Category> categories) {
    try {
      return categories.firstWhere((cat) => cat.id == card.categoryId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<FlashcardProvider>(context);

    if (widget.cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Mode')),
        body: const Center(child: Text('No flashcards available for quiz.')),
      );
    }

    final currentCard = widget.cards[_currentIndex];
    final category = _getCategoryForCard(currentCard, provider.categories);
    final progress = (_currentIndex + 1) / widget.cards.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz (${_currentIndex + 1}/${widget.cards.length})'),
        actions: [
          IconButton(
            icon: Icon(
              currentCard.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: currentCard.isFavorite ? Colors.amber : null,
            ),
            onPressed: () => provider.toggleFavorite(currentCard.id),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Linear Progress Indicator
            LinearProgressIndicator(
              value: progress,
              backgroundColor: theme.colorScheme.primary.withAlpha(30),
              valueColor:
                  AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              minHeight: 6,
            ),

            const SizedBox(height: 12),

            // Top Status Bar: Category & Timer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Card ${_currentIndex + 1} of ${widget.cards.length}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${_durationSeconds}s',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 3D Flip Card Widget
            Expanded(
              child: Center(
                child: FlipCardWidget(
                  flashcard: currentCard,
                  category: category,
                  showAnswer: _showAnswer,
                  onFlip: _toggleShowAnswer,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Core Action Buttons Required by Task 1: "Show Answer" button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: _showAnswer
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.primary,
                ),
                icon: const Icon(Icons.flip_rounded),
                label: Text(_showAnswer ? 'Hide Answer' : 'Show Answer'),
                onPressed: _toggleShowAnswer,
              ),
            ),

            const SizedBox(height: 12),

            // Self Assessment Rating Buttons ("Needs Review" / "Got It!")
            if (_showAnswer)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange.shade800,
                          side: BorderSide(color: Colors.orange.shade400),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded),
                        label: const Text('Needs Review'),
                        onPressed: () => _rateAnswer(false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Got It!'),
                        onPressed: () => _rateAnswer(true),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Core Navigation Buttons Required by Task 1: "Previous" and "Next"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.cardTheme.color,
                      foregroundColor: theme.textTheme.bodyLarge?.color,
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                    onPressed: _currentIndex > 0 ? _previousCard : null,
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.cardTheme.color,
                      foregroundColor: theme.textTheme.bodyLarge?.color,
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      _currentIndex < widget.cards.length - 1 ? 'Next' : 'Finish',
                    ),
                    onPressed: _nextCard,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
