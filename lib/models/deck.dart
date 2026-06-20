import 'flashcard.dart';

class FlashcardDeck {
  final String id;
  final String name;
  final String description;
  final List<Flashcard> cards;

  FlashcardDeck({
    required this.id,
    required this.name,
    required this.description,
    required this.cards,
  });

  int get totalCards => cards.length;

  int get masteredCount => cards.where((card) => card.isMastered).length;

  double get progress {
    if (cards.isEmpty) return 0.0;
    return masteredCount / totalCards;
  }

  FlashcardDeck copyWith({
    String? id,
    String? name,
    String? description,
    List<Flashcard>? cards,
  }) {
    return FlashcardDeck(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      cards: cards ?? this.cards,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cards': cards.map((card) => card.toJson()).toList(),
    };
  }

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) {
    var cardsFromJson = json['cards'] as List? ?? [];
    List<Flashcard> cardsList = cardsFromJson
        .map((cardJson) => Flashcard.fromJson(cardJson as Map<String, dynamic>))
        .toList();

    return FlashcardDeck(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      cards: cardsList,
    );
  }
}
