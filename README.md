# FlashMaster – Smart Flashcard Quiz App 🎴⚡

> **CodeAlpha App Development Internship - Task 1**  
> A complete, feature-packed cross-platform Flutter application for flashcard study, interactive quizzes, local SQLite persistence, Firebase cloud synchronization, and learning progress analytics.

---

## 🌟 Features Overview

### 1. Interactive Quiz & Study Player (CodeAlpha Task 1 Core)
- **Flip Card 3D Animation**: Tap card or click **"Show Answer"** button to smoothly reveal the answer side.
- **Sequential Navigation**: Easily navigate back and forth using **"Previous"** and **"Next"** buttons.
- **Spaced Repetition & Self-Assessment**: Mark cards as **"Got It!"** or **"Needs Review"** after viewing the answer. The app dynamically updates mastery levels (0–100%).
- **Session Progress Bar & Timer**: Track completed cards count and study duration in real time.
- **Session Summary Dialog**: View total score, accuracy percentage, time taken, and option to retry or return home.

### 2. Full Flashcard CRUD Management
- **Add New Flashcard**: Create flashcards with Question, Answer, Deck Category, Difficulty level (*Easy*, *Medium*, *Hard*), and Favorite flag.
- **Edit & Update**: Modify any existing card with pre-populated input fields.
- **Delete Cards**: Remove unwanted cards with deletion confirmation dialogs.
- **Search Bar**: Live search filtering cards by question or answer keyword.
- **Favorites / Starred Cards**: One-tap star toggle and quick filter for favorite cards.

### 3. Decks & Category Organization
- Categorize cards into custom or default decks (*Flutter & Dart*, *Computer Science*, *Languages*, *General Knowledge*, etc.).
- Create custom decks with custom icons and color pickers.
- Filter study sessions by a specific deck or study all decks combined.

### 4. Spaced Repetition & Progress Analytics Dashboard
- Overall mastery progress ring chart.
- Total cards count, Mastered cards count, and Review Queue count.
- Progress breakdown bar per category/deck.
- Quiz study history log.

### 5. Dual Storage Engine (SQLite + Firebase Sync)
- **Local SQLite Database**: Full offline persistence via `sqflite` (Mobile) and `sqflite_common_ffi` (Desktop).
- **Firebase Cloud Synchronization**: Cloud sync engine syncing SQLite data with Cloud Firestore when online.

### 6. Clean Human-crafted Design System
- Material 3 styling with an elegant Indigo & Emerald color palette.
- Light and Dark Theme toggle.
- Non-cluttered, clean spacing and responsive layout.

---

## 📁 Technical Architecture & Project Structure

```
flashmaster/
├── pubspec.yaml
├── README.md
├── test/
│   ├── database_test.dart            # SQLite & FFI unit tests
│   ├── flashcard_model_test.dart     # Serialization & model tests
│   └── widget_test.dart              # App smoke & UI tests
└── lib/
    ├── main.dart                     # App entry point & provider bindings
    ├── models/
    │   ├── category.dart             # Category data model
    │   ├── flashcard.dart            # Flashcard data model & mastery logic
    │   └── study_session.dart        # Quiz session tracking model
    ├── services/
    │   ├── database_helper.dart      # SQLite Database Helper & Migration
    │   ├── firebase_service.dart     # Cloud Sync Engine
    │   └── preference_service.dart   # Shared Preferences (Theme)
    ├── providers/
    │   ├── flashcard_provider.dart   # Core state management (ChangeNotifier)
    │   └── theme_provider.dart       # Dark / Light theme state
    ├── screens/
    │   ├── home_screen.dart          # Main dashboard & decks overview
    │   ├── quiz_screen.dart          # Interactive 3D flip card quiz player
    │   ├── card_list_screen.dart     # Searchable list & CRUD manager
    │   ├── card_editor_screen.dart   # Add / Edit flashcard form
    │   ├── categories_screen.dart    # Deck management
    │   └── stats_screen.dart         # Detailed analytics & progress charts
    ├── widgets/
    │   ├── flip_card_widget.dart     # 3D Matrix flip animation widget
    │   ├── stat_card_widget.dart     # Metric summary badges
    │   ├── category_chip.dart        # Filter chip widget
    │   └── sync_status_badge.dart    # Firebase sync badge
    └── utils/
        ├── app_theme.dart            # Light & Dark Material 3 theme definitions
        └── constants.dart            # Default categories & initial sample seed cards
```

---

## 🚀 How to Run and View Output

### Prerequisites
1. Ensure **Flutter SDK** (v3.0+) is installed on your computer.
2. Open terminal/PowerShell.

### Step-by-Step Instructions

#### Option A: Running on Windows Desktop (Direct Local Run)
```bash
# 1. Navigate to the project folder
cd flashmaster

# 2. Fetch packages (if needed)
flutter pub get

# 3. Run directly on Windows Desktop
flutter run -d windows
```

#### Option B: Running in Web Browser (Chrome/Edge)
```bash
flutter run -d chrome
```

#### Option C: Running on Android Device / Emulator
```bash
# Check connected devices
flutter devices

# Run on selected device
flutter run
```

---

## 🧪 Running Automated Tests

To run the full unit and widget test suite:
```bash
flutter test
```

All 6 test cases verify SQLite database operations, model serialization, and UI rendering cleanly.

---

## 🛠️ CodeAlpha Task 1 Checklist

- [x] **Create flashcards with question and answer**: Implemented in `card_editor_screen.dart`
- [x] **Reveal answer using "Show Answer" button**: Implemented with 3D Y-axis flip animation in `quiz_screen.dart` & `flip_card_widget.dart`
- [x] **Navigate between flashcards using "Next" and "Previous" buttons**: Implemented in `quiz_screen.dart`
- [x] **Add, edit, and delete flashcards**: Implemented full CRUD with confirmation dialogs
- [x] **Local SQLite database**: Managed via `DatabaseHelper` with auto-seeding sample data on first launch
- [x] **Optional Firebase sync**: Implemented modular `FirebaseSyncService` with status indicator
- [x] **Category / Deck organization**: Categorized flashcard decks with custom icon and color pickers
- [x] **Progress dashboard**: Real-time stats, accuracy tracking, and mastery charts in `stats_screen.dart`
- [x] **Material Design with light/dark theme**: Clean M3 design in `app_theme.dart`
