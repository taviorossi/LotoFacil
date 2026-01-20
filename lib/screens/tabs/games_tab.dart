import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/game_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../widgets/game_card.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/coverage_display.dart';
import '../../services/haptic_service.dart';
import '../../services/game_quality_analyzer.dart';
import '../contest_selector_screen.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/paginated_list_view.dart';

class GamesTab extends StatefulWidget {
  const GamesTab({super.key});

  @override
  State<GamesTab> createState() => _GamesTabState();
}

class _GamesTabState extends State<GamesTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  String _searchQuery = '';
  String _sortBy = 'date'; // date, points, numbers, quality
  bool _showHighQualityOnly = false;
  bool _showCoverageAnalysis = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> _getFilteredAndSortedGames(GameProvider gameProvider) {
    var games = gameProvider.generatedGames.toList();
    final qualityAnalyzer = GameQualityAnalyzer();

    // Apply filter
    switch (_selectedFilter) {
      case 'checked':
        games = games.where((g) => g.matchesCount != null).toList();
        break;
      case 'unchecked':
        games = games.where((g) => g.matchesCount == null).toList();
        break;
      case 'wins':
        games = games
            .where((g) => g.matchesCount != null && g.matchesCount! >= 11)
            .toList();
        break;
    }

    // Apply quality filter
    if (_showHighQualityOnly) {
      games = games.where((game) {
        final score = qualityAnalyzer.calculateQualityScore(game);
        return score >= 65; // "Muito Bom" ou melhor
      }).toList();
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      games = games.where((game) {
        final numbers = game.numbers.map((n) => n.toString()).join(' ');
        return numbers.contains(_searchQuery);
      }).toList();
    }

    // Apply sort
    switch (_sortBy) {
      case 'date':
        games.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'points':
        games.sort((a, b) {
          final aPoints = a.matchesCount ?? -1;
          final bPoints = b.matchesCount ?? -1;
          return bPoints.compareTo(aPoints);
        });
        break;
      case 'numbers':
        games.sort((a, b) => a.numbers.length.compareTo(b.numbers.length));
        break;
      case 'quality':
        games.sort((a, b) {
          final aScore = qualityAnalyzer.calculateQualityScore(a);
          final bScore = qualityAnalyzer.calculateQualityScore(b);
          return bScore.compareTo(aScore);
        });
        break;
    }

    return games;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, StatisticsProvider>(
      builder: (context, gameProvider, statsProvider, child) {
        final filteredGames = _getFilteredAndSortedGames(gameProvider);

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: AppSearchBar(
                controller: _searchController,
                hintText: 'Buscar por números...',
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                onClear: () {
                  setState(() {
                    _searchQuery = '';
                  });
                },
              ),
            ),

            // Filter Chips
            FilterChips(
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),

            const SizedBox(height: 4),

            // Sort Options and Quality Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Ordenar por:',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButton<String>(
                              value: _sortBy,
                              isExpanded: true,
                              underline: Container(
                                height: 1,
                                color: Theme.of(context).dividerColor,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'date',
                                  child: Builder(
                                    builder: (context) {
                                      final isDark = Theme.of(context).brightness == Brightness.dark;
                                      final iconColor = isDark 
                                          ? Theme.of(context).colorScheme.secondary 
                                          : Theme.of(context).primaryColor;
                                      return Row(
                                        children: [
                                          Icon(Icons.calendar_today, size: 18, color: iconColor),
                                          const SizedBox(width: 8),
                                          const Text('Data'),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'points',
                                  child: Builder(
                                    builder: (context) {
                                      final isDark = Theme.of(context).brightness == Brightness.dark;
                                      final iconColor = isDark 
                                          ? Theme.of(context).colorScheme.secondary 
                                          : Theme.of(context).primaryColor;
                                      return Row(
                                        children: [
                                          Icon(Icons.star, size: 18, color: iconColor),
                                          const SizedBox(width: 8),
                                          const Text('Pontos'),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'numbers',
                                  child: Builder(
                                    builder: (context) {
                                      final isDark = Theme.of(context).brightness == Brightness.dark;
                                      final iconColor = isDark 
                                          ? Theme.of(context).colorScheme.secondary 
                                          : Theme.of(context).primaryColor;
                                      return Row(
                                        children: [
                                          Icon(Icons.numbers, size: 18, color: iconColor),
                                          const SizedBox(width: 8),
                                          const Text('Números'),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'quality',
                                  child: Builder(
                                    builder: (context) {
                                      final isDark = Theme.of(context).brightness == Brightness.dark;
                                      final iconColor = isDark 
                                          ? Theme.of(context).colorScheme.secondary 
                                          : Theme.of(context).primaryColor;
                                      return Row(
                                        children: [
                                          Icon(Icons.auto_awesome, size: 18, color: iconColor),
                                          const SizedBox(width: 8),
                                          const Text('Qualidade'),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  HapticService.selectionClick();
                                  setState(() {
                                    _sortBy = newValue;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Checkbox(
                              value: _showHighQualityOnly,
                              onChanged: (value) {
                                setState(() {
                                  _showHighQualityOnly = value ?? false;
                                });
                              },
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                'Mostrar apenas jogos de alta qualidade (≥65)',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (gameProvider.generatedGames.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Checkbox(
                                value: _showCoverageAnalysis,
                                onChanged: (value) {
                                  setState(() {
                                    _showCoverageAnalysis = value ?? false;
                                  });
                                },
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  'Mostrar análise de cobertura',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Coverage Analysis
            if (_showCoverageAnalysis && gameProvider.generatedGames.isNotEmpty)
              CoverageDisplay(games: gameProvider.generatedGames),

            // Games List Header
            if (gameProvider.generatedGames.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filteredGames.length} jogo${filteredGames.length != 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                    Row(
                      children: [
                        if (gameProvider.generatedGames
                            .any((g) => g.matches != null))
                          IconButton(
                            onPressed: () {
                              HapticService.lightImpact();
                              gameProvider.clearChecks();
                            },
                            icon: const Icon(Icons.remove_done, size: 20),
                            tooltip: 'Limpar conferência',
                            color: Theme.of(context).colorScheme.tertiary,
                          )
                        else
                          PopupMenuButton(
                            icon: Icon(
                              Icons.check_circle_outline,
                              size: 20,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            tooltip: 'Conferir jogos',
                            onSelected: (value) async {
                              HapticService.mediumImpact();
                              if (value == 'latest') {
                                // Tenta carregar estatísticas se não tiver o último resultado
                                if (statsProvider.latestResult == null) {
                                  await statsProvider.loadStatistics();
                                }
                                
                                if (statsProvider.latestResult != null) {
                                  gameProvider.checkGames(
                                      statsProvider.latestResult!);
                                  final hasWins = gameProvider.generatedGames
                                      .any((g) =>
                                          g.matchesCount != null &&
                                          g.matchesCount! >= 11);
                                  if (hasWins) {
                                    HapticService.heavyImpact();
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'Jogos conferidos com concurso ${statsProvider.latestResult!.number}')),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Não foi possível carregar o último resultado. Use "Selecionar Concurso" para escolher manualmente.')),
                                  );
                                }
                              } else if (value == 'select') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ContestSelectorScreen(),
                                  ),
                                );
                              }
                            },
                            itemBuilder: (context) {
                              final isDark = Theme.of(context).brightness == Brightness.dark;
                              final iconColor = isDark 
                                  ? Theme.of(context).colorScheme.secondary 
                                  : Theme.of(context).primaryColor;
                              
                              return [
                                PopupMenuItem(
                                  value: 'latest',
                                  child: Row(
                                    children: [
                                      Icon(Icons.update, size: 20, color: iconColor),
                                      const SizedBox(width: 8),
                                      const Text('Último resultado'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'select',
                                  child: Row(
                                    children: [
                                      Icon(Icons.list, size: 20, color: iconColor),
                                      const SizedBox(width: 8),
                                      const Text('Selecionar concurso'),
                                    ],
                                  ),
                                ),
                              ];
                            },
                          ),
                        IconButton(
                          onPressed: () {
                            HapticService.lightImpact();
                            final text = gameProvider.generatedGames
                                .map((g) => 'Jogo: ${g.formattedNumbers}')
                                .join('\n');
                            Share.share('Meus Jogos da Lotofácil:\n\n$text');
                          },
                          icon: Icon(
                            Icons.share,
                            size: 20,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          tooltip: 'Compartilhar',
                        ),
                        TextButton.icon(
                          onPressed: () {
                            HapticService.mediumImpact();
                            gameProvider.clearGames();
                          },
                          icon: const Icon(Icons.delete_outline, size: 20),
                          label: const Text('Limpar'),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Games List
            Expanded(
              child: gameProvider.generatedGames.isEmpty
                  ? EmptyState.noGames(context: context)
                  : filteredGames.isEmpty
                      ? EmptyState.noSearchResults(
                          context: context,
                          onClearSearch: () {
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = 'all';
                              _showHighQualityOnly = false;
                              _searchController.clear();
                            });
                          },
                        )
                      : PaginatedListView<dynamic>(
                          items: filteredGames,
                          itemsPerPage: 20,
                          emptyWidget: EmptyState.noSearchResults(
                            context: context,
                            onClearSearch: () {
                              setState(() {
                                _searchQuery = '';
                                _selectedFilter = 'all';
                                _showHighQualityOnly = false;
                                _searchController.clear();
                              });
                            },
                          ),
                          itemBuilder: (context, game, originalIndex) {
                            return Dismissible(
                              key: Key(game.createdAt.toString()),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) {
                                gameProvider.removeGame(originalIndex);
                              },
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: Icon(
                                  Icons.delete,
                                  color: Theme.of(context).colorScheme.onError,
                                ),
                              ),
                              child: GameCard(
                                game: game,
                                index: originalIndex,
                                compact: true, // Use compact layout for games tab
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}
