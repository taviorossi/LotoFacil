import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';
import '../models/ml_performance.dart';
import '../services/haptic_service.dart';

class MLPerformanceScreen extends StatefulWidget {
  const MLPerformanceScreen({super.key});

  @override
  State<MLPerformanceScreen> createState() => _MLPerformanceScreenState();
}

class _MLPerformanceScreenState extends State<MLPerformanceScreen> {
  bool _isLoading = true;
  MLPerformanceStats? _stats;
  List<MLPerformanceResult> _history = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final provider = Provider.of<StatisticsProvider>(context, listen: false);
      final stats = await provider.performanceTracker.getPerformanceStats();
      final history = await provider.performanceTracker.getPerformanceHistory();
      
      if (mounted) {
        setState(() {
          _stats = stats;
          _history = history;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar dados: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance do ML'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticService.lightImpact();
              _loadData();
            },
          ),
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showClearDialog(context),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stats == null || _stats!.totalEvaluations == 0
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStatsCards(),
                        const SizedBox(height: 24),
                        _buildHistorySection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum dado de performance',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'O histórico será preenchido conforme\nas previsões forem avaliadas',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Avaliações',
                '${_stats!.totalEvaluations}',
                Icons.assessment,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Precisão Média',
                '${(_stats!.averageAccuracy * 100).toStringAsFixed(1)}%',
                Icons.track_changes,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Recall Média',
                '${(_stats!.averageRecall * 100).toStringAsFixed(1)}%',
                Icons.call_made,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'F1 Score',
                '${(_stats!.averageF1Score * 100).toStringAsFixed(1)}%',
                Icons.show_chart,
                Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Melhor/Pior Precisão',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildRangeItem(
                      'Melhor',
                      '${(_stats!.bestAccuracy * 100).toStringAsFixed(1)}%',
                      Colors.green,
                    ),
                    _buildRangeItem(
                      'Pior',
                      '${(_stats!.worstAccuracy * 100).toStringAsFixed(1)}%',
                      Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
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

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Histórico de Avaliações',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ..._history.take(10).map((result) => _buildHistoryItem(result)),
        if (_history.length > 10)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '... e mais ${_history.length - 10} avaliações',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildHistoryItem(MLPerformanceResult result) {
    final accuracyColor = result.accuracy >= 0.5
        ? Colors.green
        : result.accuracy >= 0.3
            ? Colors.orange
            : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: accuracyColor.withValues(alpha: 0.2),
          child: Icon(
            Icons.analytics,
            color: accuracyColor,
            size: 20,
          ),
        ),
        title: Text(
          'Concurso ${result.contestNumber}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${result.correctPredictions}/15 acertos',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildMetricChip('Precisão', '${(result.accuracy * 100).toStringAsFixed(1)}%', accuracyColor),
                const SizedBox(width: 8),
                _buildMetricChip('Recall', '${(result.recall * 100).toStringAsFixed(1)}%', Colors.blue),
                const SizedBox(width: 8),
                _buildMetricChip('F1', '${(result.f1Score * 100).toStringAsFixed(1)}%', Colors.purple),
              ],
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        onTap: () => _showDetailsDialog(result),
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
      ),
    );
  }

  void _showDetailsDialog(MLPerformanceResult result) {
    HapticService.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Concurso ${result.contestNumber}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Data', _formatDate(result.contestDate)),
              const Divider(),
              _buildDetailRow('Acertos', '${result.correctPredictions}/15'),
              _buildDetailRow('Precisão', '${(result.accuracy * 100).toStringAsFixed(2)}%'),
              _buildDetailRow('Recall', '${(result.recall * 100).toStringAsFixed(2)}%'),
              _buildDetailRow('F1 Score', '${(result.f1Score * 100).toStringAsFixed(2)}%'),
              const Divider(),
              Text(
                'Números Sorteados',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: result.actualNumbers.map((n) => _buildNumberChip(n, true)).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Top 15 Previstos',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: result.prediction.topPredictedNumbers.take(15).map((n) {
                  final isCorrect = result.actualNumbers.contains(n);
                  return _buildNumberChip(n, isCorrect);
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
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

  Widget _buildNumberChip(int number, bool isCorrect) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isCorrect
            ? Colors.green.withValues(alpha: 0.2)
            : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCorrect ? Colors.green : Colors.grey,
          width: 1.5,
        ),
      ),
      child: Center(
        child: Text(
          number.toString().padLeft(2, '0'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isCorrect ? Colors.green[700] : Colors.grey[700],
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _showClearDialog(BuildContext context) {
    HapticService.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Histórico'),
        content: const Text('Tem certeza que deseja limpar todo o histórico de performance?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final provider = Provider.of<StatisticsProvider>(context, listen: false);
              await provider.performanceTracker.clearHistory();
              if (mounted) {
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Histórico limpo com sucesso')),
                );
              }
            },
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
  }
}
