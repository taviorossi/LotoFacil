import '../models/game.dart';
import 'statistics_service.dart';
import 'lotofacil_service.dart';

/// Per-factor score breakdown (each 0..100). Average is the overall quality.
class QualityBreakdown {
  final int oddEven;
  final int sumBalance;
  final int statistical;
  final int pattern;
  const QualityBreakdown({
    required this.oddEven,
    required this.sumBalance,
    required this.statistical,
    required this.pattern,
  });

  int get total => ((oddEven + sumBalance + statistical + pattern) / 4).round();
}

/// Serviço para analisar a qualidade de um jogo (score 0-100)
class GameQualityAnalyzer {
  final StatisticsService _statisticsService;

  static const Set<int> _primes = {2, 3, 5, 7, 11, 13, 17, 19, 23};
  static const Set<int> _fibonacci = {1, 2, 3, 5, 8, 13, 21};

  GameQualityAnalyzer({StatisticsService? statisticsService})
      : _statisticsService = statisticsService ?? StatisticsService();

  /// Calcula o score de qualidade do jogo (0-100)
  /// Baseado em: balance (odd/even, sum, distribution), statistical alignment, pattern compliance
  int calculateQualityScore(Game game) {
    final b = calculateBreakdown(game);
    return b.total;
  }

  /// Per-factor breakdown of the quality score. Each factor is 0–100; the
  /// total is the rounded average (i.e. each contributes 25 to a 100-point
  /// total, matching [calculateQualityScore]).
  QualityBreakdown calculateBreakdown(Game game) {
    final quantity = game.numbers.length;
    final oddEven = _calculateOddEvenScore(game);
    final sum = _calculateSumScore(game, quantity);
    final statistical = _calculateStatisticalScore(game);
    final pattern = _calculatePatternScore(game);
    return QualityBreakdown(
      oddEven: (oddEven * 100).round(),
      sumBalance: (sum * 100).round(),
      statistical: (statistical * 100).round(),
      pattern: (pattern * 100).round(),
    );
  }

  /// Calcula score de balanceamento ímpar/par (0-1)
  double _calculateOddEvenScore(Game game) {
    final oddCount = game.numbers.where((n) => n.isOdd).length;
    final evenCount = game.numbers.length - oddCount;
    final diff = (oddCount - evenCount).abs();
    final total = game.numbers.length;

    // Ideal: diferença de 0 ou 1
    if (diff <= 1) return 1.0;
    // Aceitável: diferença de 2 ou 3
    if (diff <= 3) return 0.7;
    // Ruim: diferença maior
    return (1.0 - (diff / total)).clamp(0.0, 1.0);
  }

  /// Calcula score de soma (0-1)
  double _calculateSumScore(Game game, int quantity) {
    final (minSum, maxSum) = LotofacilService.calculateSumRange(quantity);
    final sum = game.numbers.reduce((a, b) => a + b);
    final range = maxSum - minSum;
    final center = (minSum + maxSum) / 2;

    // Distância do centro (normalizada)
    final distanceFromCenter = (sum - center).abs();
    final normalizedDistance = distanceFromCenter / (range / 2);

    // Score: 1.0 no centro, diminui conforme se afasta
    return (1.0 - normalizedDistance).clamp(0.0, 1.0);
  }

  /// Calcula score de alinhamento estatístico (0-1)
  double _calculateStatisticalScore(Game game) {
    final frequencyMap = _statisticsService.getAllStatistics();
    final frequencies = game.numbers.map((n) => frequencyMap[n] ?? 0).toList();

    if (frequencies.isEmpty) return 0.5;

    // Calcula média de frequência dos números do jogo
    final avgFrequency = frequencies.reduce((a, b) => a + b) / frequencies.length;

    // Calcula média geral de frequência
    final allFrequencies = frequencyMap.values.toList();
    final globalAvg = allFrequencies.reduce((a, b) => a + b) / allFrequencies.length;

    // Score baseado na proximidade da média global
    // Ideal: próximo da média (balanceado)
    final ratio = avgFrequency / globalAvg;
    if (ratio >= 0.9 && ratio <= 1.1) return 1.0;
    if (ratio >= 0.8 && ratio <= 1.2) return 0.8;
    if (ratio >= 0.7 && ratio <= 1.3) return 0.6;
    return 0.4;
  }

  /// Calcula score de padrões (0-1)
  double _calculatePatternScore(Game game) {
    double score = 0.0;

    // 1. Primes (0-0.3)
    final primeCount = game.numbers.where((n) => _primes.contains(n)).length;
    // Ideal: 4-7 primos
    if (primeCount >= 4 && primeCount <= 7) {
      score += 0.3;
    } else if (primeCount >= 3 && primeCount <= 8) {
      score += 0.2;
    } else {
      score += 0.1;
    }

    // 2. Fibonacci (0-0.3)
    final fibCount = game.numbers.where((n) => _fibonacci.contains(n)).length;
    // Ideal: 3-6 fibonacci
    if (fibCount >= 3 && fibCount <= 6) {
      score += 0.3;
    } else if (fibCount >= 2 && fibCount <= 7) {
      score += 0.2;
    } else {
      score += 0.1;
    }

    // 3. Sequences (0-0.2)
    final maxSequence = _getMaxSequenceLength(game.numbers);
    // Ideal: sem sequências longas (>5)
    if (maxSequence <= 3) {
      score += 0.2;
    } else if (maxSequence <= 5) {
      score += 0.1;
    }

    // 4. Repeating from last draw (0-0.2)
    final latest = _statisticsService.latestResult;
    if (latest != null) {
      final repeating = game.numbers.where((n) => latest.drawnNumbers.contains(n)).length;
      // Ideal: 8-10 números repetindo
      if (repeating >= 8 && repeating <= 10) {
        score += 0.2;
      } else if (repeating >= 7 && repeating <= 11) {
        score += 0.1;
      }
    } else {
      score += 0.1; // Sem dados, dá score neutro
    }

    return score;
  }

  /// Retorna o comprimento da maior sequência
  int _getMaxSequenceLength(List<int> numbers) {
    if (numbers.isEmpty) return 0;
    final sorted = List<int>.from(numbers)..sort();

    int maxSeq = 1;
    int currentSeq = 1;

    for (int i = 0; i < sorted.length - 1; i++) {
      if (sorted[i] + 1 == sorted[i + 1]) {
        currentSeq++;
        if (currentSeq > maxSeq) {
          maxSeq = currentSeq;
        }
      } else {
        currentSeq = 1;
      }
    }

    return maxSeq;
  }

  /// Retorna uma descrição textual do score
  String getQualityDescription(int score) {
    if (score >= 80) return 'Excelente';
    if (score >= 65) return 'Muito Bom';
    if (score >= 50) return 'Bom';
    if (score >= 35) return 'Regular';
    return 'Baixo';
  }
}
