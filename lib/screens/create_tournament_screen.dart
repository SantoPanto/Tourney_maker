import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/tournament.dart';
import '../providers/tournament_provider.dart';
import '../utils/app_theme.dart';
import 'tournament_bracket_screen.dart';

class CreateTournamentScreen extends StatefulWidget {
  const CreateTournamentScreen({Key? key}) : super(key: key);

  @override
  State<CreateTournamentScreen> createState() => _CreateTournamentScreenState();
}

class _CreateTournamentScreenState extends State<CreateTournamentScreen> {
  late TextEditingController _tournamentNameController;
  int _playerCount = 4;
  BestOfSeries _bestOfSeries = BestOfSeries.bo5;
  late List<TextEditingController> _playerNameControllers;
  bool _isCreating = false;

  final _playerCountOptions = [2, 4, 8, 16, 32, 64, 128];

  @override
  void initState() {
    super.initState();
    _tournamentNameController = TextEditingController();
    _initializePlayerControllers();
  }

  void _initializePlayerControllers() {
    _playerNameControllers = List.generate(
      _playerCount,
      (index) => TextEditingController(),
    );
  }

  void _resizePlayerList(int newSize) {
    setState(() {
      final currentSize = _playerNameControllers.length;

      if (newSize > currentSize) {
        // GROWING: Add new empty controllers
        for (int i = currentSize; i < newSize; i++) {
          _playerNameControllers.add(TextEditingController());
        }
      } else if (newSize < currentSize) {
        // SHRINKING: Dispose and remove excess controllers
        for (int i = newSize; i < currentSize; i++) {
          _playerNameControllers[i].dispose();
        }
        // Remove excess items from the list
        _playerNameControllers.removeRange(newSize, currentSize);
      }

      // Update player count AFTER resizing the controllers list
      _playerCount = newSize;
    });
  }

  void _updatePlayerCount(int newCount) {
    if (_playerCount != newCount) {
      _resizePlayerList(newCount);
    }
  }

  Future<void> _createTournament() async {
    try {
      // Validate tournament name
      if (_tournamentNameController.text.trim().isEmpty) {
        _showSnackBar(
          'Turnuva adı boş olamaz.',
          isError: true,
        );
        return;
      }

      // Validate player count matches controllers
      if (_playerNameControllers.length != _playerCount) {
        _showSnackBar(
          'Bir hata oluştu. Lütfen sayfayı yenileyin.',
          isError: true,
        );
        return;
      }

      // Validate all player names are filled
      final playerNames = <String>[];
      for (int i = 0; i < _playerNameControllers.length; i++) {
        final name = _playerNameControllers[i].text.trim();
        if (name.isEmpty) {
          _showSnackBar(
            'Lütfen tüm oyuncu isimlerini eksiksiz girin.',
            isError: true,
          );
          return;
        }
        playerNames.add(name);
      }

      setState(() => _isCreating = true);

      // Create the tournament
      final provider = context.read<TournamentProvider>();
      await provider.createTournament(
        name: _tournamentNameController.text.trim(),
        playerCount: _playerCount,
        bestOfSeries: _bestOfSeries,
        participantNames: playerNames,
      );

      if (!mounted) return;

      // Check if tournament was created successfully
      if (provider.currentTournament != null) {
        // Refresh the saved tournaments list for the parent screen
        await provider.loadAllTournaments();

        // Navigate to bracket screen and pop back with result=true
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const TournamentBracketScreen(),
          ),
        );
      } else if (provider.errorMessage != null &&
          provider.errorMessage!.isNotEmpty) {
        // Show provider error
        _showSnackBar(
          provider.errorMessage!,
          isError: true,
        );
      } else {
        // Unknown error
        _showSnackBar(
          'Turnuva oluşturulurken bir hata oluştu.',
          isError: true,
        );
      }
    } on Exception catch (e) {
      // Catch any unexpected exceptions
      _showSnackBar(
        'Turnuva oluşturulurken bir hata oluştu: ${e.toString()}',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _tournamentNameController.dispose();
    for (var controller in _playerNameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Turnuva Oluştur'),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tournament Name
            _buildSectionTitle('Turnuva Adı'),
            const SizedBox(height: 8),
            TextField(
              controller: _tournamentNameController,
              decoration: InputDecoration(
                hintText: 'örneğin: "E-Sports Championship 2024"',
                prefixIcon: const Icon(Icons.sports_esports,
                    color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 24),

            // Player Count
            _buildSectionTitle('Oyuncu Sayısı'),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _playerCountOptions
                    .map((count) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(count.toString()),
                            selected: _playerCount == count,
                            onSelected: (selected) {
                              if (selected) _updatePlayerCount(count);
                            },
                            selectedColor: AppTheme.primaryColor,
                            backgroundColor: AppTheme.cardColor,
                            labelStyle: TextStyle(
                              color: _playerCount == count
                                  ? Colors.white
                                  : Colors.grey[300],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Best Of Series
            _buildSectionTitle('Best Of Serisi'),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: BestOfSeries.values
                    .map((series) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(series.displayName),
                            selected: _bestOfSeries == series,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _bestOfSeries = series);
                              }
                            },
                            selectedColor: AppTheme.secondaryColor,
                            backgroundColor: AppTheme.cardColor,
                            labelStyle: TextStyle(
                              color: _bestOfSeries == series
                                  ? Colors.white
                                  : Colors.grey[300],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Player Names
            _buildSectionTitle('Oyuncu Adları'),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _playerNameControllers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                // Bounds check to prevent RangeError
                if (index < 0 || index >= _playerNameControllers.length) {
                  return const SizedBox.shrink();
                }
                return Row(
                  children: [
                    // Player Index Number
                    Container(
                      width: 45,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.primaryColor.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Player Name TextField
                    Expanded(
                      child: TextField(
                        controller: _playerNameControllers[index],
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey[800],
                          hintText: 'Oyuncu Adı...',
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppTheme.errorColor,
                              width: 1,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppTheme.errorColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            // Create Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCreating ? null : _createTournament,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.successColor,
                  disabledBackgroundColor: Colors.grey[700],
                ),
                child: _isCreating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Turnuvayı Başlat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }
}
