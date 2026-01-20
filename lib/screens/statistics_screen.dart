import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../l10n/app_localizations.dart';
import '../providers/statistics_provider.dart';
import '../widgets/error_display.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.intelligenceXRay ?? 'Raio-X da Inteligência'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Consumer<StatisticsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final results = provider.historicalResults;
          if (results.isEmpty) {
            return ErrorDisplay(
              message: AppLocalizations.of(context)?.emptyStateNoData ??
                  'Nenhum dado disponível',
              icon: Icons.analytics_outlined,
              onRetry: () => provider.loadStatistics(),
            );
          }

          final ml = provider.mlPredictor;
          final probs = ml.getAllProbabilities();
          final confidence = ml.getConfidence();

          return Column(
            children: [
              _buildHeader(context, provider, confidence),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: _buildProbabilityChart(context, probs),
                ),
              ),
              _buildControls(context, provider),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, StatisticsProvider provider, double confidence) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        border:
            const Border(bottom: BorderSide(color: Colors.blue, width: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.isSimulating
                        ? (l10n?.trainingModel ?? 'TREINANDO MODELO...')
                        : (l10n?.modelUpdated ?? 'MODELO ATUALIZADO'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color:
                          provider.isSimulating ? Colors.orange : Colors.blue,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    '${l10n?.contestLabel ?? 'Concurso:'} ${provider.simulationStep > 0 ? provider.simulationStep : provider.historicalResults.length}/${provider.historicalResults.length}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              _buildConfidenceIndicator(context, confidence),
            ],
          ),
          if (provider.isSimulating)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(
                value:
                    provider.simulationStep / provider.historicalResults.length,
                backgroundColor: Colors.blue.withValues(alpha: 0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                minHeight: 2,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildConfidenceIndicator(BuildContext context, double confidence) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(l10n?.confidence ?? 'CONFIANÇA',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        Text(
          '${(confidence * 100).toStringAsFixed(1)}%',
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w900, color: Colors.blue),
        ),
      ],
    );
  }

  Widget _buildProbabilityChart(BuildContext context, Map<int, double> probs) {
    final l10n = AppLocalizations.of(context);
    final sortedNumbers = List.generate(25, (i) => i + 1);
    final maxProb = probs.values.isEmpty
        ? 0.1
        : probs.values.reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxProb * 1.2,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.blueAccent,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${l10n?.numberLabel ?? 'Número'} ${group.x + 1}\n${l10n?.probability ?? 'Prob:'} ${(rod.toY * 100).toStringAsFixed(2)}%',
                const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  (value.toInt() + 1).toString(),
                  style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: sortedNumbers.map((num) {
          final prob = probs[num] ?? 0.0;
          return BarChartGroupData(
            x: num - 1,
            barRods: [
              BarChartRodData(
                toY: prob,
                color: _getBarColor(prob, maxProb),
                width: 10,
                borderRadius: BorderRadius.circular(2),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxProb * 1.2,
                  color: Colors.blue.withValues(alpha: 0.05),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Color _getBarColor(double prob, double max) {
    if (max == 0) return Colors.blue;
    final ratio = prob / max;
    if (ratio > 0.8) return Colors.redAccent;
    if (ratio > 0.6) return Colors.orangeAccent;
    return Colors.blueAccent;
  }

  Widget _buildControls(BuildContext context, StatisticsProvider provider) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed:
              provider.isSimulating ? null : () => provider.runMLSimulation(),
          icon: Icon(provider.isSimulating
              ? Icons.hourglass_empty
              : Icons.play_arrow_rounded),
          label: Text(
            provider.isSimulating
                ? (l10n?.processing ?? 'PROCESSANDO...')
                : (l10n?.replayLearning ?? 'REPRODUZIR APRENDIZADO'),
            style:
                const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.howAIThinks ?? 'Como a IA pensa?'),
        content: Text(
          l10n?.howAIThinksDescription ??
              'O modelo analisa os últimos 100 sorteios. Números que saem mais vezes recentemente ganham mais peso (Decaimento Temporal). A cada novo concurso processado, ela ajusta as probabilidades para sugerir os números mais quentes do momento.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n?.understood ?? 'Entendi')),
        ],
      ),
    );
  }
}
