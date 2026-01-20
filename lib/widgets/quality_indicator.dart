import 'package:flutter/material.dart';
import '../services/game_quality_analyzer.dart';

/// Widget para exibir o indicador de qualidade de um jogo
class QualityIndicator extends StatelessWidget {
  final int qualityScore;
  final bool showLabel;

  const QualityIndicator({
    super.key,
    required this.qualityScore,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final analyzer = GameQualityAnalyzer();
    final description = analyzer.getQualityDescription(qualityScore);
    
    Color color;
    if (qualityScore >= 80) {
      color = Colors.green;
    } else if (qualityScore >= 65) {
      color = Colors.lightGreen;
    } else if (qualityScore >= 50) {
      color = Colors.orange;
    } else if (qualityScore >= 35) {
      color = Colors.deepOrange;
    } else {
      color = Colors.red;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                '$qualityScore',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}
