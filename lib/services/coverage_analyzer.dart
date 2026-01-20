import 'dart:math';
import '../models/game.dart';

/// Serviço para analisar a cobertura de números entre múltiplos jogos
class CoverageAnalyzer {
  /// Analisa a distribuição de números em uma lista de jogos
  /// Retorna um mapa com a contagem de cada número (1-25)
  Map<int, int> analyzeCoverage(List<Game> games) {
    final coverage = <int, int>{};

    // Inicializa todos os números de 1 a 25
    for (int i = 1; i <= 25; i++) {
      coverage[i] = 0;
    }

    // Conta quantas vezes cada número aparece
    for (final game in games) {
      for (final number in game.numbers) {
        if (number >= 1 && number <= 25) {
          coverage[number] = (coverage[number] ?? 0) + 1;
        }
      }
    }

    return coverage;
  }

  /// Retorna números que estão sobre-representados (aparecem muito)
  List<int> getOverRepresentedNumbers(Map<int, int> coverage, int totalGames) {
    if (totalGames == 0) return [];

    // Calcula média esperada (assumindo distribuição uniforme)
    // Para um jogo de 15 números, cada número deveria aparecer em ~60% dos jogos
    // Para um jogo de 20 números, cada número deveria aparecer em ~80% dos jogos
    // Usamos uma média conservadora de 70%
    final expectedAverage = (totalGames * 0.7).round();

    return coverage.entries
        .where((entry) => entry.value > expectedAverage * 1.5)
        .map((entry) => entry.key)
        .toList()
      ..sort();
  }

  /// Retorna números que estão sub-representados (aparecem pouco)
  List<int> getUnderRepresentedNumbers(Map<int, int> coverage, int totalGames) {
    if (totalGames == 0) return [];

    // Calcula média esperada
    final expectedAverage = (totalGames * 0.7).round();

    return coverage.entries
        .where((entry) => entry.value < expectedAverage * 0.5)
        .map((entry) => entry.key)
        .toList()
      ..sort();
  }

  /// Retorna números que não aparecem em nenhum jogo
  List<int> getMissingNumbers(Map<int, int> coverage) {
    return coverage.entries
        .where((entry) => entry.value == 0)
        .map((entry) => entry.key)
        .toList()
      ..sort();
  }

  /// Calcula um score de cobertura (0-100)
  /// 100 = distribuição perfeita, 0 = muito desbalanceado
  int calculateCoverageScore(Map<int, int> coverage, int totalGames) {
    if (totalGames == 0) return 0;

    final values = coverage.values.toList();
    if (values.isEmpty) return 0;

    // Calcula média e desvio padrão
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) /
            values.length;
    final stdDev = sqrt(variance);

    // Score baseado no coeficiente de variação (CV = stdDev / mean)
    // CV baixo = distribuição uniforme = score alto
    if (mean == 0) return 0;

    final cv = stdDev / mean;
    // CV ideal é próximo de 0 (distribuição uniforme)
    // Score = 100 * (1 - min(cv, 1.0))
    final score = (100 * (1.0 - cv.clamp(0.0, 1.0))).round();

    return score.clamp(0, 100);
  }

  /// Retorna a porcentagem de cobertura de cada número
  Map<int, double> getCoveragePercentages(
      Map<int, int> coverage, int totalGames) {
    if (totalGames == 0) {
      return {for (int i = 1; i <= 25; i++) i: 0.0};
    }

    return {
      for (final entry in coverage.entries)
        entry.key: (entry.value / totalGames * 100)
    };
  }
}
