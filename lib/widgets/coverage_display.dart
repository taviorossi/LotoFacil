import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/coverage_analyzer.dart';
import '../services/diversity_analyzer.dart';

/// Widget para exibir análise de cobertura de números
class CoverageDisplay extends StatelessWidget {
  final List<Game> games;
  final CoverageAnalyzer analyzer;
  final DiversityAnalyzer diversityAnalyzer;

  CoverageDisplay({
    super.key,
    required this.games,
    CoverageAnalyzer? analyzer,
    DiversityAnalyzer? diversityAnalyzer,
  })  : analyzer = analyzer ?? CoverageAnalyzer(),
        diversityAnalyzer = diversityAnalyzer ?? DiversityAnalyzer();

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) {
      return const SizedBox.shrink();
    }

    final coverage = analyzer.analyzeCoverage(games);
    final coverageScore =
        analyzer.calculateCoverageScore(coverage, games.length);
    final overRepresented =
        analyzer.getOverRepresentedNumbers(coverage, games.length);
    final underRepresented =
        analyzer.getUnderRepresentedNumbers(coverage, games.length);
    final missing = analyzer.getMissingNumbers(coverage);
    final percentages = analyzer.getCoveragePercentages(coverage, games.length);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Análise de Cobertura',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Flexible(
                  child: Builder(
                    builder: (context) {
                      final diversityScore =
                          diversityAnalyzer.calculateDiversityScore(games);
                      return Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getScoreColor(coverageScore)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getScoreColor(coverageScore),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Cobertura: $coverageScore',
                              style: TextStyle(
                                color: _getScoreColor(coverageScore),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getScoreColor(diversityScore)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getScoreColor(diversityScore),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Diversidade: $diversityScore',
                              style: TextStyle(
                                color: _getScoreColor(diversityScore),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Coverage visualization
            Text(
              'Distribuição de Números',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(25, (index) {
                final number = index + 1;
                final percentage = percentages[number] ?? 0.0;
                final count = coverage[number] ?? 0;

                Color color;
                if (percentage >= 70) {
                  color = Colors.green;
                } else if (percentage >= 40) {
                  color = Colors.orange;
                } else if (percentage > 0) {
                  color = Colors.orange[300]!;
                } else {
                  color = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3);
                }

                return Tooltip(
                  message:
                      'Número $number: $count vezes (${percentage.toStringAsFixed(1)}%)',
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.2),
                      border: Border.all(color: color, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        number.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            if (overRepresented.isNotEmpty ||
                underRepresented.isNotEmpty ||
                missing.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              if (overRepresented.isNotEmpty) ...[
                _buildInfoRow(
                  context,
                  'Sobre-representados',
                  overRepresented,
                  Colors.orange,
                  Icons.trending_up,
                ),
                const SizedBox(height: 8),
              ],
              if (underRepresented.isNotEmpty) ...[
                _buildInfoRow(
                  context,
                  'Sub-representados',
                  underRepresented,
                  Colors.blue,
                  Icons.trending_down,
                ),
                const SizedBox(height: 8),
              ],
              if (missing.isNotEmpty) ...[
                _buildInfoRow(
                  context,
                  'Não aparecem',
                  missing,
                  Colors.red,
                  Icons.cancel_outlined,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 65) return Colors.lightGreen;
    if (score >= 50) return Colors.orange;
    if (score >= 35) return Colors.deepOrange;
    return Colors.red;
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    List<int> numbers,
    Color color,
    IconData icon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: numbers.map((n) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: color, width: 1),
                    ),
                    child: Text(
                      n.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
