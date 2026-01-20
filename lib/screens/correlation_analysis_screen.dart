import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';
import '../services/correlation_analyzer.dart';
import '../services/haptic_service.dart';

class CorrelationAnalysisScreen extends StatefulWidget {
  const CorrelationAnalysisScreen({super.key});

  @override
  State<CorrelationAnalysisScreen> createState() => _CorrelationAnalysisScreenState();
}

class _CorrelationAnalysisScreenState extends State<CorrelationAnalysisScreen> {
  int? _selectedNumber;
  String _viewMode = 'pairs';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análise de Correlação'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => _viewMode = value);
              HapticService.selectionClick();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'pairs', child: Text('Pares')),
              const PopupMenuItem(value: 'triplets', child: Text('Triplas')),
            ],
            child: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Consumer<StatisticsProvider>(
        builder: (context, provider, child) {
          final results = provider.historicalResults;

          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.link_off,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhum dado disponível',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Carregue estatísticas para ver\nanálises de correlação',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                ],
              ),
            );
          }

          return _viewMode == 'pairs'
              ? _buildPairsView(context, provider)
              : _buildTripletsView(context, provider);
        },
      ),
    );
  }

  Widget _buildPairsView(BuildContext context, StatisticsProvider provider) {
    final analyzer = provider.correlationAnalyzer;
    final results = provider.historicalResults;
    final significantCorrelations = analyzer.getSignificantCorrelations(results);

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selecione um número',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(25, (index) {
                    final number = index + 1;
                    final isSelected = _selectedNumber == number;
                    return FilterChip(
                      selected: isSelected,
                      label: Text(number.toString().padLeft(2, '0')),
                      onSelected: (selected) {
                        setState(() => _selectedNumber = selected ? number : null);
                        HapticService.selectionClick();
                      },
                      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                      checkmarkColor: Theme.of(context).primaryColor,
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _selectedNumber == null
              ? _buildAllCorrelations(context, significantCorrelations)
              : _buildNumberCorrelations(context, provider, _selectedNumber!),
        ),
      ],
    );
  }

  Widget _buildAllCorrelations(BuildContext context, List<NumberCorrelation> correlations) {
    if (correlations.isEmpty) {
      return Center(
        child: Text(
          'Nenhuma correlação significativa encontrada',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        Text(
          'Correlações Significativas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...correlations.take(20).map((corr) => _buildCorrelationCard(context, corr)),
      ],
    );
  }

  Widget _buildNumberCorrelations(
    BuildContext context,
    StatisticsProvider provider,
    int number,
  ) {
    final analyzer = provider.correlationAnalyzer;
    final results = provider.historicalResults;
    final correlated = analyzer.getCorrelatedNumbers(results, number);
    final antiCorrelated = analyzer.getAntiCorrelatedNumbers(results, number);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        if (correlated.isNotEmpty) ...[
          _buildSectionHeader(context, 'Números Correlacionados', Colors.green),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: correlated.map((n) => _buildNumberChip(context, n, true)).toList(),
          ),
          const SizedBox(height: 16),
        ],
        if (antiCorrelated.isNotEmpty) ...[
          _buildSectionHeader(context, 'Números Anti-Correlacionados', Colors.red),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: antiCorrelated.map((n) => _buildNumberChip(context, n, false)).toList(),
          ),
          const SizedBox(height: 16),
        ],
        if (correlated.isEmpty && antiCorrelated.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Nenhuma correlação significativa encontrada\npara o número $number',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTripletsView(BuildContext context, StatisticsProvider provider) {
    final analyzer = provider.correlationAnalyzer;
    final results = provider.historicalResults;
    final topTriplets = analyzer.getTopTripletCorrelations(results, topCount: 20);

    if (topTriplets.isEmpty) {
      return Center(
        child: Text(
          'Nenhuma tripla correlacionada encontrada',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Top Triplas Correlacionadas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...topTriplets.map((entry) => _buildTripletCard(context, entry.key, entry.value)),
      ],
    );
  }

  Widget _buildCorrelationCard(BuildContext context, NumberCorrelation corr) {
    final isPositive = corr.isPositive;
    final color = isPositive ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          '${corr.number1} ↔ ${corr.number2}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Correlação: ${(corr.correlation * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Co-ocorrências: ${corr.coOccurrences}x',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: Icon(
          Icons.info_outline,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        onTap: () => _showCorrelationDetails(context, corr),
      ),
    );
  }

  Widget _buildTripletCard(BuildContext context, String tripletKey, double correlation) {
    final numbers = tripletKey.split('-').map((n) => int.parse(n)).toList();
    final color = correlation > 0 ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Wrap(
              spacing: 8,
              children: numbers.map((n) => _buildNumberChip(context, n, true)).toList(),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(correlation * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'correlação',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberChip(BuildContext context, int number, bool isPositive) {
    final color = isPositive ? Colors.green : Colors.red;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(
          number.toString().padLeft(2, '0'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color[700],
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, Color color) {
    return Row(
      children: [
        Icon(Icons.link, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  void _showCorrelationDetails(BuildContext context, NumberCorrelation corr) {
    HapticService.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${corr.number1} ↔ ${corr.number2}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Correlação', '${(corr.correlation * 100).toStringAsFixed(2)}%'),
            _buildDetailRow('Co-ocorrências', '${corr.coOccurrences}x'),
            _buildDetailRow('Esperado', '${corr.expectedCoOccurrences.toStringAsFixed(1)}x'),
            const Divider(),
            Text(
              corr.isPositive
                  ? 'Estes números tendem a aparecer juntos'
                  : 'Estes números raramente aparecem juntos',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            ),
          ],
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
}
