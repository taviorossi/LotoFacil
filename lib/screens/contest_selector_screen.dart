import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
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
        return l10n.noConnection;
      }
      if (error.contains('Timeout') || error.contains('tempo')) {
        return l10n.connectionTimeout;
      }
      return l10n.errorLoadingData;
    }
    if (error.contains('Exception')) {
      final message = error.split(':').last.trim();
      return message.isEmpty ? l10n.anErrorOccurred : message;
    }
    return error.replaceAll('Exception:', '').replaceAll('Error:', '').trim();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadContests());
  }

  static const _contestCount = 21;

  Future<void> _loadContests({bool refresh = false}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // The statistics already hold the recent draws; reuse them instead of
    // fetching 21 contests one by one.
    final stats = context.read<StatisticsProvider>();
    if (refresh) {
      await stats.refresh();
    } else if (!stats.hasData) {
      await stats.loadStatistics();
    }
    if (!mounted) return;
    if (stats.hasData) {
      setState(() {
        _contests = stats.historicalResults.take(_contestCount).toList();
        _isLoading = false;
      });
      return;
    }

    try {
      final latest = await _apiService.getLatestResult();
      if (latest != null) {
        final contests = <LotteryResult>[latest];
        for (int i = 1; i < _contestCount; i++) {
          final contest =
              await _apiService.getResultByNumber(latest.number - i);
          if (!mounted) return;
          if (contest != null) {
            contests.add(contest);
          } else {
            break;
          }
        }
        if (!mounted) return;
        setState(() {
          _contests = contests;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        setState(() {
          _error = l10n.couldNotLoadContests;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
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
        title: Text(l10n.selectContest),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticService.lightImpact();
              _loadContests(refresh: true);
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
                              l10n.contest(contest.number),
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
        content: Text(l10n.checkWithContest(contest.number)),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
