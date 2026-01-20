import '../models/lottery_result.dart';
import 'ml_predictor.dart';
import 'pattern_analyzer.dart';

/// Indicador de tendência
enum TrendDirection {
  rising,
  falling,
  stable,
}

/// Análise de tendência para um número
class NumberTrend {
  final int number;
  final TrendDirection direction;
  final double changeRate; // Taxa de mudança (0-1)
  final int recentFrequency;
  final int historicalFrequency;

  NumberTrend({
    required this.number,
    required this.direction,
    required this.changeRate,
    required this.recentFrequency,
    required this.historicalFrequency,
  });
}

/// Serviço para análise de tendências em tempo real
class TrendAnalyzer {
  final MLPredictor _mlPredictor;
  final PatternAnalyzer _patternAnalyzer;

  TrendAnalyzer({
    MLPredictor? mlPredictor,
    PatternAnalyzer? patternAnalyzer,
  })  : _mlPredictor = mlPredictor ?? MLPredictor(),
        _patternAnalyzer = patternAnalyzer ?? PatternAnalyzer();

  /// Analisa tendências dos números
  List<NumberTrend> analyzeTrends(List<LotteryResult> results, {int recentWindow = 10}) {
    if (results.length < recentWindow) return [];

    final trends = <NumberTrend>[];
    final recentResults = results.take(recentWindow).toList();
    final historicalResults = results.skip(recentWindow).take(recentWindow).toList();

    // Calcula frequências
    final recentFrequencies = _calculateFrequencies(recentResults);
    final historicalFrequencies = _calculateFrequencies(historicalResults);

    for (int i = 1; i <= 25; i++) {
      final recentFreq = recentFrequencies[i] ?? 0;
      final historicalFreq = historicalFrequencies[i] ?? 0;

      TrendDirection direction;
      double changeRate;

      if (historicalFreq == 0) {
        direction = recentFreq > 0 ? TrendDirection.rising : TrendDirection.stable;
        changeRate = recentFreq > 0 ? 1.0 : 0.0;
      } else {
        final change = (recentFreq - historicalFreq) / historicalFreq;
        changeRate = change.abs();
        
        if (change > 0.2) {
          direction = TrendDirection.rising;
        } else if (change < -0.2) {
          direction = TrendDirection.falling;
        } else {
          direction = TrendDirection.stable;
        }
      }

      trends.add(NumberTrend(
        number: i,
        direction: direction,
        changeRate: changeRate.clamp(0.0, 1.0),
        recentFrequency: recentFreq,
        historicalFrequency: historicalFreq,
      ));
    }

    return trends;
  }

  /// Calcula frequências de números
  Map<int, int> _calculateFrequencies(List<LotteryResult> results) {
    final frequencies = <int, int>{};
    
    for (int i = 1; i <= 25; i++) {
      frequencies[i] = 0;
    }

    for (final result in results) {
      for (final number in result.drawnNumbers) {
        if (number >= 1 && number <= 25) {
          frequencies[number] = (frequencies[number] ?? 0) + 1;
        }
      }
    }

    return frequencies;
  }

  /// Detecta padrões emergentes
  List<String> detectEmergingPatterns(List<LotteryResult> results) {
    final alerts = <String>[];

    // Analisa padrões recentes
    final recentResults = results.take(5).toList();
    final patterns = _patternAnalyzer.analyzeAllPatterns(recentResults);

    // Verifica sequências emergentes
    final sequences = patterns[PatternType.sequence] ?? [];
    if (sequences.isNotEmpty) {
      final topSequence = sequences.first;
      if (topSequence.frequency >= 2) {
        alerts.add(
            'Sequência emergente detectada: ${topSequence.numbers.join(", ")} (${topSequence.frequency}x)');
      }
    }

    // Verifica clusters emergentes
    final clusters = patterns[PatternType.cluster] ?? [];
    if (clusters.isNotEmpty) {
      final topCluster = clusters.first;
      if (topCluster.frequency >= 2) {
        alerts.add(
            'Cluster emergente detectado: ${topCluster.numbers.join(", ")} (${topCluster.frequency}x)');
      }
    }

    // Verifica números em alta
    final trends = analyzeTrends(results);
    final risingNumbers = trends
        .where((t) => t.direction == TrendDirection.rising && t.changeRate > 0.3)
        .take(3)
        .map((t) => t.number)
        .toList();
    
    if (risingNumbers.isNotEmpty) {
      alerts.add('Números em alta: ${risingNumbers.join(", ")}');
    }

    return alerts;
  }

  /// Retorna números com tendência de alta
  List<int> getRisingNumbers(List<LotteryResult> results) {
    final trends = analyzeTrends(results);
    return trends
        .where((t) => t.direction == TrendDirection.rising)
        .map((t) => t.number)
        .toList();
  }

  /// Retorna números com tendência de baixa
  List<int> getFallingNumbers(List<LotteryResult> results) {
    final trends = analyzeTrends(results);
    return trends
        .where((t) => t.direction == TrendDirection.falling)
        .map((t) => t.number)
        .toList();
  }

  /// Calcula score de confiança da análise de tendências
  double getConfidence(List<LotteryResult> results) {
    if (results.length < 10) return 0.0;
    
    // Mais resultados = maior confiança
    final baseConfidence = (results.length / 100.0).clamp(0.0, 1.0);
    
    // Se o ML predictor está treinado, aumenta confiança
    if (_mlPredictor.isTrained) {
      return (baseConfidence + _mlPredictor.getConfidence()) / 2.0;
    }
    
    return baseConfidence;
  }
}
