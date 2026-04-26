# Tournament Bracket Application - Implementation Guide

## Phase 1: Complete Setup ✅

This document provides the complete step-by-step implementation guide for the Flutter Tournament Bracket application.

---

## 📋 Table of Contents

1. [Project Setup](#project-setup)
2. [Dependencies Overview](#dependencies-overview)
3. [Data Models](#data-models)
4. [Repository Pattern](#repository-pattern)
5. [State Management](#state-management)
6. [UI/UX Implementation](#uiux-implementation)
7. [Key Algorithms](#key-algorithms)
8. [Testing Guide](#testing-guide)

---

## 🚀 Project Setup

### Step 1: Create Flutter Project

```bash
# Create new Flutter project
flutter create tournament_bracket

# Navigate to project
cd tournament_bracket

# Get dependencies
flutter pub get
```

### Step 2: Configure pubspec.yaml

Add all required dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.0              # State management
  path_provider: ^2.1.1          # Local storage paths
  intl: ^0.19.0                  # Date formatting
  google_fonts: ^6.1.0           # Optional: Enhanced fonts
```

### Step 3: Folder Structure

Create the following folder structure:

```
lib/
├── data/
│   ├── models/
│   │   ├── participant.dart
│   │   ├── match.dart
│   │   └── tournament.dart
│   └── repositories/
│       └── local_tournament_repository.dart
├── providers/
│   └── tournament_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── create_tournament_screen.dart
│   ├── view_tournaments_screen.dart
│   └── tournament_bracket_screen.dart
├── widgets/
│   └── (reusable components)
├── utils/
│   ├── app_theme.dart
│   └── bracket_generator.dart
└── main.dart
```

---

## 📦 Dependencies Overview

### **provider: ^6.1.0**
- **Purpose:** State management
- **Usage:** Manages tournament data across app
- **Key Classes:** ChangeNotifier, Provider, Consumer

### **path_provider: ^2.1.1**
- **Purpose:** Access device storage paths
- **Usage:** Get documents directory for JSON storage
- **Key Methods:** getApplicationDocumentsDirectory()

### **intl: ^0.19.0**
- **Purpose:** Internationalization & formatting
- **Usage:** Date/time formatting, locale support
- **Key Classes:** DateFormat

### **google_fonts: ^6.1.0** (Optional)
- **Purpose:** Google Fonts integration
- **Usage:** Enhanced typography
- **Example:** GoogleFonts.poppins()

---

## 🏛️ Data Models

### **1. Participant Model** (`lib/data/models/participant.dart`)

Represents a tournament player:

```dart
class Participant {
  final String id;           // Unique identifier
  final String name;         // Player name
  final int seed;            // Seeding position

  // Serialization
  factory Participant.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
  Participant copyWith({...}) { ... }
}
```

**Key Points:**
- `id`: Generated as `participant_${index}_${timestamp}`
- `seed`: 1-based position (1 = highest seed)
- Immutable design with `copyWith()` method

### **2. Match Model** (`lib/data/models/match.dart`)

Represents a single match:

```dart
class Match {
  final String id;                 // match_r{round}_m{matchNumber}
  final int round;                 // Tournament round (1 = first)
  final int matchNumber;           // Position in round
  final String? playerAId;         // Top player
  final String? playerBId;         // Bottom player
  final int playerAScore;          // Current score
  final int playerBScore;          // Current score
  final String? winnerId;          // Winner (null if ongoing)
  final bool isLocked;             // True if completed
  final String? parentMatch1Id;    // Reference to feeding match
  final String? parentMatch2Id;    // Reference to feeding match
}
```

**Key Points:**
- Matches form a binary tree structure
- `playerAId/playerBId` can be null until players advance
- `winnerId` is set when a player reaches `maxScore`
- `isLocked` prevents further score changes
- Parent references enable automatic winner advancement

### **3. Tournament Model** (`lib/data/models/tournament.dart`)

Main tournament data structure:

```dart
enum BestOfSeries {
  bo3,   // First to 2 wins (3 games max)
  bo5,   // First to 3 wins (5 games max)
  bo7,   // First to 4 wins (7 games max)
  bo9,   // First to 5 wins (9 games max)
  bo11;  // First to 6 wins (11 games max)

  int get maxScore => (winningScore ~/ 2) + 1;
}

class Tournament {
  final String id;
  final String name;
  final int playerCount;                  // 2, 4, 8, 16, 32, 64, 128
  final BestOfSeries bestOfSeries;
  final List<Participant> participants;
  final List<Match> matches;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? winnerId;

  bool get isCompleted => winnerId != null && completedAt != null;
}
```

**Key Points:**
- `playerCount` must be a power of 2
- `bestOfSeries` determines winning score
- All data is JSON-serializable
- `isCompleted` indicates tournament status

---

## 💾 Repository Pattern

### **LocalTournamentRepository** (`lib/data/repositories/local_tournament_repository.dart`)

Handles all file I/O operations:

```dart
class LocalTournamentRepository {
  static const String _tournamentFolder = 'tournaments';

  // Save a tournament to JSON file
  Future<void> saveTournament(Tournament tournament) async {
    // 1. Get app documents directory
    // 2. Create tournaments subfolder if needed
    // 3. Serialize tournament to JSON
    // 4. Write to file: {id}.json
  }

  // Load a tournament by ID
  Future<Tournament?> loadTournament(String tournamentId) async {
    // 1. Construct file path
    // 2. Read JSON file
    // 3. Deserialize to Tournament object
    // 4. Return or null if not found
  }

  // Get all tournaments summary
  Future<List<Map<String, dynamic>>> getAllTournaments() async {
    // 1. List all .json files in tournaments folder
    // 2. Extract basic info (id, name, playerCount, etc.)
    // 3. Return list for display in ListView
  }

  // Delete a tournament
  Future<void> deleteTournament(String tournamentId) async {
    // 1. Get file path
    // 2. Delete file
  }
}
```

**Key Points:**
- Uses `path_provider` for platform-specific storage
- JSON serialization via `dart:convert`
- Error handling with try-catch
- Lazy loading to avoid memory issues

---

## 🎮 State Management

### **TournamentProvider** (`lib/providers/tournament_provider.dart`)

Extends `ChangeNotifier` for reactive state:

```dart
class TournamentProvider extends ChangeNotifier {
  // State
  Tournament? _currentTournament;
  List<Map<String, dynamic>> _savedTournaments = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Key methods:
  Future<void> createTournament({required ...}) async {
    // 1. Validate inputs
    // 2. Create participants list
    // 3. Generate bracket matches
    // 4. Create Tournament object
    // 5. Save to repository
    // 6. Notify listeners
  }

  Future<void> updateMatchScore({
    required String matchId,
    required bool incrementPlayerA,
  }) async {
    // 1. Find match in current tournament
    // 2. Increment appropriate score
    // 3. Check if player won
    // 4. If won: lock match, advance player, update next round
    // 5. Check if tournament complete
    // 6. Save state
    // 7. Notify listeners
  }

  void _checkIfTournamentComplete() {
    // Find final match (highest round, 1 match)
    // If final match has winner, tournament is complete
  }

  void _clearNextRoundPlayers(String currentMatchId) {
    // Find matches in next round that fed from current match
    // Clear players that were advanced from this match
  }
}
```

**Usage Pattern:**
```dart
// Read state
final tournament = context.watch<TournamentProvider>().currentTournament;

// Update state
context.read<TournamentProvider>().updateMatchScore(
  matchId: 'match_r1_m0',
  incrementPlayerA: true,
);

// In Consumer widget
Consumer<TournamentProvider>(
  builder: (context, provider, child) {
    return Text(provider.currentTournament?.name ?? '');
  },
)
```

---

## 🎨 UI/UX Implementation

### **Screen Hierarchy**

```
HomeScreen
├── "Create New Tournament" → CreateTournamentScreen
│                              └── → TournamentBracketScreen
└── "View Tournaments" → ViewTournamentsScreen
                         └── → TournamentBracketScreen
```

### **1. HomeScreen**

Welcoming interface with two actions:

```dart
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            // App branding
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(...),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.sports_esports, size: 48),
            ),
            // Title
            Text('Tournament Bracket Manager'),
            // CTA buttons
            ElevatedButton.icon(
              label: Text('Yeni Turnuva Oluştur'),
              onPressed: () => Navigator.push(...CreateTournamentScreen),
            ),
            ElevatedButton.icon(
              label: Text('Mevcut Turnuvaları Görüntüle'),
              onPressed: () => Navigator.push(...ViewTournamentsScreen),
            ),
          ],
        ),
      ),
    );
  }
}
```

### **2. CreateTournamentScreen**

Tournament creation form:

```dart
class CreateTournamentScreen extends StatefulWidget {
  // Form inputs
  TextEditingController tournamentNameController;
  int playerCount = 4;
  BestOfSeries bestOfSeries = BestOfSeries.bo5;
  List<TextEditingController> playerNameControllers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Tournament name input
            TextField(controller: tournamentNameController),
            // Player count selector
            Row(
              children: [2, 4, 8, 16, 32, 64, 128]
                  .map((count) => ChoiceChip(
                    selected: playerCount == count,
                    onSelected: (selected) => updatePlayerCount(count),
                  ))
                  .toList(),
            ),
            // Best of selector
            Row(
              children: BestOfSeries.values
                  .map((series) => ChoiceChip(
                    selected: bestOfSeries == series,
                    onSelected: (selected) => setState(() => bestOfSeries = series),
                  ))
                  .toList(),
            ),
            // Dynamic player name inputs
            ListView.builder(
              itemCount: playerCount,
              itemBuilder: (context, index) => TextField(
                controller: playerNameControllers[index],
                decoration: InputDecoration(hintText: 'Player ${index + 1}'),
              ),
            ),
            // Create button
            ElevatedButton(
              onPressed: () => createTournament(),
              child: Text('Turnuvayı Başlat'),
            ),
          ],
        ),
      ),
    );
  }

  void createTournament() {
    // 1. Validate inputs
    // 2. Call provider.createTournament()
    // 3. Navigate to TournamentBracketScreen
  }
}
```

### **3. ViewTournamentsScreen**

List of saved tournaments:

```dart
class ViewTournamentsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TournamentProvider>(
        builder: (context, provider, child) {
          return ListView.builder(
            itemCount: provider.savedTournaments.length,
            itemBuilder: (context, index) {
              final tournament = provider.savedTournaments[index];
              return Card(
                child: ListTile(
                  title: Text(tournament['name']),
                  subtitle: Text('${tournament['playerCount']} players'),
                  trailing: _buildStatusBadge(tournament['isCompleted']),
                  onTap: () {
                    provider.loadTournament(tournament['id']);
                    Navigator.push(...TournamentBracketScreen);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(bool isCompleted) {
    return Container(
      child: Text(isCompleted ? 'Completed' : 'In Progress'),
    );
  }
}
```

### **4. TournamentBracketScreen** ⭐

Interactive bracket viewer (most complex):

```dart
class TournamentBracketScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(provider.currentTournament.name)),
      body: Consumer<TournamentProvider>(
        builder: (context, provider, child) {
          final tournament = provider.currentTournament;
          final matchesByRound = organizeMatchesByRound(tournament.matches);

          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 2.5,
            child: Row(
              children: List.generate(
                maxRound,
                (roundIndex) => _buildRoundColumn(
                  roundIndex + 1,
                  matchesByRound[roundIndex + 1],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoundColumn(int round, List<Match> matches) {
    return Column(
      children: [
        Text('Round $round'),
        ...matches.map((match) => _buildMatchCard(match)),
      ],
    );
  }

  Widget _buildMatchCard(Match match) {
    return Card(
      child: Column(
        children: [
          _buildPlayerRow(match, true),  // Player A
          Divider(),
          _buildPlayerRow(match, false), // Player B
        ],
      ),
    );
  }

  Widget _buildPlayerRow(Match match, bool isPlayerA) {
    final player = isPlayerA ? match.playerA : match.playerB;
    final score = isPlayerA ? match.playerAScore : match.playerBScore;
    final isWinner = match.winnerId == player?.id;

    return Row(
      children: [
        Expanded(child: Text(player?.name ?? 'TBD')),
        Text('$score'),
        if (!match.isLocked)
          GestureDetector(
            onTap: () => provider.updateMatchScore(
              matchId: match.id,
              incrementPlayerA: isPlayerA,
            ),
            child: Icon(Icons.add),
          ),
      ],
    );
  }
}
```

---

## 🎯 Key Algorithms

### **Bracket Generation Algorithm**

Generates all matches for a tournament:

```dart
List<Match> generateBracket(List<Participant> participants) {
  final matches = <Match>[];
  final count = participants.length;
  
  // Validate power of 2
  if (count & (count - 1) != 0) {
    throw Exception('Count must be power of 2');
  }

  // Calculate rounds
  final totalRounds = log(count) / log(2);

  // Round 1: Seed matches
  for (int i = 0; i < count; i += 2) {
    matches.add(Match(
      id: 'match_r1_m${i ~/ 2}',
      round: 1,
      matchNumber: i ~/ 2,
      playerAId: participants[i].id,
      playerBId: participants[i + 1].id,
    ));
  }

  // Subsequent rounds: Winner brackets
  int currentRoundSize = count ~/ 2;
  for (int round = 2; round <= totalRounds; round++) {
    for (int i = 0; i < currentRoundSize; i++) {
      final parentMatch1 = matches[...];  // Previous match 1
      final parentMatch2 = matches[...];  // Previous match 2
      
      matches.add(Match(
        id: 'match_r${round}_m$i',
        round: round,
        matchNumber: i,
        parentMatch1Id: parentMatch1.id,
        parentMatch2Id: parentMatch2.id,
      ));
    }
    currentRoundSize ~/= 2;
  }

  return matches;
}
```

**Example (4 players):**
```
Round 1:
  Match 1: P1 vs P2
  Match 2: P3 vs P4

Round 2 (Finals):
  Match 3: Winner(Match 1) vs Winner(Match 2)
```

### **Winner Advancement Algorithm**

Promotes winner to next round:

```dart
void advancePlayerToNextRound(
  List<Match> matches,
  String winningPlayerId,
  String currentMatchId,
) {
  final currentMatch = matches.firstWhere((m) => m.id == currentMatchId);
  final nextRoundNumber = currentMatch.round + 1;

  // Find next round match that references this match
  for (var match in matches) {
    if (match.round == nextRoundNumber) {
      if (match.parentMatch1Id == currentMatchId && match.playerAId == null) {
        // Update player A slot
        match.playerAId = winningPlayerId;
        break;
      } else if (match.parentMatch2Id == currentMatchId && match.playerBId == null) {
        // Update player B slot
        match.playerBId = winningPlayerId;
        break;
      }
    }
  }
}
```

### **Score Validation Algorithm**

Determines winner based on series:

```dart
void updateMatchScore(String matchId, bool incrementPlayerA) {
  final match = tournament.matches.firstWhere((m) => m.id == matchId);
  final winningScore = tournament.bestOfSeries.maxScore;
  
  if (incrementPlayerA) {
    match.playerAScore++;
  } else {
    match.playerBScore++;
  }

  // Check if someone won
  if (match.playerAScore >= winningScore) {
    match.winnerId = match.playerAId;
    match.isLocked = true;
    advancePlayerToNextRound(match.playerAId, matchId);
    checkIfTournamentComplete();
  } else if (match.playerBScore >= winningScore) {
    match.winnerId = match.playerBId;
    match.isLocked = true;
    advancePlayerToNextRound(match.playerBId, matchId);
    checkIfTournamentComplete();
  }
  
  saveToRepository();
}
```

---

## 🧪 Testing Guide

### **Unit Tests**

```dart
// test/models/tournament_test.dart
void main() {
  test('Participant serialization', () {
    final p = Participant(id: 'p1', name: 'Alice', seed: 1);
    final json = p.toJson();
    final p2 = Participant.fromJson(json);
    expect(p2.name, 'Alice');
  });

  test('Bracket generation - 4 players', () {
    final participants = [
      Participant(id: 'p1', name: 'A', seed: 1),
      Participant(id: 'p2', name: 'B', seed: 2),
      Participant(id: 'p3', name: 'C', seed: 3),
      Participant(id: 'p4', name: 'D', seed: 4),
    ];
    
    final matches = BracketGenerator.generateBracket(participants);
    expect(matches.length, 3);      // Round 1: 2, Round 2: 1
    expect(matches[0].round, 1);
    expect(matches[2].round, 2);
  });

  test('Winner advancement', () {
    // Create matches and advance player
    final matches = [...];
    final match1 = matches[0];
    
    BracketGenerator.advancePlayerToNextRound(
      matches,
      match1.playerAId!,
      match1.id,
    );
    
    final match2 = matches[2]; // Finals
    expect(match2.playerAId, match1.playerAId);
  });
}
```

### **Widget Tests**

```dart
// test/widgets/match_card_test.dart
void main() {
  testWidgets('MatchCard displays player names and scores', (tester) async {
    final match = Match(
      id: 'm1',
      round: 1,
      matchNumber: 0,
      playerAId: 'p1',
      playerBId: 'p2',
      playerAScore: 2,
      playerBScore: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _buildMatchCard(match),
        ),
      ),
    );

    expect(find.text('Player 1'), findsOneWidget);
    expect(find.text('Player 2'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });
}
```

### **Integration Tests**

```dart
// test_driver/app_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Complete tournament flow', (tester) async {
    await tester.pumpWidget(const MyApp());
    
    // Tap create tournament
    await tester.tap(find.text('Yeni Turnuva Oluştur'));
    await tester.pumpAndSettle();
    
    // Fill form
    await tester.enterText(
      find.byType(TextField).first,
      'Test Tournament',
    );
    
    // Select players
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    
    // Create
    await tester.tap(find.text('Turnuvayı Başlat'));
    await tester.pumpAndSettle();
    
    // Verify bracket screen
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });
}
```

---

## 📝 Implementation Checklist

- [x] Setup Flutter project structure
- [x] Create all data models (Participant, Match, Tournament)
- [x] Implement LocalTournamentRepository
- [x] Implement TournamentProvider
- [x] Create HomeScreen
- [x] Create CreateTournamentScreen
- [x] Create ViewTournamentsScreen
- [x] Create TournamentBracketScreen with InteractiveViewer
- [x] Implement bracket generation algorithm
- [x] Implement score update logic
- [x] Implement auto-advance logic
- [ ] Add unit tests
- [ ] Add widget tests
- [ ] Add integration tests
- [ ] Polish UI animations
- [ ] Add loading indicators
- [ ] Add error handling
- [ ] Build for desktop (Linux/Windows)
- [ ] Build for mobile (Android/iOS)
- [ ] Deploy to app stores

---

## 🎓 Learning Resources

### Dart & Flutter
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Provider Package Guide](https://pub.dev/packages/provider)

### Architecture
- [Clean Architecture in Flutter](https://resocoder.com/flutter-clean-architecture)
- [State Management Comparison](https://flutter.dev/docs/development/data-and-backend/state-mgmt)

### UI/UX
- [Material Design 3](https://m3.material.io/)
- [Flutter Layouts](https://flutter.dev/docs/development/ui/widgets/layout)

---

**Last Updated:** April 13, 2026  
**Version:** 1.0.0
