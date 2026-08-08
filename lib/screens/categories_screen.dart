import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../providers/flashcard_provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  void _showAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedIcon = 'code';
    int selectedColor = 0xFF3F51B5; // Indigo

    final icons = [
      {'name': 'code', 'icon': Icons.code_rounded},
      {'name': 'language', 'icon': Icons.translate_rounded},
      {'name': 'science', 'icon': Icons.science_rounded},
      {'name': 'history', 'icon': Icons.auto_stories_rounded},
      {'name': 'math', 'icon': Icons.functions_rounded},
      {'name': 'art', 'icon': Icons.palette_rounded},
      {'name': 'business', 'icon': Icons.business_center_rounded},
      {'name': 'general', 'icon': Icons.folder_rounded},
    ];

    final colors = [
      0xFF3F51B5, // Indigo
      0xFF00897B, // Teal
      0xFF5B2C6F, // Purple
      0xFFB7950B, // Amber Gold
      0xFFC0392B, // Deep Red
      0xFF27AE60, // Emerald Green
      0xFF2980B9, // Ocean Blue
      0xFF8E44AD, // Violet
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text('Create New Deck'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Deck Name',
                        hintText: 'e.g. Science, Biology',
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Select Icon',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: icons.map((item) {
                        final isSel = selectedIcon == item['name'];
                        return InkWell(
                          onTap: () {
                            setDialogState(() {
                              selectedIcon = item['name'] as String;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? Color(selectedColor).withAlpha(40)
                                  : null,
                              border: Border.all(
                                color: isSel
                                    ? Color(selectedColor)
                                    : Colors.grey.withAlpha(80),
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: isSel
                                  ? Color(selectedColor)
                                  : Colors.grey,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Select Color',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: colors.map((colVal) {
                        final isSel = selectedColor == colVal;
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedColor = colVal;
                            });
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Color(colVal),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSel ? Colors.white : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: isSel
                                  ? [
                                      BoxShadow(
                                        color: Color(colVal).withAlpha(100),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: isSel
                                ? const Icon(Icons.check,
                                    size: 18, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final category = Category(
                        id: 'cat_${const Uuid().v4().substring(0, 8)}',
                        name: name,
                        colorValue: selectedColor,
                        iconName: selectedIcon,
                      );
                      Provider.of<FlashcardProvider>(context, listen: false)
                          .addCategory(category);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FlashcardProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Decks & Categories'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.categories.length,
        itemBuilder: (context, index) {
          final cat = provider.categories[index];
          final cardsCount = provider.getCardsCountForCategory(cat.id);
          final masteryRate = provider.getMasteryRateForCategory(cat.id);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cat.color.withAlpha(30),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(cat.iconData, color: cat.color, size: 24),
              ),
              title: Text(
                cat.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  children: [
                    Text('$cardsCount cards'),
                    const SizedBox(width: 12),
                    Text('•  ${masteryRate.toStringAsFixed(0)}% Mastery'),
                  ],
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Delete Deck'),
                        content: Text(
                          'Deleting "${cat.name}" will also delete all $cardsCount flashcards inside it. Continue?',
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
                              provider.deleteCategory(cat.id);
                              Navigator.pop(context);
                            },
                            child: const Text('Delete All'),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Deck'),
        onPressed: () => _showAddCategoryDialog(context),
      ),
    );
  }
}
