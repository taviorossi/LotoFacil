import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../widgets/number_selector.dart';
import '../../widgets/game_card.dart';
import '../../widgets/statistics_display.dart';
import '../../widgets/filters_bottom_sheet.dart';
import '../../widgets/wheel_generator_dialog.dart';
import '../../widgets/skeleton_loader.dart';
import '../../services/haptic_service.dart';
import '../../l10n/app_localizations.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _simplifyError(String error) {
    if (error.contains('ArgumentError')) {
      final message = error.split(':').last.trim();
      return message;
    }
    if (error.contains('NetworkException') || error.contains('ApiException')) {
      if (error.contains('conexão') || error.contains('internet')) {
        return 'Sem conexão com a internet';
      }
      if (error.contains('Timeout') || error.contains('tempo')) {
        return 'Tempo de conexão esgotado';
      }
      return 'Erro ao buscar dados';
    }
    if (error.contains('Exception')) {
      final message = error.split(':').last.trim();
      return message.isEmpty ? 'Ocorreu um erro' : message;
    }
    return error.replaceAll('Exception:', '').replaceAll('Error:', '').trim();
  }

  void _showMultipleGamesDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
          title: Text(
            l10n.generateMultipleGames,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  '5 jogos',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              onTap: () {
                final l10n = AppLocalizations.of(context)!;
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(5);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.gamesGenerated(5)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString())),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: Text(
                '10 ${AppLocalizations.of(context)!.games.toLowerCase()}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              onTap: () {
                final l10n = AppLocalizations.of(context)!;
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(10);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.gamesGenerated(10)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString())),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: Text(
                '15 ${AppLocalizations.of(context)!.games.toLowerCase()}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              onTap: () {
                final l10n = AppLocalizations.of(context)!;
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(15);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.gamesGenerated(15)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString())),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const FiltersBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, StatisticsProvider>(
      builder: (context, gameProvider, statsProvider, child) {
        if (statsProvider.isLoading) return const StatisticsSkeleton();

        final recentGames = gameProvider.generatedGames.length > 5
            ? gameProvider.generatedGames.sublist(
                gameProvider.generatedGames.length - 5,
                gameProvider.generatedGames.length)
            : gameProvider.generatedGames;

        return RefreshIndicator(
          onRefresh: () async {
            await statsProvider.loadStatistics();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 12), // Consistent spacing
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          context,
                          AppLocalizations.of(context)!.totalGames,
                          '${gameProvider.generatedGames.length}',
                          Icons.casino,
                        ),
                        _buildStatItem(
                          context,
                          AppLocalizations.of(context)!.wins,
                          '${gameProvider.generatedGames.where((g) => g.matchesCount != null && g.matchesCount! >= 11).length}',
                          Icons.emoji_events,
                        ),
                        _buildStatItem(
                          context,
                          AppLocalizations.of(context)!.bestScore,
                          gameProvider.generatedGames
                                  .where((g) => g.matchesCount != null)
                                  .isNotEmpty
                              ? '${gameProvider.generatedGames.where((g) => g.matchesCount != null).map((g) => g.matchesCount!).reduce((a, b) => a > b ? a : b)}'
                              : '-',
                          Icons.star,
                        ),
                      ],
                    ),
                  ),
                ),

                StatisticsDisplay(
                  provider: statsProvider,
                  topCount: 5,
                ),

                const SizedBox(height: 16),

                NumberSelector(
                  value: gameProvider.quantity,
                  onChanged: (value) {
                    gameProvider.setQuantity(value);
                  },
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    HapticService.lightImpact();
                    _showFilters(context);
                  },
                  icon: const Icon(Icons.tune),
                  label: Text(
                    '${AppLocalizations.of(context)!.filters} (${gameProvider.fixedNumbers.length} Fixos, ${gameProvider.excludedNumbers.length} Excluídos)',
                  ),
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: () {
                    final l10n = AppLocalizations.of(context)!;
                    HapticService.mediumImpact();
                    try {
                      gameProvider.generateGame();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.gameGenerated),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(_simplifyError(e.toString())),
                          backgroundColor: Theme.of(context).colorScheme.error,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.casino, size: 24),
                  label: Text(
                    AppLocalizations.of(context)!.generateGame,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    HapticService.lightImpact();
                    _showMultipleGamesDialog(context);
                  },
                  icon: const Icon(Icons.copy_all),
                  label: Text(AppLocalizations.of(context)!.generateMultiple),
                ),

                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: () {
                    HapticService.lightImpact();
                    showDialog(
                      context: context,
                      builder: (context) => const WheelGeneratorDialog(),
                    );
                  },
                  icon: const Icon(Icons.settings_ethernet),
                  label: Text(AppLocalizations.of(context)!.wheelGenerator),
                ),

                if (recentGames.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.generatedGames(recentGames.length),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate the maximum height needed based on the game with most numbers
                      final maxNumbers = recentGames
                          .map((g) => g.numbers.length)
                          .reduce((a, b) => a > b ? a : b);
                      
                      final cardWidth = MediaQuery.of(context).size.width * 0.85;
                      final ballSize = 44.0;
                      final spacing = 12.0;
                      final cardPadding = 40.0;
                      final availableWidth = cardWidth - cardPadding;
                      final numbersPerRow = (availableWidth / (ballSize + spacing)).floor();
                      final rowsNeeded = numbersPerRow > 0 
                          ? (maxNumbers / numbersPerRow).ceil() 
                          : maxNumbers;
                      
                      final headerHeight = 80.0;
                      final rowHeight = ballSize + spacing;
                      final calculatedHeight = headerHeight + 16.0 + (rowsNeeded * rowHeight) + cardPadding + 40.0;
                      final minHeight = 220.0;
                      final maxHeight = 600.0;
                      final height = calculatedHeight.clamp(minHeight, maxHeight);
                      
                      return SizedBox(
                        height: height,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentGames.length,
                          itemBuilder: (context, index) {
                            final gameIndex = gameProvider.generatedGames
                                .indexOf(recentGames[index]);
                            return SizedBox(
                              width: MediaQuery.of(context).size.width * 0.85,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: GameCard(
                                  game: recentGames[index],
                                  index: gameIndex,
                                  compact: false, // Full size for home tab
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark 
        ? Theme.of(context).colorScheme.secondary 
        : Theme.of(context).primaryColor;
    
    return Column(
      children: [
        Icon(icon, color: iconColor),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
