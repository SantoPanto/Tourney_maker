import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/match.dart';
import '../data/models/participant.dart';
import '../providers/tournament_provider.dart';
import '../utils/app_theme.dart';

class TournamentBracketScreen extends StatefulWidget {
  const TournamentBracketScreen({super.key});

  @override
  State<TournamentBracketScreen> createState() =>
      _TournamentBracketScreenState();
}

class _TournamentBracketScreenState extends State<TournamentBracketScreen> {
  bool _showPlayerNumbers = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<TournamentProvider>(
          builder: (context, provider, child) {
            return Text(
                provider.currentTournament?.name ?? 'Tournament Bracket');
          },
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          Consumer<TournamentProvider>(
            builder: (context, provider, child) {
              if (provider.currentTournament?.isCompleted == true) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Tooltip(
                      message: 'Tournament Complete',
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.2),
                          border: Border.all(color: AppTheme.successColor),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.successColor,
                              size: 18,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Tamamlandı',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: Consumer<TournamentProvider>(
        builder: (context, provider, child) {
          final tournament = provider.currentTournament;

          if (tournament == null) {
            return const Center(
              child: Text('No tournament loaded'),
            );
          }

          // Organize matches by round for easy rendering
          final matchesByRound = <int, List<Match>>{};
          for (var match in tournament.matches) {
            if (!matchesByRound.containsKey(match.round)) {
              matchesByRound[match.round] = [];
            }
            matchesByRound[match.round]!.add(match);
          }

          final maxRound = matchesByRound.keys.reduce((a, b) => a > b ? a : b);

          return Column(
            children: [
              // Tournament Info
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Best Of ${tournament.bestOfSeries.displayName}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                _showPlayerNumbers
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                                color: AppTheme.primaryColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _showPlayerNumbers = !_showPlayerNumbers;
                                });
                              },
                              tooltip: _showPlayerNumbers
                                  ? 'Hide player numbers'
                                  : 'Show player numbers',
                              padding: const EdgeInsets.all(8),
                              constraints: const BoxConstraints(
                                  minWidth: 0, minHeight: 0),
                            ),
                          ],
                        ),
                        if (tournament.isCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.successColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Winner: ${tournament.participants.firstWhere((p) => p.id == tournament.winnerId).name}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Bracket View
              Expanded(
                child: InteractiveViewer(
                  minScale: 0.1,
                  maxScale: 2.0,
                  constrained: false,
                  boundaryMargin: const EdgeInsets.all(500),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Builder(
                      builder: (context) {
                        // Calculate the total height needed based on Round 1 match count
                        final round1Matches = matchesByRound[1] ?? [];
                        const matchCardHeight =
                            120.0; // Estimated height for match node + spacing
                        final totalBracketHeight =
                            (round1Matches.length * matchCardHeight) +
                                40.0; // +40 for title padding

                        return SizedBox(
                          height: totalBracketHeight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              maxRound,
                              (roundIndex) {
                                final round = roundIndex + 1;
                                final matches = matchesByRound[round] ?? [];

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24.0),
                                  child: _buildRoundColumn(
                                    context,
                                    provider,
                                    round,
                                    matches,
                                    maxRound,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRoundColumn(
    BuildContext context,
    TournamentProvider provider,
    int round,
    List<Match> matches,
    int maxRound,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // Round Title
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Text(
            round == maxRound ? 'FINAL' : 'Round $round',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.accentColor,
            ),
          ),
        ),

        // Matches
        ...List.generate(
          matches.length,
          (matchIndex) {
            final match = matches[matchIndex];

            return _buildMatchCard(
                context, provider, match, _showPlayerNumbers);
          },
        ),
      ],
    );
  }

  Widget _buildMatchCard(
    BuildContext context,
    TournamentProvider provider,
    Match match,
    bool showPlayerNumbers,
  ) {
    final tournament = provider.currentTournament!;
    final playerA = provider.getParticipant(match.playerAId);
    final playerB = provider.getParticipant(match.playerBId);
    final winningScore = tournament.bestOfSeries.maxScore;

    return Container(
      width: 280,
      decoration: BoxDecoration(
        border: Border.all(
          color: match.isLocked ? AppTheme.lockedColor : AppTheme.primaryColor,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
        color: match.isLocked
            ? AppTheme.cardColor.withValues(alpha: 0.5)
            : AppTheme.cardColor,
      ),
      child: Column(
        children: [
          // Player A
          _buildPlayerRow(
            context,
            provider,
            match,
            true,
            playerA,
            match.playerAScore,
            winningScore,
            match.winnerId == match.playerAId,
            showPlayerNumbers,
          ),

          // Divider
          Divider(
            height: 0,
            color: Colors.grey[700],
          ),

          // Player B
          _buildPlayerRow(
            context,
            provider,
            match,
            false,
            playerB,
            match.playerBScore,
            winningScore,
            match.winnerId == match.playerBId,
            showPlayerNumbers,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow(
    BuildContext context,
    TournamentProvider provider,
    Match match,
    bool isPlayerA,
    Participant? player,
    int score,
    int winningScore,
    bool isWinner,
    bool showPlayerNumbers,
  ) {
    final tournament = provider.currentTournament!;
    final isEmptySlot = player == null;
    final textColor = isWinner ? AppTheme.successColor : Colors.white70;

    // Get player number if showing numbers
    String playerDisplayName;
    if (isEmptySlot) {
      playerDisplayName = '(TBD)';
    } else {
      final displayName = isWinner ? '${player.name} ✓' : player.name;

      if (showPlayerNumbers &&
          player.name.isNotEmpty &&
          player.name != 'TBD' &&
          player.name != '(TBD)') {
        // Use player ID (unique identifier) instead of name to avoid duplicates
        final playerIndex =
            tournament.participants.indexWhere((p) => p.id == player.id) + 1;
        playerDisplayName = '#$playerIndex  $displayName';
      } else {
        playerDisplayName = displayName;
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWinner
            ? AppTheme.successColor.withValues(alpha: 0.1)
            : (isPlayerA ? AppTheme.playerAColor : AppTheme.playerBColor)
                .withValues(alpha: 0.05),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Edit Button
          if (!isEmptySlot &&
              player.name.isNotEmpty &&
              player.name != 'TBD' &&
              player.name != '(TBD)')
            IconButton(
              icon: const Icon(Icons.edit),
              iconSize: 18,
              onPressed: () {
                _showEditPlayerDialog(
                  context,
                  provider,
                  match,
                  isPlayerA,
                  player,
                  score,
                );
              },
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              color: AppTheme.primaryColor,
            )
          else
            const SizedBox(width: 32),

          // Player Name
          Expanded(
            child: Text(
              playerDisplayName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isWinner ? FontWeight.w700 : FontWeight.w600,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),

          // Score
          Row(
            children: [
              Container(
                width: 40,
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: isWinner
                      ? AppTheme.successColor.withValues(alpha: 0.3)
                      : Colors.grey[800],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isWinner ? AppTheme.successColor : Colors.grey[700]!,
                  ),
                ),
                child: Text(
                  '$score',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isWinner ? AppTheme.successColor : Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Score Increment Button
              if (!match.isLocked && !isEmptySlot && match.isReady)
                GestureDetector(
                  onTap: () {
                    provider.updateMatchScore(
                      matchId: match.id,
                      incrementPlayerA: isPlayerA,
                    );
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.add,
                    size: 18,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditPlayerDialog(
    BuildContext context,
    TournamentProvider provider,
    Match match,
    bool isPlayerA,
    Participant player,
    int currentScore,
  ) {
    final tournament = provider.currentTournament;
    if (tournament == null) return;

    final nameController = TextEditingController(text: player.name);
    final scoreController =
        TextEditingController(text: currentScore.toString());
    final winningScore = (tournament.bestOfSeries.winningScore ~/ 2) + 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            bool isScoreValid = true;
            String? scoreError;

            try {
              final score = int.parse(scoreController.text);
              if (score < 0 || score > winningScore) {
                isScoreValid = false;
                scoreError = 'Skor 0 ile $winningScore arasında olmalıdır';
              }
            } catch (e) {
              isScoreValid = false;
              scoreError = 'Geçerli bir skor girin';
            }

            return AlertDialog(
              title: const Text('Oyuncuyu Düzenle'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Oyuncu Adı',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: scoreController,
                    decoration: InputDecoration(
                      labelText: 'Skor',
                      border: const OutlineInputBorder(),
                      errorText: scoreError,
                      helperText: '0 - $winningScore',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                ElevatedButton(
                  onPressed:
                      isScoreValid && nameController.text.trim().isNotEmpty
                          ? () {
                              final newName = nameController.text.trim();
                              final newScore = int.parse(scoreController.text);

                              provider.updatePlayerNameAndScore(
                                matchId: match.id,
                                playerId: player.id,
                                newName: newName,
                                newScore: newScore,
                                isPlayerA: isPlayerA,
                              );
                              Navigator.pop(context);
                            }
                          : null,
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
