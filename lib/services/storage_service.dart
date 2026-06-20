import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/deck.dart';
import '../models/flashcard.dart';

class StorageService {
  static const String _decksKey = 'flashcard_decks';

  // Load decks from SharedPreferences
  Future<List<FlashcardDeck>> loadDecks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? decksJson = prefs.getString(_decksKey);

      if (decksJson == null || decksJson.isEmpty) {
        // No saved decks found, load sample decks
        final sampleDecks = _getSampleDecks();
        await saveDecks(sampleDecks);
        return sampleDecks;
      }

      final List<dynamic> decodedList = jsonDecode(decksJson) as List<dynamic>;
      return decodedList
          .map((item) => FlashcardDeck.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Return sample decks on error to keep app functional
      return _getSampleDecks();
    }
  }

  // Save decks to SharedPreferences
  Future<bool> saveDecks(List<FlashcardDeck> decks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String decksJson = jsonEncode(decks.map((d) => d.toJson()).toList());
      return await prefs.setString(_decksKey, decksJson);
    } catch (e) {
      return false;
    }
  }

  // Generate sample decks to seed data
  List<FlashcardDeck> _getSampleDecks() {
    return [
      FlashcardDeck(
        id: 'deck_flutter_basics',
        name: 'Flutter Basics 💙',
        description: 'Key concepts of Flutter development, widgets, state management, and framework behavior.',
        cards: [
          Flashcard(
            id: 'card_flutter_1',
            question: 'What is Flutter?',
            answer: 'Flutter is Google\'s UI toolkit for building beautiful, natively compiled applications for mobile, web, desktop, and embedded devices from a single codebase.',
          ),
          Flashcard(
            id: 'card_flutter_2',
            question: 'What is the difference between StatefulWidget and StatelessWidget?',
            answer: 'StatelessWidget represents immutable UI components that don\'t change state, while StatefulWidget is mutable and can dynamically rebuild its UI using setState().',
          ),
          Flashcard(
            id: 'card_flutter_3',
            question: 'What is Hot Reload in Flutter?',
            answer: 'A feature that quickly compiles and injects updated Dart code into the running VM, updating the UI instantly without losing the current application state.',
          ),
          Flashcard(
            id: 'card_flutter_4',
            question: 'What widget allows you to position elements on top of each other?',
            answer: 'The Stack widget allows you to paint multiple children relative to the edges of its box, stacking them from back to front.',
          ),
        ],
      ),
      FlashcardDeck(
        id: 'deck_world_capitals',
        name: 'World Capitals 🌍',
        description: 'Test your geography knowledge with this deck of capitals from around the world.',
        cards: [
          Flashcard(
            id: 'card_capitals_1',
            question: 'What is the capital of Japan?',
            answer: 'Tokyo',
          ),
          Flashcard(
            id: 'card_capitals_2',
            question: 'What is the capital of Australia?',
            answer: 'Canberra (often mistaken for Sydney or Melbourne!)',
          ),
          Flashcard(
            id: 'card_capitals_3',
            question: 'What is the capital of Brazil?',
            answer: 'Brasília',
          ),
          Flashcard(
            id: 'card_capitals_4',
            question: 'What is the capital of Canada?',
            answer: 'Ottawa',
          ),
          Flashcard(
            id: 'card_capitals_5',
            question: 'What is the capital of France?',
            answer: 'Paris',
          ),
        ],
      ),
      FlashcardDeck(
        id: 'deck_web_dev',
        name: 'Web Development 💻',
        description: 'Common web tech terminology covering HTML, CSS, JavaScript, and APIs.',
        cards: [
          Flashcard(
            id: 'card_web_1',
            question: 'What does CSS stand for?',
            answer: 'Cascading Style Sheets, used to define the visual layout and presentation of HTML documents.',
          ),
          Flashcard(
            id: 'card_web_2',
            question: 'What is a closure in JavaScript?',
            answer: 'A closure is the combination of a function bundled together with references to its surrounding state (the lexical environment), allowing the inner function to access variables of its outer function even after the outer function has finished executing.',
          ),
          Flashcard(
            id: 'card_web_3',
            question: 'What is the difference between GET and POST HTTP requests?',
            answer: 'GET requests retrieve data from a server and should not modify server state (parameters are in URL). POST requests send data to a server to create/update resources (parameters are in request body).',
          ),
        ],
      ),
    ];
  }
}
