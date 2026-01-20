import '../models/lottery_result.dart';
import 'dart:math';

/// Representa uma correlação entre números
class NumberCorrelation {
  final int number1;
  final int number2;
  final double correlation;
  final int coOccurrences;
  final double expectedCoOccurrences;

  NumberCorrelation({
    required this.number1,
    required this.number2,
    required this.correlation,
    required this.coOccurrences,
    required this.expectedCoOccurrences,
  });

  /// Retorna se a correlação é significativa (positiva ou negativa)
  bool get isSignificant => correlation.abs() > 0.3;

  /// Retorna se a correlação é positiva (números aparecem juntos)
  bool get isPositive => correlation > 0.3;

  /// Retorna se a correlação é negativa (números raramente aparecem juntos)
  bool get isNegative => correlation < -0.3;
}

/// Serviço para análise de correlação entre números
class CorrelationAnalyzer {
  /// Calcula correlação entre todos os pares de números
  Map<String, NumberCorrelation> analyzeCorrelations(
    List<LotteryResult> results,
  ) {
    if (results.isEmpty) return {};

    final correlations = <String, NumberCorrelation>{};
    final totalResults = results.length;

    final individualFrequencies = <int, int>{};
    for (int i = 1; i <= 25; i++) {
      individualFrequencies[i] = 0;
    }

    for (final result in results) {
      for (final number in result.drawnNumbers) {
        if (number >= 1 && number <= 25) {
          individualFrequencies[number] = (individualFrequencies[number] ?? 0) + 1;
        }
      }
    }

    final coOccurrences = <String, int>{};
    for (final result in results) {
      final numbers = result.drawnNumbers.toList();
      for (int i = 0; i < numbers.length; i++) {
        for (int j = i + 1; j < numbers.length; j++) {
          final n1 = numbers[i];
          final n2 = numbers[j];
          if (n1 >= 1 && n1 <= 25 && n2 >= 1 && n2 <= 25) {
            final key = n1 < n2 ? '$n1-$n2' : '$n2-$n1';
            coOccurrences[key] = (coOccurrences[key] ?? 0) + 1;
          }
        }
      }
    }

    for (int i = 1; i <= 25; i++) {
      for (int j = i + 1; j <= 25; j++) {
        final key = '$i-$j';
        final coOccur = coOccurrences[key] ?? 0;
        final freq1 = individualFrequencies[i] ?? 0;
        final freq2 = individualFrequencies[j] ?? 0;

        final prob1 = freq1 / totalResults;
        final prob2 = freq2 / totalResults;
        final expectedCoOccur = prob1 * prob2 * totalResults;

        final observed = coOccur.toDouble();
        final expected = expectedCoOccur;

        double correlation = 0.0;
        if (expected > 0) {
          final diff = observed - expected;
          final maxDiff = min(freq1, freq2).toDouble();
          correlation = maxDiff > 0 ? (diff / maxDiff).clamp(-1.0, 1.0) : 0.0;
        }

        correlations[key] = NumberCorrelation(
          number1: i,
          number2: j,
          correlation: correlation,
          coOccurrences: coOccur,
          expectedCoOccurrences: expected,
        );
      }
    }

    return correlations;
  }

  /// Retorna correlações significativas (positivas ou negativas)
  List<NumberCorrelation> getSignificantCorrelations(
    List<LotteryResult> results, {
    double threshold = 0.3,
  }) {
    final allCorrelations = analyzeCorrelations(results);
    return allCorrelations.values
        .where((c) => c.correlation.abs() > threshold)
        .toList()
      ..sort((a, b) => b.correlation.abs().compareTo(a.correlation.abs()));
  }

  /// Retorna números que têm correlação positiva forte com um número específico
  List<int> getCorrelatedNumbers(
    List<LotteryResult> results,
    int number, {
    double threshold = 0.3,
  }) {
    final correlations = analyzeCorrelations(results);
    final correlated = <int>[];

    for (int i = 1; i <= 25; i++) {
      if (i == number) continue;
      final key = number < i ? '$number-$i' : '$i-$number';
      final corr = correlations[key];
      if (corr != null && corr.correlation > threshold) {
        correlated.add(i);
      }
    }

    return correlated;
  }

  /// Retorna números que têm correlação negativa forte com um número específico
  List<int> getAntiCorrelatedNumbers(
    List<LotteryResult> results,
    int number, {
    double threshold = 0.3,
  }) {
    final correlations = analyzeCorrelations(results);
    final antiCorrelated = <int>[];

    for (int i = 1; i <= 25; i++) {
      if (i == number) continue;
      final key = number < i ? '$number-$i' : '$i-$number';
      final corr = correlations[key];
      if (corr != null && corr.correlation < -threshold) {
        antiCorrelated.add(i);
      }
    }

    return antiCorrelated;
  }

  /// Calcula correlação entre triplas de números
  Map<String, double> analyzeTripletCorrelations(
    List<LotteryResult> results,
  ) {
    if (results.isEmpty) return {};

    final tripletFrequencies = <String, int>{};

    for (final result in results) {
      final numbers = result.drawnNumbers.toList()..sort();
      for (int i = 0; i < numbers.length; i++) {
        for (int j = i + 1; j < numbers.length; j++) {
          for (int k = j + 1; k < numbers.length; k++) {
            final triplet = [numbers[i], numbers[j], numbers[k]];
            final key = triplet.join('-');
            tripletFrequencies[key] = (tripletFrequencies[key] ?? 0) + 1;
          }
        }
      }
    }

    final correlations = <String, double>{};
    final avgFrequency = tripletFrequencies.values.isEmpty
        ? 0.0
        : tripletFrequencies.values.reduce((a, b) => a + b) /
            tripletFrequencies.length;

    for (final entry in tripletFrequencies.entries) {
      if (avgFrequency > 0) {
        final correlation = (entry.value / avgFrequency - 1.0).clamp(-1.0, 1.0);
        correlations[entry.key] = correlation;
      }
    }

    return correlations;
  }

  /// Retorna as triplas mais correlacionadas
  List<MapEntry<String, double>> getTopTripletCorrelations(
    List<LotteryResult> results, {
    int topCount = 10,
  }) {
    final correlations = analyzeTripletCorrelations(results);
    final sorted = correlations.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(topCount).toList();
  }
}
