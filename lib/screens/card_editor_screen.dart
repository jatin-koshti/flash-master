import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../providers/flashcard_provider.dart';
import 'categories_screen.dart';

class CardEditorScreen extends StatefulWidget {
  final Flashcard? flashcard;

  const CardEditorScreen({super.key, this.flashcard});

  @override
  State<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends State<CardEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _answerController;

  late String _selectedCategoryId;
  late String _selectedDifficulty;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _questionController =
        TextEditingController(text: widget.flashcard?.question ?? '');
    _answerController =
        TextEditingController(text: widget.flashcard?.answer ?? '');

    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    final defaultCat = provider.categories.isNotEmpty
        ? provider.categories.first.id
        : 'cat_flutter';

    _selectedCategoryId = widget.flashcard?.categoryId ?? defaultCat;
    _selectedDifficulty = widget.flashcard?.difficulty ?? 'Medium';
    _isFavorite = widget.flashcard?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _saveFlashcard() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<FlashcardProvider>(context, listen: false);

      if (widget.flashcard == null) {
        // Create new Flashcard
        final newCard = Flashcard(
          id: const Uuid().v4(),
          question: _questionController.text.trim(),
          answer: _answerController.text.trim(),
          categoryId: _selectedCategoryId,
          difficulty: _selectedDifficulty,
          isFavorite: _isFavorite,
        );
        await provider.addFlashcard(newCard);
      } else {
        // Update existing Flashcard
        final updatedCard = widget.flashcard!.copyWith(
          question: _questionController.text.trim(),
          answer: _answerController.text.trim(),
          categoryId: _selectedCategoryId,
          difficulty: _selectedDifficulty,
          isFavorite: _isFavorite,
        );
        await provider.updateFlashcard(updatedCard);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.flashcard == null
                  ? 'Flashcard created successfully!'
                  : 'Flashcard updated successfully!',
            ),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<FlashcardProvider>(context);

    final isEditing = widget.flashcard != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Flashcard' : 'Create New Flashcard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveFlashcard,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Question Input
              Text(
                'Question / Prompt',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _questionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter question text here...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a valid question.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Answer Input
              Text(
                'Answer / Explanation',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _answerController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Enter answer or explanation text...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a valid answer.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Category Select Dropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Deck / Category',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Deck'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CategoriesScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: provider.categories
                        .any((c) => c.id == _selectedCategoryId)
                    ? _selectedCategoryId
                    : (provider.categories.isNotEmpty
                        ? provider.categories.first.id
                        : null),
                decoration: const InputDecoration(),
                items: provider.categories.map<DropdownMenuItem<String>>((cat) {
                  return DropdownMenuItem<String>(
                    value: cat.id,
                    child: Row(
                      children: [
                        Icon(cat.iconData, color: cat.color, size: 20),
                        const SizedBox(width: 10),
                        Text(cat.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCategoryId = val;
                    });
                  }
                },
              ),

              const SizedBox(height: 24),

              // Difficulty Level Segmented Select
              Text(
                'Difficulty Level',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Easy',
                    label: Text('Easy'),
                    icon: Icon(Icons.sentiment_satisfied_rounded),
                  ),
                  ButtonSegment(
                    value: 'Medium',
                    label: Text('Medium'),
                    icon: Icon(Icons.sentiment_neutral_rounded),
                  ),
                  ButtonSegment(
                    value: 'Hard',
                    label: Text('Hard'),
                    icon: Icon(Icons.sentiment_dissatisfied_rounded),
                  ),
                ],
                selected: {_selectedDifficulty},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedDifficulty = newSelection.first;
                  });
                },
              ),

              const SizedBox(height: 24),

              // Favorite Toggle Switch
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Mark as Favorite Starred Card',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Access quickly from favorites filter'),
                value: _isFavorite,
                activeThumbColor: Colors.amber,
                onChanged: (val) {
                  setState(() {
                    _isFavorite = val;
                  });
                },
              ),

              const SizedBox(height: 32),

              // Save Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                ),
                icon: const Icon(Icons.save_rounded),
                label: Text(
                  isEditing ? 'Update Flashcard' : 'Save Flashcard',
                ),
                onPressed: _saveFlashcard,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
