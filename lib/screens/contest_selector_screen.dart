import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
import '../models/lottery_result.dart';
import '../services/haptic_service.dart';
import '../widgets/error_display.dart';
import '../l10n/app_localizations.dart';
import '../widgets/design/loto_snack_bar.dart';

class ContestSelectorScreen extends StatefulWidget {
  const ContestSelectorScreen({super.key});

  @override
  State<ContestSelectorScreen> createState() => _ContestSelectorScreenState();
}

class _ContestSelectorScreenState extends State<ContestSelectorScreen> {
  static const _contestCount = 21;

  @override
  void initState() {
    super.initState();
    // The statistics hold the recent draws (cached permanently); load them
    // only if nothing is loaded yet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stats = context.read<StatisticsProvider>();
      if (!stats.hasData && !stats.isLoading) stats.loadStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = context.watch<StatisticsProvider>();
    final contests = stats.historicalResults.take(_contestCount).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectContest),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: stats.isLoading
                ? null
                : () {
                    HapticService.lightImpact();
                    stats.refresh();
                  },
          ),
        ],
      ),
      body: contests.isEmpty
          ? stats.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ErrorDisplay(
                  message: l10n.couldNotLoadContests, onRetry: stats.refresh)
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
              itemCount: contests.length,
              itemBuilder: (context, index) {
                final contest = contests[index];
                final isDark = Theme.of(context).brightness == Brightness.dark;
                final iconColor = isDark
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).primaryColor;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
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
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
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
      LotoSnackBar(
        content: Text(l10n.checkWithContest(contest.number)),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
