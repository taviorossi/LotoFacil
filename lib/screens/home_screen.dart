import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/number_selector.dart';
import '../widgets/game_card.dart';
import '../widgets/statistics_display.dart';
import '../widgets/filters_bottom_sheet.dart';
import '../widgets/skeleton_loader.dart';
import '../services/haptic_service.dart';
import '../l10n/app_localizations.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';
import 'export_import_screen.dart';
import 'contest_selector_screen.dart';
import '../widgets/animations/pulsing_widget.dart';
import '../widgets/animations/staggered_list_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/paginated_list_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _simplifyError(String error, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (error.contains('ArgumentError')) {
      final message = error.split(':').last.trim();
      return message;
    }
    if (error.contains('NetworkException') || error.contains('ApiException')) {
      if (error.contains('conexão') ||
          error.contains('internet') ||
          error.contains('connection')) {
        return l10n?.noConnection ?? 'Sem conexão com a internet';
      }
      if (error.contains('Timeout') ||
          error.contains('tempo') ||
          error.contains('time')) {
        return l10n?.connectionTimeout ?? 'Tempo de conexão esgotado';
      }
      return l10n?.errorLoadingData ?? 'Erro ao buscar dados';
    }
    if (error.contains('Exception')) {
      final message = error.split(':').last.trim();
      return message.isEmpty
          ? (l10n?.anErrorOccurred ?? 'Ocorreu um erro')
          : message;
    }
    return error.replaceAll('Exception:', '').replaceAll('Error:', '').trim();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StatisticsProvider>(context, listen: false).loadStatistics();
    });
  }

  void _showMultipleGamesDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.generateMultipleGames ?? 'Gerar Múltiplos Jogos'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n?.gameCount(5) ?? '5 jogos'),
              onTap: () {
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(5);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n?.gamesGenerated(5) ??
                          '5 jogos gerados com sucesso!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString(), context)),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: Text(l10n?.gameCount(10) ?? '10 jogos'),
              onTap: () {
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(10);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n?.gamesGenerated(10) ??
                          '10 jogos gerados com sucesso!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString(), context)),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: Text(l10n?.gameCount(15) ?? '15 jogos'),
              onTap: () {
                Navigator.pop(context);
                HapticService.mediumImpact();
                try {
                  Provider.of<GameProvider>(context, listen: false)
                      .generateMultipleGames(15);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n?.gamesGenerated(15) ??
                          '15 jogos gerados com sucesso!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_simplifyError(e.toString(), context)),
                      backgroundColor: Colors.red,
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          l10n?.appTitle ?? 'Lotofácil Pro',
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            tooltip: l10n?.detailedStatistics ?? 'Estatísticas detalhadas',
            onPressed: () {
              HapticService.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StatisticsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n?.settings ?? 'Configurações',
            onPressed: () {
              HapticService.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.import_export),
            tooltip: l10n?.exportImport ?? 'Exportar/Importar',
            onPressed: () {
              HapticService.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ExportImportScreen(),
                ),
              );
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                tooltip: l10n?.toggleTheme ?? 'Alternar tema',
                onPressed: () {
                  HapticService.selectionClick();
                  themeProvider.setThemeMode(
                    themeProvider.isDarkMode ? ThemeMode.light : ThemeMode.dark,
                  );
                },
              );
            },
          ),
          Consumer<StatisticsProvider>(
            builder: (context, stats, child) {
              if (stats.isLoading) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: l10n?.updateStatisticsAPI ??
                    'Atualizar estatísticas da API',
                onPressed: () {
                  HapticService.lightImpact();
                  stats.loadStatistics();
                },
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF8E24AA),
              Color(0xFFF3E5F5),
            ],
            stops: [0.0, 0.25, 0.4],
          ),
        ),
        child: SafeArea(
          child: Consumer2<GameProvider, StatisticsProvider>(
            builder: (context, gameProvider, statsProvider, child) {
              if (statsProvider.isLoading) return const StatisticsSkeleton();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: StatisticsDisplay(
                      provider: statsProvider,
                      topCount: 5,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: NumberSelector(
                      value: gameProvider.quantity,
                      onChanged: (value) {
                        gameProvider.setQuantity(value);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticService.lightImpact();
                        _showFilters(context);
                      },
                      icon: const Icon(Icons.tune),
                      label: Text(
                        l10n?.filtersAdvancedFormat(
                              gameProvider.fixedNumbers.length,
                              gameProvider.excludedNumbers.length,
                            ) ??
                            'Filtros Avançados (${gameProvider.fixedNumbers.length} Fixos, ${gameProvider.excludedNumbers.length} Excluídos)',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        minimumSize: const Size(double.infinity, 0),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: PulsingWidget(
                            child: FilledButton.icon(
                              onPressed: () {
                                HapticService.mediumImpact();
                                try {
                                  gameProvider.generateGame();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n?.gameGenerated ??
                                          'Jogo gerado com sucesso!'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(_simplifyError(
                                          e.toString(), context)),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.casino),
                              label: Text(l10n?.generateGame ?? 'GERAR JOGO'),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticService.lightImpact();
                              _showMultipleGamesDialog(context);
                            },
                            icon: const Icon(Icons.copy_all),
                            label: Text(l10n?.generateMultiple ?? 'MÚLTIPLOS'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (gameProvider.generatedGames.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n?.generatedGames(
                                    gameProvider.generatedGames.length) ??
                                'Jogos Gerados (${gameProvider.generatedGames.length})',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.8),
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
                                  tooltip:
                                      l10n?.clearChecks ?? 'Limpar conferência',
                                  color: Colors.orange,
                                )
                              else
                                PopupMenuButton(
                                  icon: const Icon(Icons.check_circle_outline,
                                      size: 20, color: Colors.green),
                                  tooltip: l10n?.checkGames ?? 'Conferir jogos',
                                  onSelected: (value) {
                                    HapticService.mediumImpact();
                                    if (value == 'latest') {
                                      final stats =
                                          Provider.of<StatisticsProvider>(
                                              context,
                                              listen: false);
                                      if (stats.latestResult != null) {
                                        gameProvider
                                            .checkGames(stats.latestResult!);
                                        final hasWins = gameProvider
                                            .generatedGames
                                            .any((g) =>
                                                g.matchesCount != null &&
                                                g.matchesCount! >= 11);
                                        if (hasWins) {
                                          HapticService.heavyImpact();
                                        }
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(l10n
                                                      ?.checkWithContest(stats
                                                          .latestResult!
                                                          .number) ??
                                                  'Jogos conferidos com concurso ${stats.latestResult!.number}')),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(l10n
                                                      ?.updateStatistics ??
                                                  'Atualize as estatísticas para obter o último resultado')),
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
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'latest',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.update, size: 20),
                                          const SizedBox(width: 8),
                                          Text(l10n?.lastResult ??
                                              'Último resultado'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'select',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.list, size: 20),
                                          const SizedBox(width: 8),
                                          Text(l10n?.selectContestLabel ??
                                              'Selecionar concurso'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              IconButton(
                                onPressed: () {
                                  HapticService.lightImpact();
                                  final text = gameProvider.generatedGames
                                      .map((g) => 'Jogo: ${g.formattedNumbers}')
                                      .join('\n');
                                  Share.share(
                                      '${l10n?.shareGamesTitle ?? 'Meus Jogos da Lotofácil:\n\n'}$text');
                                },
                                icon: const Icon(Icons.share, size: 20),
                                tooltip: l10n?.share ?? 'Compartilhar',
                                color: Theme.of(context).primaryColor,
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  HapticService.mediumImpact();
                                  gameProvider.clearGames();
                                },
                                icon:
                                    const Icon(Icons.delete_outline, size: 20),
                                label: Text(l10n?.clear ?? 'Limpar'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  Expanded(
                    child: gameProvider.generatedGames.isEmpty
                        ? EmptyState.noGames(
                            context: context,
                            onGenerateGame: () {
                              HapticService.mediumImpact();
                              try {
                                gameProvider.generateGame();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n?.gameGenerated ??
                                        'Jogo gerado com sucesso!'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        _simplifyError(e.toString(), context)),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                          )
                        : PaginatedListView<dynamic>(
                            items: gameProvider.generatedGames,
                            itemsPerPage: 15,
                            emptyWidget: EmptyState.noGames(
                              context: context,
                              onGenerateGame: () {
                                HapticService.mediumImpact();
                                try {
                                  gameProvider.generateGame();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n?.gameGenerated ??
                                          'Jogo gerado com sucesso!'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(_simplifyError(
                                          e.toString(), context)),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                            ),
                            itemBuilder: (context, game, index) {
                              return Dismissible(
                                key: Key(game.createdAt.toString()),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) {
                                  gameProvider.removeGame(index);
                                },
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                child: StaggeredListItem(
                                  index: index,
                                  child: GameCard(
                                    game: game,
                                    index: index,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
