import '../models/lottery_result.dart';
import '../models/game.dart';

/// Modelo para representar um padrão detectado
class Pattern {
  final List<int> numbers;
  final int frequency;
  final PatternType type;

  Pattern({
    required this.numbers,
    required this.frequency,
    required this.type,
  });
}

enum PatternType {
  sequence, // Sequência consecutiva
  cluster,  // Cluster de números próximos
  pair,     // Par de números que aparecem juntos
}

/// Serviço para detectar padrões em resultados históricos
class PatternAnalyzer {
  /// Detecta sequências comuns nos resultados
  List<Pattern> detectSequences(List<LotteryResult> results, {int minLength = 3}) {
    final sequenceFrequency = <String, int>{};

    for (final result in results) {
      final sorted = List<int>.from(result.drawnNumbers)..sort();
      
      // Detecta todas as sequências de tamanho minLength ou maior
      for (int i = 0; i <= sorted.length - minLength; i++) {
        final sequence = sorted.sublist(i, i + minLength);
        
        // Verifica se é uma sequência consecutiva
        bool isConsecutive = true;
        for (int j = 0; j < sequence.length - 1; j++) {
          if (sequence[j + 1] - sequence[j] != 1) {
            isConsecutive = false;
            break;
          }
        }
        
        if (isConsecutive) {
          final key = sequence.join(',');
          sequenceFrequency[key] = (sequenceFrequency[key] ?? 0) + 1;
        }
      }
    }

    return sequenceFrequency.entries
        .where((e) => e.value > 1) // Apenas sequências que aparecem mais de uma vez
        .map((e) {
          final numbers = e.key.split(',').map((n) => int.parse(n)).toList();
          return Pattern(
            numbers: numbers,
            frequency: e.value,
            type: PatternType.sequence,
          );
        })
        .toList()
      ..sort((a, b) => b.frequency.compareTo(a.frequency));
  }

  /// Detecta clusters de números (números próximos que aparecem juntos)
  List<Pattern> detectClusters(List<LotteryResult> results, {int maxDistance = 3}) {
    final clusterFrequency = <String, int>{};

    for (final result in results) {
      final sorted = List<int>.from(result.drawnNumbers)..sort();
      
      // Agrupa números que estão próximos
      final clusters = <List<int>>[];
      var currentCluster = <int>[sorted[0]];
      
      for (int i = 1; i < sorted.length; i++) {
        if (sorted[i] - sorted[i - 1] <= maxDistance) {
          currentCluster.add(sorted[i]);
        } else {
          if (currentCluster.length >= 3) {
            clusters.add(List.from(currentCluster));
          }
          currentCluster = [sorted[i]];
        }
      }
      
      if (currentCluster.length >= 3) {
        clusters.add(currentCluster);
      }
      
      // Conta frequência de clusters
      for (final cluster in clusters) {
        final key = cluster.join(',');
        clusterFrequency[key] = (clusterFrequency[key] ?? 0) + 1;
      }
    }

    return clusterFrequency.entries
        .where((e) => e.value > 1)
        .map((e) {
          final numbers = e.key.split(',').map((n) => int.parse(n)).toList();
          return Pattern(
            numbers: numbers,
            frequency: e.value,
            type: PatternType.cluster,
          );
        })
        .toList()
      ..sort((a, b) => b.frequency.compareTo(a.frequency));
  }

  /// Detecta pares de números que aparecem frequentemente juntos
  List<Pattern> detectPairs(List<LotteryResult> results) {
    final pairFrequency = <String, int>{};

    for (final result in results) {
      final numbers = result.drawnNumbers.toList();
      
      // Gera todos os pares possíveis
      for (int i = 0; i < numbers.length; i++) {
        for (int j = i + 1; j < numbers.length; j++) {
          final pair = [numbers[i], numbers[j]]..sort();
          final key = '${pair[0]},${pair[1]}';
          pairFrequency[key] = (pairFrequency[key] ?? 0) + 1;
        }
      }
    }

    return pairFrequency.entries
        .where((e) => e.value >= 3) // Pares que aparecem pelo menos 3 vezes
        .map((e) {
          final numbers = e.key.split(',').map((n) => int.parse(n)).toList();
          return Pattern(
            numbers: numbers,
            frequency: e.value,
            type: PatternType.pair,
          );
        })
        .toList()
      ..sort((a, b) => b.frequency.compareTo(a.frequency));
  }

  /// Verifica se um jogo contém algum padrão conhecido
  bool containsPattern(Game game, List<Pattern> patterns) {
    final gameNumbers = game.sortedNumbers.toSet();
    
    for (final pattern in patterns) {
      final patternNumbers = pattern.numbers.toSet();
      if (patternNumbers.every((n) => gameNumbers.contains(n))) {
        return true;
      }
    }
    
    return false;
  }

  /// Retorna os padrões mais frequentes
  List<Pattern> getTopPatterns(List<Pattern> patterns, {int topCount = 10}) {
    return patterns.take(topCount).toList();
  }

  /// Analisa todos os padrões e retorna um resumo
  Map<PatternType, List<Pattern>> analyzeAllPatterns(List<LotteryResult> results) {
    return {
      PatternType.sequence: detectSequences(results),
      PatternType.cluster: detectClusters(results),
      PatternType.pair: detectPairs(results),
    };
  }
}
