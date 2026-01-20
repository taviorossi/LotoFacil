import '../models/game.dart';

/// Serviço para analisar diversidade entre jogos
class DiversityAnalyzer {
  /// Calcula a similaridade entre dois jogos (0-1)
  /// 0 = completamente diferentes, 1 = idênticos
  double calculateSimilarity(Game game1, Game game2) {
    final numbers1 = game1.sortedNumbers.toSet();
    final numbers2 = game2.sortedNumbers.toSet();
    
    // Jaccard similarity: intersection / union
    final intersection = numbers1.intersection(numbers2).length;
    final union = numbers1.union(numbers2).length;
    
    if (union == 0) return 0.0;
    return intersection / union;
  }

  /// Calcula o score de diversidade entre múltiplos jogos (0-100)
  /// 100 = todos os jogos são completamente diferentes
  /// 0 = todos os jogos são idênticos
  int calculateDiversityScore(List<Game> games) {
    if (games.length < 2) return 100;

    double totalSimilarity = 0.0;
    int comparisons = 0;

    for (int i = 0; i < games.length; i++) {
      for (int j = i + 1; j < games.length; j++) {
        totalSimilarity += calculateSimilarity(games[i], games[j]);
        comparisons++;
      }
    }

    if (comparisons == 0) return 100;

    final avgSimilarity = totalSimilarity / comparisons;
    // Converte para score de diversidade (inverte)
    final diversityScore = (100 * (1.0 - avgSimilarity)).round();
    
    return diversityScore.clamp(0, 100);
  }

  /// Verifica se dois jogos são muito similares
  bool areTooSimilar(Game game1, Game game2, {double threshold = 0.7}) {
    return calculateSimilarity(game1, game2) >= threshold;
  }

  /// Retorna jogos que são muito similares a um jogo dado
  List<int> findSimilarGames(Game targetGame, List<Game> games,
      {double threshold = 0.7}) {
    final similarIndices = <int>[];

    for (int i = 0; i < games.length; i++) {
      if (areTooSimilar(targetGame, games[i], threshold: threshold)) {
        similarIndices.add(i);
      }
    }

    return similarIndices;
  }

  /// Retorna a matriz de similaridade entre todos os jogos
  List<List<double>> getSimilarityMatrix(List<Game> games) {
    final matrix = <List<double>>[];

    for (int i = 0; i < games.length; i++) {
      final row = <double>[];
      for (int j = 0; j < games.length; j++) {
        if (i == j) {
          row.add(1.0); // Jogo é idêntico a si mesmo
        } else {
          row.add(calculateSimilarity(games[i], games[j]));
        }
      }
      matrix.add(row);
    }

    return matrix;
  }

  /// Retorna estatísticas de diversidade
  Map<String, dynamic> getDiversityStats(List<Game> games) {
    if (games.length < 2) {
      return {
        'score': 100,
        'avgSimilarity': 0.0,
        'minSimilarity': 0.0,
        'maxSimilarity': 0.0,
        'mostSimilarPair': null,
      };
    }

    double totalSimilarity = 0.0;
    double minSimilarity = 1.0;
    double maxSimilarity = 0.0;
    int? mostSimilarI, mostSimilarJ;
    int comparisons = 0;

    for (int i = 0; i < games.length; i++) {
      for (int j = i + 1; j < games.length; j++) {
        final similarity = calculateSimilarity(games[i], games[j]);
        totalSimilarity += similarity;
        comparisons++;

        if (similarity < minSimilarity) {
          minSimilarity = similarity;
        }
        if (similarity > maxSimilarity) {
          maxSimilarity = similarity;
          mostSimilarI = i;
          mostSimilarJ = j;
        }
      }
    }

    final avgSimilarity = totalSimilarity / comparisons;
    final score = (100 * (1.0 - avgSimilarity)).round();

    return {
      'score': score,
      'avgSimilarity': avgSimilarity,
      'minSimilarity': minSimilarity,
      'maxSimilarity': maxSimilarity,
      'mostSimilarPair': mostSimilarI != null && mostSimilarJ != null
          ? [mostSimilarI, mostSimilarJ]
          : null,
    };
  }
}
