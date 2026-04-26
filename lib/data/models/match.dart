class Match {
  final String id;
  final int round; // Which round (1 = first round, 2 = semifinals, etc.)
  final int matchNumber; // Position in the round (0-based)
  final String? playerAId;
  final String? playerBId;
  final int playerAScore;
  final int playerBScore;
  final String? winnerId; // Null if match is not yet decided
  final bool isLocked; // True if match is completed

  // References to the matches that fed into this one (in the previous round)
  final String? parentMatch1Id; // From match that came before in bracket
  final String? parentMatch2Id;

  const Match({
    required this.id,
    required this.round,
    required this.matchNumber,
    this.playerAId,
    this.playerBId,
    this.playerAScore = 0,
    this.playerBScore = 0,
    this.winnerId,
    this.isLocked = false,
    this.parentMatch1Id,
    this.parentMatch2Id,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String,
      round: json['round'] as int,
      matchNumber: json['matchNumber'] as int,
      playerAId: json['playerAId'] as String?,
      playerBId: json['playerBId'] as String?,
      playerAScore: json['playerAScore'] as int? ?? 0,
      playerBScore: json['playerBScore'] as int? ?? 0,
      winnerId: json['winnerId'] as String?,
      isLocked: json['isLocked'] as bool? ?? false,
      parentMatch1Id: json['parentMatch1Id'] as String?,
      parentMatch2Id: json['parentMatch2Id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'round': round,
      'matchNumber': matchNumber,
      'playerAId': playerAId,
      'playerBId': playerBId,
      'playerAScore': playerAScore,
      'playerBScore': playerBScore,
      'winnerId': winnerId,
      'isLocked': isLocked,
      'parentMatch1Id': parentMatch1Id,
      'parentMatch2Id': parentMatch2Id,
    };
  }

  Match copyWith({
    String? id,
    int? round,
    int? matchNumber,
    String? playerAId,
    String? playerBId,
    int? playerAScore,
    int? playerBScore,
    String? winnerId,
    bool? isLocked,
    String? parentMatch1Id,
    String? parentMatch2Id,
  }) {
    return Match(
      id: id ?? this.id,
      round: round ?? this.round,
      matchNumber: matchNumber ?? this.matchNumber,
      playerAId: playerAId ?? this.playerAId,
      playerBId: playerBId ?? this.playerBId,
      playerAScore: playerAScore ?? this.playerAScore,
      playerBScore: playerBScore ?? this.playerBScore,
      winnerId: winnerId ?? this.winnerId,
      isLocked: isLocked ?? this.isLocked,
      parentMatch1Id: parentMatch1Id ?? this.parentMatch1Id,
      parentMatch2Id: parentMatch2Id ?? this.parentMatch2Id,
    );
  }

  /// Check if both players are ready (not null, not empty, not "TBD")
  bool get isReady {
    final playerAReady =
        playerAId != null && playerAId!.isNotEmpty && playerAId != 'TBD';
    final playerBReady =
        playerBId != null && playerBId!.isNotEmpty && playerBId != 'TBD';
    return playerAReady && playerBReady;
  }

  @override
  String toString() =>
      'Match(id: $id, round: $round, matchNumber: $matchNumber)';
}
