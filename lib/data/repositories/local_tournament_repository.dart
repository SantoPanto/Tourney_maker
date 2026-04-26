import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import '../models/tournament.dart';

class LocalTournamentRepository {
  /// Subfolder name where tournament files are stored
  static const String _tournamentFolder = 'tournaments';

  /// Get the directory where tournament files are stored
  Future<Directory> _getTournamentDirectory() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final tournamentDir = Directory('${appDocDir.path}/$_tournamentFolder');

    // Create the directory if it doesn't exist
    if (!await tournamentDir.exists()) {
      await tournamentDir.create(recursive: true);
    }

    return tournamentDir;
  }

  /// Get the file for a specific tournament
  Future<File> _getTournamentFile(String tournamentId) async {
    final dir = await _getTournamentDirectory();
    return File('${dir.path}/$tournamentId.json');
  }

  /// Save a tournament to local storage
  Future<void> saveTournament(Tournament tournament) async {
    try {
      final file = await _getTournamentFile(tournament.id);
      final jsonString = jsonEncode(tournament.toJson());
      await file.writeAsString(jsonString);
    } catch (e) {
      throw Exception('Failed to save tournament: $e');
    }
  }

  /// Load a tournament by ID
  Future<Tournament?> loadTournament(String tournamentId) async {
    try {
      final file = await _getTournamentFile(tournamentId);

      if (!await file.exists()) {
        return null;
      }

      final jsonString = await file.readAsString();
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return Tournament.fromJson(json);
    } catch (e) {
      throw Exception('Failed to load tournament: $e');
    }
  }

  /// Get all saved tournaments (returns list of tournament IDs and basic info)
  Future<List<Map<String, dynamic>>> getAllTournaments() async {
    try {
      final dir = await _getTournamentDirectory();
      final files = dir.listSync();

      final tournaments = <Map<String, dynamic>>[];

      for (var file in files) {
        if (file is File && file.path.endsWith('.json')) {
          try {
            final jsonString = await file.readAsString();
            final json = jsonDecode(jsonString) as Map<String, dynamic>;

            tournaments.add({
              'id': json['id'],
              'name': json['name'],
              'playerCount': json['playerCount'],
              'createdAt': json['createdAt'],
              'isCompleted': json['winnerId'] != null,
              'winnerId': json['winnerId'],
            });
          } catch (e) {
            // Skip malformed files
            continue;
          }
        }
      }

      return tournaments;
    } catch (e) {
      throw Exception('Failed to get tournaments: $e');
    }
  }

  /// Delete a tournament
  Future<void> deleteTournament(String tournamentId) async {
    try {
      final file = await _getTournamentFile(tournamentId);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete tournament: $e');
    }
  }

  /// Check if a tournament exists
  Future<bool> tournamentExists(String tournamentId) async {
    try {
      final file = await _getTournamentFile(tournamentId);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}
