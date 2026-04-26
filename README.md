# Tournament Bracket Manager - Flutter Application

A modern, cross-platform Flutter application for managing single-elimination tournament brackets with local-first architecture. Built with **Dart & Flutter**, using **Provider** for state management and **JSON file storage** for persistence.

## 🎯 Project Overview

This is a **local-first** tournament bracket application where users can:
- Create single-elimination tournaments (2-128 players)
- Select "Best Of" series (Bo3, Bo5, Bo7, Bo9, Bo11)
- Manage match scores interactively
- Automatically advance winners to the next round
- Save all data locally (no backend, no login required)
- View all historical tournaments

**Supported Platforms:**
- ✅ Linux
- ✅ Windows
- ✅ Android
- ✅ iOS
- ✅ macOS
- ✅ Web

## 📦 Tech Stack

```yaml
Framework:        Flutter (Dart)
State Management: Provider 6.1.0
Local Storage:    path_provider + dart:convert (JSON)
Date/Time:        intl 0.19.0
Architecture:     Feature-folder structure (Clean Architecture)
UI/UX:            Material Design 3 + Dark Mode
```

## 📁 Project Structure

```
tournament_bracket/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── data/
│   │   ├── models/
│   │   │   ├── participant.dart           # Participant model (id, name, seed)
│   │   │   ├── match.dart                 # Match model (scores, winner, players)
│   │   │   └── tournament.dart            # Tournament model (main data structure)
│   │   └── repositories/
│   │       └── local_tournament_repository.dart  # JSON file I/O
│   ├── providers/
│   │   └── tournament_provider.dart       # State management with Provider
│   ├── screens/
│   │   ├── home_screen.dart               # Home with Create/View buttons
│   │   ├── create_tournament_screen.dart  # Tournament creation form
│   │   ├── view_tournaments_screen.dart   # List of saved tournaments
│   │   └── tournament_bracket_screen.dart # Interactive bracket viewer
│   ├── widgets/                           # Reusable widgets (future)
│   └── utils/
│       ├── app_theme.dart                 # Theme & color constants
│       └── bracket_generator.dart         # Bracket logic & algorithm
├── pubspec.yaml                           # Dependencies
└── README.md                              # Documentation
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.1.0+
- Dart 3.1.0+
- Android Studio / Xcode (for mobile development)

### Installation

1. **Clone the repository:**
   ```bash
   cd ~/Code/Tournument
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   # For desktop (Linux/Windows/macOS)
   flutter run -d linux
   flutter run -d windows
   flutter run -d macos

   # For mobile
   flutter run -d android
   flutter run -d ios

   # For web
   flutter run -d web
   ```

3. **Build for production:**
   ```bash
   flutter build linux
   flutter build windows
   flutter build apk
   flutter build ios
   ```

## 🏗️ Architecture Details

### **Clean Architecture Pattern**

The application follows a **layered architecture**:

```
UI Layer (Screens)
    ↓
State Management (Provider)
    ↓
Repository (Local Storage)
    ↓
Data Models
```

### **Data Flow**

```
HomeScreen
  ↓
TournamentProvider (ChangeNotifier)
  ↓
LocalTournamentRepository (File I/O)
  ↓
/documents/tournaments/ (JSON files)
```

### **Key Classes**

#### **Participant Model**
```dart
Participant {
  String id              // Unique identifier
  String name            // Player name
  int seed               // Seeding position (1-based)
}
```

#### **Match Model**
```dart
Match {
  String id              // Unique identifier
  int round              // Tournament round (1 = first, n = finals)
  int matchNumber        // Position in round (0-based)
  String? playerAId      // Player A identifier
  String? playerBId      // Player B identifier
  int playerAScore       // Current score for Player A
  int playerBScore       // Current score for Player B
  String? winnerId       // Winner identifier (null if ongoing)
  bool isLocked          // True when match is completed
  String? parentMatch1Id // Reference to feeding match
  String? parentMatch2Id // Reference to feeding match
}
```

#### **Tournament Model**
```dart
Tournament {
  String id              // Unique identifier
  String name            // Tournament name
  int playerCount        // 2, 4, 8, 16, 32, 64, or 128
  BestOfSeries series    // Bo3, Bo5, Bo7, Bo9, Bo11
  List<Participant> participants
  List<Match> matches
  DateTime createdAt
  DateTime? completedAt
  String? winnerId
}
```

### **BestOfSeries Enum**
```dart
BestOfSeries {
  bo3,  // First to 2 wins
  bo5,  // First to 3 wins
  bo7,  // First to 4 wins
  bo9,  // First to 5 wins
  bo11  // First to 6 wins
}
```

## 💾 Local Storage

The app stores tournament data in JSON files:

**Location:** `~/.local/share/tournament_bracket/tournaments/` (Linux)

**File Format:**
```json
{
  "id": "tournament_1234567890",
  "name": "E-Sports Championship 2024",
  "playerCount": 4,
  "bestOfSeries": "bo5",
  "participants": [
    {
      "id": "participant_0_1234567890",
      "name": "Player 1",
      "seed": 1
    }
  ],
  "matches": [
    {
      "id": "match_r1_m0",
      "round": 1,
      "matchNumber": 0,
      "playerAId": "participant_0_1234567890",
      "playerBId": "participant_1_1234567890",
      "playerAScore": 2,
      "playerBScore": 1,
      "winnerId": null,
      "isLocked": false
    }
  ],
  "createdAt": "2024-04-13T10:30:00.000Z",
  "completedAt": null,
  "winnerId": null
}
```

## 🎮 User Interface

### **Screens**

#### 1. **Home Screen**
- Modern welcoming UI with gradient logo
- Two large primary buttons:
  - "Yeni Turnuva Oluştur" (Create New Tournament)
  - "Mevcut Turnuvaları Görüntüle" (View Existing Tournaments)
- Tournament count badge

#### 2. **Create Tournament Screen**
- Tournament name input field
- Player count selector (2, 4, 8, 16, 32, 64, 128)
- Best Of series dropdown (Bo3-Bo11)
- Dynamic text fields for player names
- Validation and error handling
- "Turnuvayı Başlat" (Start Tournament) button

#### 3. **View Tournaments Screen**
- List of all saved tournaments
- Shows tournament status (Active/Completed)
- Creation date and time
- Tap to load and view bracket
- Delete functionality (future enhancement)

#### 4. **Tournament Bracket Screen** ⭐
- Interactive bracket viewer with:
  - **InteractiveViewer** for pan and zoom
  - Traditional single-elimination binary tree layout
  - Match nodes showing:
    - Player A name and score
    - Player B name and score
    - "+" buttons to increment scores
    - Winner indication with checkmark
    - Locked status for completed matches
- Automatic score validation against winning threshold
- Auto-advance of winners to next round
- Real-time state persistence to JSON file
- Tournament completion detection with final winner display

## 🔄 Bracket Generation Algorithm

The bracket generator creates a binary tree structure:

```
Round 1:    M1 ─┐         Round 2:           Round 3 (Final):
            M2 ─┤────────M5 ─┐
                             ├──────────M7 (Winner)
            M3 ─┐           │
            M4 ─┤────────M6 ─┘

Players: P1, P2, P3, P4
```

**Key Features:**
- Automatically calculates number of rounds: `log2(playerCount)`
- Matches are identified by `match_r{round}_m{matchNumber}`
- Parent match references enable winner advancement
- Supports 2, 4, 8, 16, 32, 64, or 128 players

## 🎯 Feature Walkthrough

### **Create a Tournament**

1. Tap "Yeni Turnuva Oluştur"
2. Enter tournament name (e.g., "Spring Championship 2024")
3. Select player count (e.g., 4 players)
4. Choose Best Of series (e.g., Bo5)
5. Enter all player names
6. Tap "Turnuvayı Başlat"
7. Bracket is generated and displayed

### **Update Scores**

1. On bracket screen, locate a match
2. Tap "+" button next to a player's score
3. Score increments by 1
4. When a player reaches `(seriesLength ÷ 2) + 1` wins:
   - Match is locked
   - Winner automatically advances to next round
   - State is saved to JSON

### **View Tournament History**

1. Tap "Mevcut Turnuvaları Görüntüle"
2. All saved tournaments are listed
3. Tap any tournament to resume/view
4. Status badge shows if completed or active

## 🔐 State Management (Provider)

### **TournamentProvider**

Manages all tournament-related state:

```dart
class TournamentProvider extends ChangeNotifier {
  Tournament? currentTournament;
  List<Map<String, dynamic>> savedTournaments;
  bool isLoading;
  String? errorMessage;

  // Key methods:
  Future<void> loadAllTournaments()
  Future<void> loadTournament(String id)
  Future<void> createTournament({...})
  Future<void> updateMatchScore({...})
  Future<void> resetMatchScore(String id)
  Future<void> deleteTournament(String id)
  void clearCurrentTournament()
  Participant? getParticipant(String? id)
}
```

**Usage in Widgets:**
```dart
Consumer<TournamentProvider>(
  builder: (context, provider, child) {
    return Text(provider.currentTournament?.name ?? '');
  },
)
```

## 🌈 Theme & Styling

### **Color Palette**
- **Primary:** `#6366F1` (Indigo)
- **Secondary:** `#8B5CF6` (Purple)
- **Accent:** `#FCD34D` (Amber)
- **Error:** `#EF4444` (Red)
- **Success:** `#10B981` (Emerald)
- **Background:** `#121212` (Dark)
- **Surface:** `#1E1E1E` (Darker)

### **Dark Mode**
The app uses Material Design 3 with dark theme throughout. All colors are optimized for:
- Reduced eye strain
- Battery efficiency on OLED screens
- Professional appearance

## 📝 Turkish Language Support

The app includes Turkish labels:
- "Yeni Turnuva Oluştur" (Create New Tournament)
- "Mevcut Turnuvaları Görüntüle" (View Existing Tournaments)
- "Turnuvayı Başlat" (Start Tournament)
- "Oyuncu Adları" (Player Names)
- "Tamamlandı" (Completed)
- "Devam Ediyor" (In Progress)

## 🔧 Future Enhancements

- [ ] Export tournament bracket as PDF
- [ ] Undo/Redo functionality
- [ ] Custom match notes/comments
- [ ] Tournament templates
- [ ] Player statistics and analytics
- [ ] Dark/Light theme toggle
- [ ] Backup to cloud (optional)
- [ ] Tournament seeding algorithms
- [ ] Best of series override per match
- [ ] Match delay/forfeit options

## 📜 License

MIT License - Feel free to use for personal or commercial projects.

## 👨‍💻 Author Notes

This project demonstrates:
- ✅ Clean Architecture in Flutter
- ✅ Provider state management at scale
- ✅ Local-first data architecture
- ✅ Responsive UI with InteractiveViewer
- ✅ JSON serialization/deserialization
- ✅ File I/O with path_provider
- ✅ Turkish language support
- ✅ Material Design 3 + Dark Mode
- ✅ Professional error handling
- ✅ Binary tree bracket algorithm

---

**Last Updated:** April 13, 2026  
**Flutter Version:** 3.1.0+  
**Dart Version:** 3.1.0+
