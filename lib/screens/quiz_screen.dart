import 'package:flutter/material.dart';
import '../models/deck.dart';
import '../models/flashcard.dart';
import '../widgets/flippable_card.dart';

class QuizScreen extends StatefulWidget {
  final FlashcardDeck deck;
  final ValueChanged<FlashcardDeck> onDeckUpdated;

  const QuizScreen({
    super.key,
    required this.deck,
    required this.onDeckUpdated,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;
  late List<Flashcard> _sessionCards;

  @override
  void initState() {
    super.initState();
    // Copy cards list to manage during the quiz session
    _sessionCards = List.from(widget.deck.cards);
  }

  void _nextCard() {
    if (_currentIndex < _sessionCards.length - 1) {
      setState(() {
        _isFlipped = false;
        _currentIndex++;
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _prevCard() {
    if (_currentIndex > 0) {
      setState(() {
        _isFlipped = false;
        _currentIndex--;
      });
    }
  }

  void _toggleFlip() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _toggleMastered(bool? value) {
    if (value == null) return;
    
    setState(() {
      final card = _sessionCards[_currentIndex];
      _sessionCards[_currentIndex] = card.copyWith(isMastered: value);
      
      // Update parent widget / store deck changes
      final updatedDeck = widget.deck.copyWith(cards: _sessionCards);
      widget.onDeckUpdated(updatedDeck);
    });
  }

  void _showCompletionDialog() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    int masteredCount = _sessionCards.where((c) => c.isMastered).length;
    double percentage = _sessionCards.isNotEmpty ? (masteredCount / _sessionCards.length) : 0.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Center(
            child: Text(
              'Quiz Completed! 🎉',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Icon(
                Icons.emoji_events_outlined,
                size: 72,
                color: percentage >= 0.8 ? Colors.amber : colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Great study session!',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'You have mastered $masteredCount out of ${_sessionCards.length} cards in this deck.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 8,
                  backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Exit study screen
              },
              child: const Text('Back to Dashboard'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_sessionCards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.deck.name)),
        body: const Center(child: Text('No cards in this deck yet.')),
      );
    }

    final currentCard = _sessionCards[_currentIndex];
    final bool isLast = _currentIndex == _sessionCards.length - 1;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerHighest.withOpacity(0.15),
      appBar: AppBar(
        title: Text(
          widget.deck.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onSurface,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_currentIndex + 1) / _sessionCards.length,
            backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Card status header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Card ${_currentIndex + 1} of ${_sessionCards.length}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        // Mastered Indicator Pill
                        Row(
                          children: [
                            Checkbox(
                              value: currentCard.isMastered,
                              onChanged: _toggleMastered,
                              activeColor: colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Text(
                              'Mastered',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: currentCard.isMastered
                                    ? Colors.green.shade700
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Flippable Card Area
                    SizedBox(
                      height: 380,
                      width: double.infinity,
                      child: FlippableCard(
                        isFlipped: _isFlipped,
                        onTap: _toggleFlip,
                        front: _buildCardFace(
                          context: context,
                          title: 'QUESTION',
                          text: currentCard.question,
                          gradientColors: [colorScheme.primary, colorScheme.primaryContainer],
                          isFront: true,
                        ),
                        back: _buildCardFace(
                          context: context,
                          title: 'ANSWER',
                          text: currentCard.answer,
                          gradientColors: [colorScheme.tertiary, colorScheme.tertiaryContainer],
                          isFront: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Controls Column
                    Column(
                      children: [
                        // Quick Action instructions
                        Text(
                          _isFlipped ? 'Tap card to see question' : 'Tap card to see answer',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Navigation Buttons
                        Row(
                          children: [
                            // Previous Button
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _currentIndex > 0 ? _prevCard : null,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Previous'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Next / Finish Button
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _nextCard,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isLast ? Colors.green.shade600 : colorScheme.primary,
                                  foregroundColor: isLast ? Colors.white : colorScheme.onPrimary,
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: Icon(isLast ? Icons.check_circle_outline : Icons.arrow_forward_rounded),
                                label: Text(isLast ? 'Finish' : 'Next'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardFace({
    required BuildContext context,
    required String title,
    required String text,
    required List<Color> gradientColors,
    required bool isFront,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: isFront 
              ? [colorScheme.surface, colorScheme.surface] 
              : [colorScheme.primary.withOpacity(0.04), colorScheme.primary.withOpacity(0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: isFront 
              ? colorScheme.primary.withOpacity(0.15) 
              : colorScheme.tertiary.withOpacity(0.25),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Top row showing Front/Back status & icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: isFront ? colorScheme.primary : colorScheme.tertiary,
                ),
              ),
              Icon(
                isFront ? Icons.help_outline_rounded : Icons.lightbulb_outline_rounded,
                color: (isFront ? colorScheme.primary : colorScheme.tertiary).withOpacity(0.6),
                size: 24,
              ),
            ],
          ),
          
          // Expanded text section for Question/Answer content
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),

          // Action Hint Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: (isFront ? colorScheme.primary : colorScheme.tertiary).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.flip_camera_android_rounded,
                  size: 16,
                  color: isFront ? colorScheme.primary : colorScheme.tertiary,
                ),
                const SizedBox(width: 8),
                Text(
                  isFront ? 'Reveal Answer' : 'Show Question',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isFront ? colorScheme.primary : colorScheme.tertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
