import '../models/game.dart';
import '../models/lottery_result.dart';

/// Serviço para analisar gaps (espaçamentos) entre números
class GapAnalyzer {
  /// Analisa os gaps em um jogo
  /// Retorna uma lista de gaps (diferenças entre números consecutivos)
  List<int> analyzeGaps(Game game) {
    final sorted = List<int>.from(game.sortedNumbers);
    if (sorted.length < 2) return [];

    final gaps = <int>[];
    for (int i = 0; i < sorted.length - 1; i++) {
      gaps.add(sorted[i + 1] - sorted[i]);
    }

    return gaps;
  }

  /// Analisa gaps em múltiplos jogos e retorna estatísticas
  Map<int, int> analyzeGapFrequency(List<Game> games) {
    final gapFrequency = <int, int>{};

    for (final game in games) {
      final gaps = analyzeGaps(game);
      for (final gap in gaps) {
        gapFrequency[gap] = (gapFrequency[gap] ?? 0) + 1;
      }
    }

    return gapFrequency;
  }

  /// Analisa gaps em resultados históricos
  Map<int, int> analyzeGapFrequencyFromResults(List<LotteryResult> results) {
    final gapFrequency = <int, int>{};

    for (final result in results) {
      final sorted = List<int>.from(result.drawnNumbers)..sort();
      if (sorted.length < 2) continue;

      for (int i = 0; i < sorted.length - 1; i++) {
        final gap = sorted[i + 1] - sorted[i];
        gapFrequency[gap] = (gapFrequency[gap] ?? 0) + 1;
      }
    }

    return gapFrequency;
  }

  /// Retorna o gap médio de um jogo
  double getAverageGap(Game game) {
    final gaps = analyzeGaps(game);
    if (gaps.isEmpty) return 0.0;
    return gaps.reduce((a, b) => a + b) / gaps.length;
  }

  /// Retorna o gap máximo de um jogo
  int getMaxGap(Game game) {
    final gaps = analyzeGaps(game);
    if (gaps.isEmpty) return 0;
    return gaps.reduce((a, b) => a > b ? a : b);
  }

  /// Retorna o gap mínimo de um jogo
  int getMinGap(Game game) {
    final gaps = analyzeGaps(game);
    if (gaps.isEmpty) return 0;
    return gaps.reduce((a, b) => a < b ? a : b);
  }

  /// Verifica se um jogo tem gaps muito grandes (indicando distribuição ruim)
  bool hasLargeGaps(Game game, {int maxGap = 5}) {
    final gaps = analyzeGaps(game);
    return gaps.any((gap) => gap > maxGap);
  }

  /// Retorna a distribuição de gaps (quantos gaps de cada tamanho)
  Map<int, int> getGapDistribution(Game game) {
    final gaps = analyzeGaps(game);
    final distribution = <int, int>{};

    for (final gap in gaps) {
      distribution[gap] = (distribution[gap] ?? 0) + 1;
    }

    return distribution;
  }
}
