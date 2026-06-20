import 'package:flutter/material.dart';
import '../models/deck.dart';
import '../models/flashcard.dart';

class DeckManageScreen extends StatefulWidget {
  final FlashcardDeck deck;
  final ValueChanged<FlashcardDeck> onDeckUpdated;

  const DeckManageScreen({
    super.key,
    required this.deck,
    required this.onDeckUpdated,
  });

  @override
  State<DeckManageScreen> createState() => _DeckManageScreenState();
}

class _DeckManageScreenState extends State<DeckManageScreen> {
  late List<Flashcard> _cards;

  @override
  void initState() {
    super.initState();
    _cards = List.from(widget.deck.cards);
  }

  void _saveChanges() {
    final updatedDeck = widget.deck.copyWith(cards: _cards);
    widget.onDeckUpdated(updatedDeck);
  }

  void _showAddEditCardDialog([Flashcard? existingCard]) {
    final isEditing = existingCard != null;
    final questionController = TextEditingController(text: existingCard?.question ?? '');
    final answerController = TextEditingController(text: existingCard?.answer ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEditing ? 'Edit Flashcard ✏️' : 'Add Flashcard ➕',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: questionController,
                    decoration: InputDecoration(
                      labelText: 'Question (Front)',
                      hintText: 'Enter question text',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Question cannot be empty';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: answerController,
                    decoration: InputDecoration(
                      labelText: 'Answer (Back)',
                      hintText: 'Enter answer text',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Answer cannot be empty';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  setState(() {
                    if (isEditing) {
                      // Update existing card
                      final index = _cards.indexWhere((c) => c.id == existingCard.id);
                      if (index != -1) {
                        _cards[index] = existingCard.copyWith(
                          question: questionController.text.trim(),
                          answer: answerController.text.trim(),
                        );
                      }
                    } else {
                      // Add new card
                      final newCard = Flashcard(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        question: questionController.text.trim(),
                        answer: answerController.text.trim(),
                      );
                      _cards.add(newCard);
                    }
                    _saveChanges();
                  });
                  Navigator.pop(context);
                }
              },
              child: Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  void _deleteCard(Flashcard card) {
    setState(() {
      _cards.removeWhere((c) => c.id == card.id);
      _saveChanges();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Flashcard deleted'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _cards.add(card);
              _saveChanges();
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerHighest.withOpacity(0.15),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.deck.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Manage Cards (${_cards.length})',
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onSurface,
      ),
      body: _cards.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 72,
                      color: colorScheme.onSurfaceVariant.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No cards in this deck!',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the floating action button below to create your first flashcard.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: colorScheme.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left index number or bubble
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: card.isMastered
                              ? Colors.green.shade50
                              : colorScheme.primaryContainer.withOpacity(0.4),
                          child: Text(
                            '${index + 1}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: card.isMastered
                                  ? Colors.green.shade700
                                  : colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Card Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Question
                              Text(
                                'Q: ${card.question}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Answer
                              Text(
                                'A: ${card.answer}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (card.isMastered) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.green.shade200, width: 0.5),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_outline, size: 12, color: Colors.green.shade700),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Mastered',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Action Buttons
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit_outlined, color: colorScheme.primary, size: 20),
                              onPressed: () => _showAddEditCardDialog(card),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: colorScheme.error, size: 20),
                              onPressed: () => _deleteCard(card),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditCardDialog(),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        tooltip: 'Add Flashcard',
        child: const Icon(Icons.add),
      ),
    );
  }
}
