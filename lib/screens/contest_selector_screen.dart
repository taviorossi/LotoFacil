import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/lottery_result.dart';
import '../services/lottery_api_service.dart';
import '../services/haptic_service.dart';
import '../widgets/error_display.dart';
import '../widgets/empty_state.dart';
import '../l10n/app_localizations.dart';

class ContestSelectorScreen extends StatefulWidget {
  const ContestSelectorScreen({super.key});

  @override
  State<ContestSelectorScreen> createState() => _ContestSelectorScreenState();
}

class _ContestSelectorScreenState extends State<ContestSelectorScreen> {
  final LotteryApiService _apiService = LotteryApiService();
  List<LotteryResult> _contests = [];
  bool _isLoading = true;
  String? _error;

  String _simplifyError(String error, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (error.contains('ArgumentError')) {
      final message = error.split(':').last.trim();
      return message;
    }
    if (error.contains('NetworkException') || error.contains('ApiException')) {
      if (error.contains('conexão') || error.contains('internet')) {
        return l10n?.noConnection ?? 'Sem conexão com a internet';
      }
      if (error.contains('Timeout') || error.contains('tempo')) {
        return l10n?.connectionTimeout ?? 'Tempo de conexão esgotado';
      }
      return l10n?.errorLoadingData ?? 'Erro ao buscar dados';
    }
    if (error.contains('Exception')) {
      final message = error.split(':').last.trim();
      return message.isEmpty ? (l10n?.anErrorOccurred ?? 'Ocorreu um erro') : message;
    }
    return error.replaceAll('Exception:', '').replaceAll('Error:', '').trim();
  }

  @override
  void initState() {
    super.initState();
    _loadContests();
  }

  Future<void> _loadContests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final latest = await _apiService.getLatestResult();
      if (latest != null) {
        final contests = <LotteryResult>[latest];
        for (int i = 1; i <= 20; i++) {
          final contest =
              await _apiService.getResultByNumber(latest.number - i);
          if (contest != null) {
            contests.add(contest);
          } else {
            break;
          }
        }
        setState(() {
          _contests = contests;
          _isLoading = false;
        });
      } else {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _error = l10n?.couldNotLoadContests ?? 'Não foi possível carregar os concursos';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = _simplifyError(e.toString(), context);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.selectContest ?? 'Selecionar Concurso'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticService.lightImpact();
              _loadContests();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorDisplay(
                  message: _error!,
                  onRetry: _loadContests,
                )
              : _contests.isEmpty
                  ? EmptyState.noData(
                      context: context,
                      onRefresh: _loadContests,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _contests.length,
                      itemBuilder: (context, index) {
                        final contest = _contests[index];
                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        final iconColor = isDark 
                            ? Theme.of(context).colorScheme.secondary 
                            : Theme.of(context).primaryColor;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.event,
                                color: iconColor,
                                size: 24,
                              ),
                            ),
                            title: Text(
                              l10n?.contest(contest.number) ?? 'Concurso ${contest.number}',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                            subtitle: Text(
                              _formatDate(contest.date),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                              size: 24,
                            ),
                            onTap: () {
                              HapticService.mediumImpact();
                              _selectContest(context, contest);
                            },
                          ),
                        );
                      },
                    ),
    );
  }

  void _selectContest(BuildContext context, LotteryResult contest) {
    final l10n = AppLocalizations.of(context);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.checkGames(contest);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n?.checkWithContest(contest.number) ?? 'Jogos conferidos com concurso ${contest.number}'),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
