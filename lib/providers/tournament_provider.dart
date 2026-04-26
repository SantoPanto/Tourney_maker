import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/models/match.dart';
import '../data/models/participant.dart';
import '../data/models/tournament.dart';
import '../data/repositories/local_tournament_repository.dart';
import '../utils/bracket_generator.dart';

class TournamentProvider extends ChangeNotifier {
  final LocalTournamentRepository _repository = LocalTournamentRepository();

  Tournament? _currentTournament;
  List<Map<String, dynamic>> _savedTournaments = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Tournament? get currentTournament => _currentTournament;
  List<Map<String, dynamic>> get savedTournaments => _savedTournaments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all saved tournaments
  Future<void> loadAllTournaments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _savedTournaments = await _repository.getAllTournaments();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load a specific tournament by ID
  Future<void> loadTournament(String tournamentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentTournament = await _repository.loadTournament(tournamentId);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _currentTournament = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new tournament
  Future<void> createTournament({
    required String name,
    required int playerCount,
    required BestOfSeries bestOfSeries,
    required List<String> participantNames,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate inputs
      if (name.isEmpty) {
        throw Exception('Tournament name cannot be empty');
      }
      if (participantNames.isEmpty || participantNames.length != playerCount) {
        throw Exception('Invalid participant count');
      }
      if (participantNames.any((name) => name.trim().isEmpty)) {
        throw Exception('All participant names must be non-empty');
      }

      // Generate tournament ID
      final tournamentId =
          'tournament_${DateTime.now().millisecondsSinceEpoch}';

      // Create participants
      final participants = <Participant>[];
      for (int i = 0; i < participantNames.length; i++) {
        participants.add(
          Participant(
            id: 'participant_${i}_${DateTime.now().millisecondsSinceEpoch}',
            name: participantNames[i].trim(),
            seed: i + 1,
          ),
        );
      }

      // Generate bracket matches
      final matches = BracketGenerator.generateBracket(participants);

      // Create tournament
      _currentTournament = Tournament(
        id: tournamentId,
        name: name.trim(),
        playerCount: playerCount,
        bestOfSeries: bestOfSeries,
        participants: participants,
        matches: matches,
        createdAt: DateTime.now(),
      );

      // Save to repository
      await _repository.saveTournament(_currentTournament!);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _currentTournament = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update a match score
  Future<void> updateMatchScore({
    required String matchId,
    required bool incrementPlayerA,
  }) async {
    if (_currentTournament == null) {
      _errorMessage = 'No tournament loaded';
      notifyListeners();
      return;
    }

    try {
      final matchIndex =
          _currentTournament!.matches.indexWhere((m) => m.id == matchId);
      if (matchIndex == -1) {
        throw Exception('Match not found');
      }

      final match = _currentTournament!.matches[matchIndex];

      // Validate that both players are present and ready
      if (!match.isReady) {
        _errorMessage = 'Both players must be assigned before scoring';
        notifyListeners();
        return;
      }

      // Cannot update a locked match
      if (match.isLocked) {
        _errorMessage = 'This match is already completed';
        notifyListeners();
        return;
      }

      int newPlayerAScore = match.playerAScore;
      int newPlayerBScore = match.playerBScore;

      if (incrementPlayerA) {
        newPlayerAScore++;
      } else {
        newPlayerBScore++;
      }

      // Check if someone won
      final winningScore = _currentTournament!.bestOfSeries.maxScore;
      String? winnerId;
      bool isLocked = false;

      if (newPlayerAScore >= winningScore) {
        winnerId = match.playerAId;
        isLocked = true;
      } else if (newPlayerBScore >= winningScore) {
        winnerId = match.playerBId;
        isLocked = true;
      }

      // Update match
      final updatedMatch = match.copyWith(
        playerAScore: newPlayerAScore,
        playerBScore: newPlayerBScore,
        winnerId: winnerId,
        isLocked: isLocked,
      );

      _currentTournament!.matches[matchIndex] = updatedMatch;

      // If match is won, advance player to next round
      if (winnerId != null && isLocked) {
        BracketGenerator.advancePlayerToNextRound(
          _currentTournament!.matches,
          winnerId,
          matchId,
        );

        // Check if tournament is complete (finals winner)
        _checkIfTournamentComplete();
      }

      // Save state
      await _repository.saveTournament(_currentTournament!);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Check if tournament is complete
  void _checkIfTournamentComplete() {
    if (_currentTournament == null) return;

    // Find the final match (highest round number with only 1 match)
    final sortedMatches = List<Match>.from(_currentTournament!.matches);
    sortedMatches.sort((a, b) => b.round.compareTo(a.round));

    if (sortedMatches.isNotEmpty) {
      final finalMatch = sortedMatches.first;

      if (finalMatch.winnerId != null && finalMatch.isLocked) {
        // Tournament is complete!
        _currentTournament = _currentTournament!.copyWith(
          winnerId: finalMatch.winnerId,
          completedAt: DateTime.now(),
        );
      }
    }
  }

  /// Reset score for a match
  Future<void> resetMatchScore(String matchId) async {
    if (_currentTournament == null) {
      _errorMessage = 'No tournament loaded';
      notifyListeners();
      return;
    }

    try {
      final matchIndex =
          _currentTournament!.matches.indexWhere((m) => m.id == matchId);
      if (matchIndex == -1) {
        throw Exception('Match not found');
      }

      final match = _currentTournament!.matches[matchIndex];

      // Reset the match
      final updatedMatch = match.copyWith(
        playerAScore: 0,
        playerBScore: 0,
        winnerId: null,
        isLocked: false,
      );

      _currentTournament!.matches[matchIndex] = updatedMatch;

      // Clear players from next round that were advanced from this match
      _clearNextRoundPlayers(matchId);

      await _repository.saveTournament(_currentTournament!);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Clear players from next round matches that were fed by this match
  void _clearNextRoundPlayers(String currentMatchId) {
    if (_currentTournament == null) return;

    final currentMatch =
        _currentTournament!.matches.firstWhere((m) => m.id == currentMatchId);

    // Find and clear matches in the next round that reference this match
    for (int i = 0; i < _currentTournament!.matches.length; i++) {
      final match = _currentTournament!.matches[i];

      if (match.round == currentMatch.round + 1) {
        if (match.parentMatch1Id == currentMatchId && match.playerAId != null) {
          // Clear player A but only if it was advanced from this match
          final updatedMatch = match.copyWith(playerAId: null);
          _currentTournament!.matches[i] = updatedMatch;
        } else if (match.parentMatch2Id == currentMatchId &&
            match.playerBId != null) {
          // Clear player B but only if it was advanced from this match
          final updatedMatch = match.copyWith(playerBId: null);
          _currentTournament!.matches[i] = updatedMatch;
        }
      }
    }
  }

  /// Delete a tournament
  Future<void> deleteTournament(String tournamentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTournament(tournamentId);

      if (_currentTournament?.id == tournamentId) {
        _currentTournament = null;
      }

      await loadAllTournaments();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear current tournament
  void clearCurrentTournament() {
    _currentTournament = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Get a participant by ID
  Participant? getParticipant(String? participantId) {
    if (participantId == null || _currentTournament == null) return null;

    try {
      return _currentTournament!.participants
          .firstWhere((p) => p.id == participantId);
    } catch (e) {
      return null;
    }
  }

  /// Get formatted tournament info
  String getTournamentInfo() {
    if (_currentTournament == null) return '';

    final formatter = DateFormat('MMM dd, yyyy');
    final created = formatter.format(_currentTournament!.createdAt);

    return '${_currentTournament!.name} (${_currentTournament!.playerCount} players) - Created $created';
  }
}
