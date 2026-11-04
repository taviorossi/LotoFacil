import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/strategy_labels.dart';
import '../providers/game_provider.dart';
import '../services/strategy_comparison.dart';
import '../models/generation_strategy.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';

String _locale(BuildContext context) => Localizations.localeOf(context).toString();

class StrategyComparisonScreen extends StatelessWidget {
  const StrategyComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.strategyComparisonTitle),
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final games = gameProvider.generatedGames;
          final comparison = StrategyComparison();
          final performances = comparison.analyzeStrategies(games);
          final ranking = comparison.rank(performances);

          if (performances.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.compare_arrows,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noDataAvailable,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.strategyNoDataSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRankingCard(context, ranking),
                const SizedBox(height: 16),
                ...performances.entries.map((entry) => _buildStrategyCard(context, entry.value)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRankingCard(
    BuildContext context,
    List<MapEntry<GenerationStrategy, StrategyPerformance>> ranking,
  ) {
    final l10n = AppLocalizations.of(context);
    if (ranking.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.strategyRanking,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...ranking.asMap().entries.map((entry) {
              final index = entry.key;
              final strategy = entry.value.key;
              final perf = entry.value.value;
              return _buildRankingItem(context, index + 1, strategy, perf);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingItem(
    BuildContext context,
    int position,
    GenerationStrategy strategy,
    StrategyPerformance perf,
  ) {
    final l10n = AppLocalizations.of(context);
    final medalColors = [
      Colors.amber,
      Colors.grey[400]!,
      Colors.brown[400]!,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: position <= 3
                  ? medalColors[position - 1].withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                position.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: position <= 3 ? medalColors[position - 1] : Colors.grey[700],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strategy.label(l10n),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildSmallChip(l10n.scWinsPercent(formatDecimal(perf.winRate * 100, _locale(context))), Colors.green),
                    const SizedBox(width: 8),
                    _buildSmallChip(l10n.ptsValue(formatDecimal(perf.averagePoints, _locale(context))), Colors.blue),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildStrategyCard(BuildContext context, StrategyPerformance perf) {
    final l10n = AppLocalizations.of(context);
    final winRateColor = perf.winRate >= 0.3
        ? Colors.green
        : perf.winRate >= 0.15
            ? Colors.orange
            : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showStrategyDetails(context, perf),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    perf.strategy.label(l10n),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      l10n.strategyTotalGames,
                      '${perf.totalGames}',
                      Icons.casino,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      l10n.strategyChecked,
                      '${perf.checkedGames}',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      l10n.strategyWinRate,
                      '${formatDecimal(perf.winRate * 100, _locale(context))}%',
                      Icons.emoji_events,
                      winRateColor,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      context,
                      l10n.strategyAvgPoints,
                      formatDecimal(perf.averagePoints, _locale(context)),
                      Icons.star,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              if (perf.winningGames > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.celebration, color: Colors.green, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        l10n.scWinningGamesCount(perf.winningGames),
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  void _showStrategyDetails(BuildContext context, StrategyPerformance perf) {
    HapticService.lightImpact();
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(perf.strategy.label(l10n)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(context, l10n.strategyTotalGames, '${perf.totalGames}'),
              _buildDetailRow(context, l10n.scCheckedGames, '${perf.checkedGames}'),
              _buildDetailRow(context, l10n.scWinningGames, '${perf.winningGames}'),
              _buildDetailRow(context, l10n.strategyWinRate, '${formatDecimal(perf.winRate * 100, _locale(context), digits: 2)}%'),
              _buildDetailRow(context, l10n.strategyAvgPoints, formatDecimal(perf.averagePoints, _locale(context), digits: 2)),
              if (perf.pointsDistribution.isNotEmpty) ...[
                const Divider(),
                Text(
                  l10n.strategyPointDistribution,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: perf.pointsDistribution.entries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.scPointsDistEntry(entry.key, entry.value),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
