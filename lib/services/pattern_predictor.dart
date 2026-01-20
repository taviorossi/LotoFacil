import '../models/lottery_result.dart';
import '../models/game.dart';
import 'pattern_analyzer.dart';
import 'trend_analyzer.dart';

/// Representa uma predição de padrão
class PatternPrediction {
  final List<int> numbers;
  final PatternType type;
  final double confidence;
  final String reason;

  PatternPrediction({
    required this.numbers,
    required this.type,
    required this.confidence,
    required this.reason,
  });
}

/// Serviço para prever padrões sequenciais futuros
class PatternPredictor {
  final PatternAnalyzer _patternAnalyzer;
  final TrendAnalyzer _trendAnalyzer;

  PatternPredictor({
    PatternAnalyzer? patternAnalyzer,
    TrendAnalyzer? trendAnalyzer,
  })  : _patternAnalyzer = patternAnalyzer ?? PatternAnalyzer(),
        _trendAnalyzer = trendAnalyzer ?? TrendAnalyzer();

  /// Prediz padrões que podem aparecer no próximo sorteio
  List<PatternPrediction> predictPatterns(List<LotteryResult> results) {
    if (results.length < 10) return [];

    final predictions = <PatternPrediction>[];

    final allPatterns = _patternAnalyzer.analyzeAllPatterns(results);
    
    predictions.addAll(_predictSequences(results, allPatterns[PatternType.sequence] ?? []));
    predictions.addAll(_predictClusters(results, allPatterns[PatternType.cluster] ?? []));
    predictions.addAll(_predictPairs(results, allPatterns[PatternType.pair] ?? []));

    predictions.sort((a, b) => b.confidence.compareTo(a.confidence));

    return predictions.take(10).toList();
  }

  /// Prediz sequências que podem aparecer
  List<PatternPrediction> _predictSequences(
    List<LotteryResult> results,
    List<Pattern> historicalSequences,
  ) {
    final predictions = <PatternPrediction>[];

    if (historicalSequences.isEmpty) return predictions;

    final trends = _trendAnalyzer.analyzeTrends(results);
    final risingNumbers = trends
        .where((t) => t.direction == TrendDirection.rising)
        .map((t) => t.number)
        .toList();

    for (final pattern in historicalSequences.take(5)) {
      final patternNumbers = pattern.numbers;
      final hasRisingNumbers = patternNumbers.any((n) => risingNumbers.contains(n));

      if (hasRisingNumbers) {
        final frequencyWeight = (pattern.frequency / results.length).clamp(0.0, 0.5);
        final trendWeight = patternNumbers
                .where((n) => risingNumbers.contains(n))
                .length /
            patternNumbers.length *
            0.5;

        final confidence = (frequencyWeight + trendWeight).clamp(0.0, 1.0);

        predictions.add(PatternPrediction(
          numbers: patternNumbers,
          type: PatternType.sequence,
          confidence: confidence,
          reason: 'Sequência frequente (${pattern.frequency}x) com números em alta',
        ));
      }
    }

    return predictions;
  }

  /// Prediz clusters que podem aparecer
  List<PatternPrediction> _predictClusters(
    List<LotteryResult> results,
    List<Pattern> historicalClusters,
  ) {
    final predictions = <PatternPrediction>[];

    if (historicalClusters.isEmpty) return predictions;

    final trends = _trendAnalyzer.analyzeTrends(results);
    final risingNumbers = trends
        .where((t) => t.direction == TrendDirection.rising)
        .map((t) => t.number)
        .toList();

    for (final pattern in historicalClusters.take(5)) {
      final patternNumbers = pattern.numbers;
      final hasRisingNumbers = patternNumbers.any((n) => risingNumbers.contains(n));

      if (hasRisingNumbers) {
        final frequencyWeight = (pattern.frequency / results.length).clamp(0.0, 0.4);
        final trendWeight = patternNumbers
                .where((n) => risingNumbers.contains(n))
                .length /
            patternNumbers.length *
            0.4;
        final recencyWeight = 0.2;

        final confidence = (frequencyWeight + trendWeight + recencyWeight).clamp(0.0, 1.0);

        predictions.add(PatternPrediction(
          numbers: patternNumbers,
          type: PatternType.cluster,
          confidence: confidence,
          reason: 'Cluster frequente (${pattern.frequency}x) com números em alta',
        ));
      }
    }

    return predictions;
  }

  /// Prediz pares que podem aparecer
  List<PatternPrediction> _predictPairs(
    List<LotteryResult> results,
    List<Pattern> historicalPairs,
  ) {
    final predictions = <PatternPrediction>[];

    if (historicalPairs.isEmpty) return predictions;

    final trends = _trendAnalyzer.analyzeTrends(results);
    final risingNumbers = trends
        .where((t) => t.direction == TrendDirection.rising)
        .map((t) => t.number)
        .toList();

    for (final pattern in historicalPairs.take(10)) {
      final patternNumbers = pattern.numbers;
      final hasRisingNumbers = patternNumbers.any((n) => risingNumbers.contains(n));

      if (hasRisingNumbers && pattern.frequency >= 5) {
        final frequencyWeight = (pattern.frequency / results.length).clamp(0.0, 0.3);
        final trendWeight = patternNumbers
                .where((n) => risingNumbers.contains(n))
                .length /
            patternNumbers.length *
            0.5;
        final recencyWeight = 0.2;

        final confidence = (frequencyWeight + trendWeight + recencyWeight).clamp(0.0, 1.0);

        predictions.add(PatternPrediction(
          numbers: patternNumbers,
          type: PatternType.pair,
          confidence: confidence,
          reason: 'Par frequente (${pattern.frequency}x) com números em alta',
        ));
      }
    }

    return predictions;
  }

  /// Sugere números para um jogo baseado em padrões previstos
  List<int> suggestNumbersFromPatterns(
    List<LotteryResult> results, {
    int count = 5,
  }) {
    final predictions = predictPatterns(results);
    final suggestedNumbers = <int>{};

    for (final prediction in predictions.take(count)) {
      suggestedNumbers.addAll(prediction.numbers);
    }

    return suggestedNumbers.take(count).toList();
  }

  /// Verifica se um jogo contém padrões previstos
  bool gameContainsPredictedPatterns(Game game, List<LotteryResult> results) {
    final predictions = predictPatterns(results);
    final gameNumbers = game.numbers.toSet();

    for (final prediction in predictions) {
      final patternNumbers = prediction.numbers.toSet();
      if (patternNumbers.every((n) => gameNumbers.contains(n))) {
        return true;
      }
    }

    return false;
  }

  /// Retorna score de um jogo baseado em padrões previstos
  double getPatternScore(Game game, List<LotteryResult> results) {
    final predictions = predictPatterns(results);
    final gameNumbers = game.numbers.toSet();
    double score = 0.0;

    for (final prediction in predictions) {
      final patternNumbers = prediction.numbers.toSet();
      final matches = patternNumbers.where((n) => gameNumbers.contains(n)).length;
      
      if (matches == patternNumbers.length) {
        score += prediction.confidence * 1.0;
      } else if (matches > 0) {
        score += prediction.confidence * (matches / patternNumbers.length) * 0.5;
      }
    }

    return score.clamp(0.0, 1.0);
  }
}
