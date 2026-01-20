import '../models/game.dart';
import '../models/lottery_result.dart';

/// Serviço para analisar estatísticas baseadas em posição
class PositionAnalyzer {
  /// Analisa quais números aparecem em cada posição
  /// Retorna um mapa: posição -> lista de números que apareceram nessa posição
  Map<int, List<int>> analyzePositionFrequency(List<Game> games) {
    final positionMap = <int, List<int>>{};

    for (final game in games) {
      final sorted = List<int>.from(game.sortedNumbers);
      for (int i = 0; i < sorted.length; i++) {
        final position = i + 1; // Posição 1-indexed
        if (!positionMap.containsKey(position)) {
          positionMap[position] = [];
        }
        positionMap[position]!.add(sorted[i]);
      }
    }

    return positionMap;
  }

  /// Analisa posições de números em resultados históricos
  Map<int, Map<int, int>> analyzePositionFrequencyFromResults(
      List<LotteryResult> results) {
    // Mapa: posição -> (número -> frequência)
    final positionFrequency = <int, Map<int, int>>{};

    for (final result in results) {
      final sorted = List<int>.from(result.drawnNumbers)..sort();
      for (int i = 0; i < sorted.length; i++) {
        final position = i + 1;
        final number = sorted[i];

        if (!positionFrequency.containsKey(position)) {
          positionFrequency[position] = {};
        }

        positionFrequency[position]![number] =
            (positionFrequency[position]![number] ?? 0) + 1;
      }
    }

    return positionFrequency;
  }

  /// Retorna os números mais frequentes em uma posição específica
  List<int> getTopNumbersForPosition(
      Map<int, Map<int, int>> positionFrequency, int position,
      {int topCount = 5}) {
    final positionData = positionFrequency[position];
    if (positionData == null || positionData.isEmpty) return [];

    final sorted = positionData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(topCount).map((e) => e.key).toList();
  }

  /// Retorna a posição mais comum para um número específico
  int? getMostCommonPositionForNumber(
      Map<int, Map<int, int>> positionFrequency, int number) {
    int? bestPosition;
    int maxFrequency = 0;

    for (final entry in positionFrequency.entries) {
      final frequency = entry.value[number] ?? 0;
      if (frequency > maxFrequency) {
        maxFrequency = frequency;
        bestPosition = entry.key;
      }
    }

    return bestPosition;
  }

  /// Retorna estatísticas de posição para um número
  Map<int, int> getPositionStatsForNumber(
      Map<int, Map<int, int>> positionFrequency, int number) {
    final stats = <int, int>{};

    for (final entry in positionFrequency.entries) {
      final frequency = entry.value[number] ?? 0;
      if (frequency > 0) {
        stats[entry.key] = frequency;
      }
    }

    return stats;
  }
}
