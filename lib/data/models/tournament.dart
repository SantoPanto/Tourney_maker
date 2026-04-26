import 'match.dart';
import 'participant.dart';

enum BestOfSeries {
  bo3(3, 'Bo3'),
  bo5(5, 'Bo5'),
  bo7(7, 'Bo7'),
  bo9(9, 'Bo9'),
  bo11(11, 'Bo11');

  final int winningScore;
  final String displayName;

  const BestOfSeries(this.winningScore, this.displayName);

  static BestOfSeries fromString(String value) {
    return BestOfSeries.values.firstWhere(
      (series) => series.name == value,
      orElse: () => bo5,
    );
  }

  int get maxScore {
    return (winningScore ~/ 2) + 1;
  }
}

class Tournament {
  final String id;
  final String name;
  final int playerCount; // 2, 4, 8, 16, 32, 64, 128
  final BestOfSeries bestOfSeries;
  final List<Participant> participants;
  final List<Match> matches;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? winnerId;

  const Tournament({
    required this.id,
    required this.name,
    required this.playerCount,
    required this.bestOfSeries,
    required this.participants,
    required this.matches,
    required this.createdAt,
    this.completedAt,
    this.winnerId,
  });

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'] as String,
      name: json['name'] as String,
      playerCount: json['playerCount'] as int,
      bestOfSeries: BestOfSeries.fromString(json['bestOfSeries'] as String),
      participants: (json['participants'] as List<dynamic>)
          .map((p) => Participant.fromJson(p as Map<String, dynamic>))
          .toList(),
      matches: (json['matches'] as List<dynamic>)
          .map((m) => Match.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      winnerId: json['winnerId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'playerCount': playerCount,
      'bestOfSeries': bestOfSeries.name,
      'participants': participants.map((p) => p.toJson()).toList(),
      'matches': matches.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'winnerId': winnerId,
    };
  }

  Tournament copyWith({
    String? id,
    String? name,
    int? playerCount,
    BestOfSeries? bestOfSeries,
    List<Participant>? participants,
    List<Match>? matches,
    DateTime? createdAt,
    DateTime? completedAt,
    String? winnerId,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      playerCount: playerCount ?? this.playerCount,
      bestOfSeries: bestOfSeries ?? this.bestOfSeries,
      participants: participants ?? this.participants,
      matches: matches ?? this.matches,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      winnerId: winnerId ?? this.winnerId,
    );
  }

  bool get isCompleted => winnerId != null && completedAt != null;

  @override
  String toString() =>
      'Tournament(id: $id, name: $name, playerCount: $playerCount)';
}
