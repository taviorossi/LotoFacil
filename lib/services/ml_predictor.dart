import 'dart:math';
import '../models/lottery_result.dart';

/// Modelo simples de Machine Learning para prever probabilidades de números
/// Usa análise estatística ponderada baseada em padrões históricos
class MLPredictor {
  final Map<int, double> _numberProbabilities = {};
  final Map<int, List<int>> _recentAppearances = {};
  final Map<String, double> _patternWeights = {};
  final Map<int, List<double>> _probabilityHistory = {};
  
  static const int _maxHistory = 100;
  static const double _decayFactor = 0.95;

  /// Treina o modelo com dados históricos
  void train(List<LotteryResult> results) {
    if (results.isEmpty) {
      return;
    }

    final recentResults = results.length > _maxHistory
        ? results.take(_maxHistory).toList()
        : results;

    _numberProbabilities.clear();
    _recentAppearances.clear();
    _probabilityHistory.clear();

    for (int i = 1; i <= 25; i++) {
      _numberProbabilities[i] = 0.0;
      _recentAppearances[i] = [];
      _probabilityHistory[i] = [];
    }

    for (int i = 0; i < recentResults.length; i++) {
      final weight = pow(_decayFactor, i).toDouble();
      final result = recentResults[i];

      if (result.drawnNumbers.isEmpty) continue;

      for (final number in result.drawnNumbers) {
        if (number >= 1 && number <= 25) {
          _numberProbabilities[number] =
              (_numberProbabilities[number] ?? 0.0) + weight;
          _recentAppearances[number]!.add(i);
        }
      }
    }

    final total = _numberProbabilities.values.fold(0.0, (a, b) => a + b);
    if (total > 0) {
      for (int i = 1; i <= 25; i++) {
        final prob = (_numberProbabilities[i] ?? 0.0) / total;
        _numberProbabilities[i] = prob;
        _probabilityHistory[i]!.add(prob);
        if (_probabilityHistory[i]!.length > 50) {
          _probabilityHistory[i]!.removeAt(0);
        }
      }
    } else {
      const uniformProb = 1.0 / 25.0;
      for (int i = 1; i <= 25; i++) {
        _numberProbabilities[i] = uniformProb;
        _probabilityHistory[i]!.add(uniformProb);
      }
    }

    _analyzePatterns(recentResults);
  }

  /// Analisa padrões nos resultados
  void _analyzePatterns(List<LotteryResult> results) {
    _patternWeights.clear();

    for (final result in results) {
      final sorted = List<int>.from(result.drawnNumbers)..sort();
      
      for (int i = 0; i <= sorted.length - 3; i++) {
        if (sorted[i + 1] == sorted[i] + 1 && 
            sorted[i + 2] == sorted[i + 1] + 1) {
          final pattern = 'seq_${sorted[i]}_${sorted[i + 1]}_${sorted[i + 2]}';
          _patternWeights[pattern] = (_patternWeights[pattern] ?? 0.0) + 1.0;
        }
      }
    }

    final maxPatternWeight = _patternWeights.values.isEmpty
        ? 1.0
        : _patternWeights.values.reduce((a, b) => a > b ? a : b);
    if (maxPatternWeight > 0) {
      for (final key in _patternWeights.keys.toList()) {
        _patternWeights[key] = _patternWeights[key]! / maxPatternWeight;
      }
    }
  }

  /// Retorna a probabilidade prevista para um número
  double getProbability(int number) {
    return _numberProbabilities[number] ?? 0.0;
  }

  /// Retorna todas as probabilidades
  Map<int, double> getAllProbabilities() {
    return Map.unmodifiable(_numberProbabilities);
  }

  /// Retorna os números com maior probabilidade prevista
  List<int> getTopPredictedNumbers({int count = 15}) {
    final sorted = _numberProbabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.take(count).map((e) => e.key).toList();
  }

  /// Ajusta probabilidades baseado em um novo resultado.
  /// Aplica o mesmo _decayFactor usado em train(), tratando o resultado novo
  /// como peso 1.0 e antigos como _decayFactor — assim train() e
  /// updateWithResult() ficam consistentes.
  void updateWithResult(LotteryResult result) {
    final drawn = result.drawnNumbers.toSet();
    for (int i = 1; i <= 25; i++) {
      final prior = _numberProbabilities[i] ?? 0.0;
      final increment = drawn.contains(i) ? 1.0 : 0.0;
      _numberProbabilities[i] = prior * _decayFactor + increment;
    }

    final total = _numberProbabilities.values.fold(0.0, (a, b) => a + b);
    if (total > 0) {
      for (int i = 1; i <= 25; i++) {
        final prob = (_numberProbabilities[i] ?? 0.0) / total;
        _numberProbabilities[i] = prob;
        _probabilityHistory[i] ??= [];
        _probabilityHistory[i]!.add(prob);
        if (_probabilityHistory[i]!.length > 50) {
          _probabilityHistory[i]!.removeAt(0);
        }
      }
    }
  }

  /// Retorna score de confiança do modelo (0-1)
  double getConfidence() {
    if (_numberProbabilities.isEmpty) return 0.0;
    
    try {
      double entropy = 0.0;
      for (final prob in _numberProbabilities.values) {
        if (prob > 0 && prob <= 1.0) {
          entropy -= prob * log(prob) / ln2;
        }
      }
      
      final maxEntropy = log(25) / ln2;
      if (maxEntropy <= 0) return 0.0;
      
      final confidence = 1.0 - (entropy / maxEntropy);
      return confidence.clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  /// Retorna score de confiança para um número específico (0-1)
  /// Baseado na estabilidade e consistência das probabilidades históricas
  double getConfidenceForNumber(int number) {
    if (!_probabilityHistory.containsKey(number) || 
        _probabilityHistory[number]!.isEmpty) {
      return 0.0;
    }

    final history = _probabilityHistory[number]!;
    if (history.length < 2) {
      return 0.3;
    }

    try {
      final mean = history.reduce((a, b) => a + b) / history.length;
      double variance = 0.0;
      for (final prob in history) {
        variance += pow(prob - mean, 2);
      }
      variance /= history.length;

      final stdDev = sqrt(variance);
      final normalizedStdDev = stdDev.clamp(0.0, 0.1) / 0.1;

      final stabilityConfidence = 1.0 - normalizedStdDev;
      final dataConfidence = (history.length / 50.0).clamp(0.0, 1.0);
      final confidence = (stabilityConfidence * 0.7 + dataConfidence * 0.3);
      return confidence.clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  /// Retorna mapa com confiança de todos os números
  Map<int, double> getAllConfidences() {
    final confidences = <int, double>{};
    for (int i = 1; i <= 25; i++) {
      confidences[i] = getConfidenceForNumber(i);
    }
    return Map.unmodifiable(confidences);
  }

  /// Reinicia o modelo
  void reset() {
    _numberProbabilities.clear();
    _recentAppearances.clear();
    _patternWeights.clear();
    _probabilityHistory.clear();
  }

  /// Retorna se o modelo foi treinado
  bool get isTrained => _numberProbabilities.isNotEmpty;
}
