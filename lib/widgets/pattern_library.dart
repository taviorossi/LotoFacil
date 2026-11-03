import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';
import '../services/pattern_analyzer.dart';
import '../services/haptic_service.dart';

/// Widget para exibir biblioteca de padrões detectados
class PatternLibrary extends StatelessWidget {
  const PatternLibrary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StatisticsProvider>(
      builder: (context, statsProvider, child) {
        final patterns = statsProvider.getPatterns();
        final hasResults = statsProvider.historicalResults.isNotEmpty;
        
        // Verifica se realmente não há padrões ou se não há dados
        final hasPatterns = patterns.values.any((list) => list.isNotEmpty);
        
        if (!hasResults || !hasPatterns) {
          return Card(
            margin: EdgeInsets.zero, // Remove margin since parent has padding
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pattern,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    !hasResults ? 'Nenhum dado carregado' : 'Nenhum padrão detectado',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    !hasResults 
                        ? 'Atualize as estatísticas para carregar dados históricos'
                        : 'Não foram encontrados padrões nos dados carregados',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (!hasResults) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        statsProvider.loadStatistics();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Carregar Estatísticas'),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Builder(
                  builder: (context) {
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    final iconColor = isDark 
                        ? Theme.of(context).colorScheme.secondary 
                        : Theme.of(context).primaryColor;
                    
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: iconColor,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Biblioteca de Padrões',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: IconButton(
                            icon: Icon(
                              Icons.info_outline,
                              size: 20,
                              color: iconColor,
                            ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: 'Informações',
                        onPressed: () {
                          HapticService.selectionClick();
                          showDialog(
                            context: context,
                            builder: (context) {
                              final isDark = Theme.of(context).brightness == Brightness.dark;
                              final iconColor = isDark 
                                  ? Theme.of(context).colorScheme.secondary 
                                  : Theme.of(context).primaryColor;
                              
                              return AlertDialog(
                                title: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: iconColor,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text('Sobre os Padrões'),
                                  ],
                                ),
                              content: Text(
                                'Esta análise identifica padrões frequentes nos resultados históricos da Lotofácil, como sequências, clusters e pares de números que aparecem juntos com frequência. Use essas informações para criar jogos mais estratégicos.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Fechar'),
                                ),
                              ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                      );
                    },
                  ),
                const SizedBox(height: 16),
                
                // Sequences
                if (patterns[PatternType.sequence]?.isNotEmpty ?? false) ...[
                  _buildPatternSection(
                    context,
                    'Sequências',
                    patterns[PatternType.sequence]!,
                    Icons.timeline,
                    Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                ],
                
                if (patterns[PatternType.cluster]?.isNotEmpty ?? false) ...[
                  _buildPatternSection(
                    context,
                    'Clusters',
                    patterns[PatternType.cluster]!,
                    Icons.group_work,
                    Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                ],
                
                if (patterns[PatternType.pair]?.isNotEmpty ?? false) ...[
                  _buildPatternSection(
                    context,
                    'Pares Frequentes',
                    patterns[PatternType.pair]!,
                    Icons.link,
                    Theme.of(context).colorScheme.tertiary,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPatternSection(
    BuildContext context,
    String title,
    List<Pattern> patterns,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${patterns.length}',
                style: TextStyle(
                  color: color,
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
          alignment: WrapAlignment.start,
          children: patterns.take(10).map((pattern) {
            return GestureDetector(
              onTap: () {
                HapticService.selectionClick();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Padrão selecionado: ${pattern.numbers.join(", ")}',
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: pattern.numbers.map((n) {
                    return Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                      child: Center(
                          child: Text(
                              n.toString().padLeft(2, '0'),
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
