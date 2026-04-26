import 'dart:math';
import '../data/models/match.dart';
import '../data/models/participant.dart';

class BracketGenerator {
  /// Generates a unique ID for matches
  static String _generateId(int round, int matchNumber) {
    return 'match_r${round}_m$matchNumber';
  }

  /// Generates a tournament bracket with all matches for the given participants.
  /// Returns a list of all matches arranged by round.
  static List<Match> generateBracket(List<Participant> participants) {
    final List<Match> matches = [];

    // Validate player count is a power of 2
    final count = participants.length;
    if (count == 0 || (count & (count - 1)) != 0) {
      throw ArgumentError('Participant count must be a power of 2');
    }

    // Calculate the number of rounds
    final totalRounds = log(count) / log(2);
    final rounds = totalRounds.toInt();

    // First round matches
    for (int i = 0; i < count; i += 2) {
      final matchId = _generateId(1, i ~/ 2);
      matches.add(
        Match(
          id: matchId,
          round: 1,
          matchNumber: i ~/ 2,
          playerAId: participants[i].id,
          playerBId: participants[i + 1].id,
        ),
      );
    }

    // Generate subsequent rounds
    int currentRoundSize = count ~/ 2;
    for (int round = 2; round <= rounds; round++) {
      final previousRoundSize = currentRoundSize;
      currentRoundSize = currentRoundSize ~/ 2;
      for (int i = 0; i < currentRoundSize; i++) {
        final matchId = _generateId(round, i);
        final parentMatch1 =
            matches[matches.length - previousRoundSize + i * 2];
        final parentMatch2 =
            matches[matches.length - previousRoundSize + i * 2 + 1];

        matches.add(
          Match(
            id: matchId,
            round: round,
            matchNumber: i,
            parentMatch1Id: parentMatch1.id,
            parentMatch2Id: parentMatch2.id,
          ),
        );
      }
    }

    return matches;
  }

  /// Advances a player to the next round when they win.
  /// Uses the binary tree advancement logic:
  /// - Match at index N advances to match at index (N ~/ 2) in the next round
  /// - If N is EVEN, winner becomes playerA (top slot)
  /// - If N is ODD, winner becomes playerB (bottom slot)
  static void advancePlayerToNextRound(
    List<Match> matches,
    String winningPlayerId,
    String currentMatchId,
  ) {
    // Find the current match
    final currentMatch = matches.firstWhere((m) => m.id == currentMatchId);
    final nextRoundNumber = currentMatch.round + 1;

    // Calculate the next match based on binary tree advancement
    // Match at index N goes to match at index (N ~/ 2)
    final nextMatchNumber = currentMatch.matchNumber ~/ 2;

    // Find the next match by round and match number
    final nextMatch = matches.firstWhere(
      (m) => m.round == nextRoundNumber && m.matchNumber == nextMatchNumber,
      orElse: () => throw Exception(
        'Next match not found: round=$nextRoundNumber, matchNumber=$nextMatchNumber',
      ),
    );

    final nextMatchIndex = matches.indexOf(nextMatch);

    // Determine if the winner goes to playerA or playerB
    // Even indices (0, 2, 4...) go to playerA
    // Odd indices (1, 3, 5...) go to playerB
    if (currentMatch.matchNumber.isEven) {
      // Winner goes to playerA slot in next match
      matches[nextMatchIndex] = nextMatch.copyWith(playerAId: winningPlayerId);
    } else {
      // Winner goes to playerB slot in next match
      matches[nextMatchIndex] = nextMatch.copyWith(playerBId: winningPlayerId);
    }
  }
}
