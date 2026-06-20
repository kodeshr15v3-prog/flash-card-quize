# Flashcard Quiz App

A simple and clean Flutter application for managing and quizzing with flashcards. Users can view questions and answers, navigate between cards, and manage their flashcards with options to add, edit, and delete them.

## Features

- View flashcards with questions and answers.
- Navigate between flashcards.
- Add new flashcards.
- Edit existing flashcards.
- Delete flashcards.
- Simple and intuitive user interface.

## Project Structure

```
flashcard_quiz
├── lib
│   ├── main.dart                  # Entry point of the application
│   ├── models
│   │   ├── flashcard.dart         # Flashcard model
│   │   └── quiz_state.dart        # Quiz state management
│   ├── screens
│   │   ├── home_screen.dart       # Home screen with navigation
│   │   ├── quiz_screen.dart       # Screen to display flashcards
│   │   ├── add_flashcard_screen.dart # Screen to add new flashcards
│   │   ├── edit_flashcard_screen.dart # Screen to edit existing flashcards
│   │   └── manage_flashcards_screen.dart # Screen to manage flashcards
│   ├── widgets
│   │   ├── flashcard_widget.dart   # Widget to display a flashcard
│   │   ├── navigation_buttons.dart  # Widget for navigation buttons
│   │   └── flashcard_list_item.dart # Widget for displaying flashcards in a list
│   ├── services
│   │   └── flashcard_service.dart   # Service for managing flashcards
│   └── utils
│       └── constants.dart           # Constants used throughout the app
├── pubspec.yaml                     # Flutter project configuration
└── README.md                        # Project documentation
```

## Getting Started

1. Clone the repository:
   ```
   git clone <repository-url>
   ```

2. Navigate to the project directory:
   ```
   cd flashcard_quiz
   ```

3. Install the dependencies:
   ```
   flutter pub get
   ```

4. Run the application:
   ```
   flutter run
   ```

## Contributing

Contributions are welcome! Please open an issue or submit a pull request for any improvements or bug fixes.

## License

This project is licensed under the MIT License. See the LICENSE file for details.