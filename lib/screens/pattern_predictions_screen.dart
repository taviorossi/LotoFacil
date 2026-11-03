import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/statistics_provider.dart';
import '../services/pattern_predictor.dart';
import '../services/pattern_analyzer.dart';
import '../services/haptic_service.dart';

class PatternPredictionsScreen extends StatefulWidget {
  const PatternPredictionsScreen({super.key});

  @override
  State<PatternPredictionsScreen> createState() => _PatternPredictionsScreenState();
}

class _PatternPredictionsScreenState extends State<PatternPredictionsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.patternPredictionsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticService.lightImpact();
              context.read<StatisticsProvider>().loadStatistics();
            },
          ),
        ],
      ),
      body: Consumer<StatisticsProvider>(
        builder: (context, provider, child) {
          final results = provider.historicalResults;

          if (results.length < 10) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.patternsInsufficientData,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.patternsInsufficientDataSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                ],
              ),
            );
          }

          final predictor = provider.patternPredictor;
          final predictions = predictor.predictPatterns(results);

          if (predictions.isEmpty) {
            return Center(
              child: Text(
                l10n.patternsNoPredictions,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadStatistics,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.patternsDescriptionShort,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.patternsTopN(predictions.length),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...predictions.map((pred) => _buildPredictionCard(context, pred)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Localized explanation; falls back to the predictor's own text.
  String _reason(AppLocalizations l10n, PatternPrediction pred) {
    if (pred.frequency <= 0) return pred.reason;
    switch (pred.type) {
      case PatternType.sequence:
        return l10n.patternReasonSequence(pred.frequency);
      case PatternType.cluster:
        return l10n.patternReasonCluster(pred.frequency);
      case PatternType.pair:
        return l10n.patternReasonPair(pred.frequency);
    }
  }

  Widget _buildPredictionCard(BuildContext context, PatternPrediction pred) {
    final l10n = AppLocalizations.of(context);
    final confidenceColor = pred.confidence >= 0.7
        ? Colors.green
        : pred.confidence >= 0.4
            ? Colors.orange
            : Colors.red;

    final typeIcon = pred.type == PatternType.sequence
        ? Icons.timeline
        : pred.type == PatternType.cluster
            ? Icons.group
            : Icons.compare_arrows;

    final typeLabel = pred.type == PatternType.sequence
        ? l10n.patternTypeSequence
        : pred.type == PatternType.cluster
            ? l10n.patternTypeCluster
            : l10n.patternTypePair;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showPredictionDetails(context, pred),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(typeIcon, color: confidenceColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        typeLabel,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: confidenceColor,
                            ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: confidenceColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: confidenceColor.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      '${(pred.confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: confidenceColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pred.numbers.map((n) => _buildNumberChip(context, n)).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                _reason(l10n, pred),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberChip(BuildContext context, int number) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          number.toString().padLeft(2, '0'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  void _showPredictionDetails(BuildContext context, PatternPrediction pred) {
    HapticService.lightImpact();
    final l10n = AppLocalizations.of(context);
    final confidenceColor = pred.confidence >= 0.7
        ? Colors.green
        : pred.confidence >= 0.4
            ? Colors.orange
            : Colors.red;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              pred.type == PatternType.sequence
                  ? Icons.timeline
                  : pred.type == PatternType.cluster
                      ? Icons.group
                      : Icons.compare_arrows,
              color: confidenceColor,
            ),
            const SizedBox(width: 8),
            Text(
              pred.type == PatternType.sequence
                  ? l10n.patternTypeSequence
                  : pred.type == PatternType.cluster
                      ? l10n.patternTypeCluster
                      : l10n.patternTypePair,
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(l10n.confidence2, '${(pred.confidence * 100).toStringAsFixed(2)}%'),
              _buildDetailRow(l10n.typeLabel, pred.type == PatternType.sequence
                  ? l10n.patternTypeSequence
                  : pred.type == PatternType.cluster
                      ? l10n.patternTypeCluster
                      : l10n.patternTypePair),
              const Divider(),
              Text(
                l10n.patternsPredictedNumbers,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pred.numbers.map((n) => _buildNumberChip(context, n)).toList(),
              ),
              const Divider(),
              Text(
                l10n.patternsReason,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                _reason(l10n, pred),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
              ),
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

  Widget _buildDetailRow(String label, String value) {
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
