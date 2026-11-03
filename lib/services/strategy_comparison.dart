import '../models/game.dart';
import '../models/generation_strategy.dart';

/// Estatísticas de performance de uma estratégia
class StrategyPerformance {
  final GenerationStrategy strategy;
  final int totalGames;
  final int checkedGames;
  final int winningGames;
  final double averagePoints;
  final double winRate;
  final Map<int, int> pointsDistribution;

  /// Average hits above chance per checked game. A random n-number game
  /// expects n·15/25 hits, so this compares 15- and 20-number games fairly.
  final double averageEdge;

  StrategyPerformance({
    required this.strategy,
    required this.totalGames,
    required this.checkedGames,
    required this.winningGames,
    required this.averagePoints,
    required this.winRate,
    required this.pointsDistribution,
    this.averageEdge = 0,
  });
}

/// Serviço para comparar performance de diferentes estratégias
class StrategyComparison {
  /// Analisa performance de todas as estratégias
  Map<GenerationStrategy, StrategyPerformance> analyzeStrategies(
    List<Game> games,
  ) {
    final strategyGames = <GenerationStrategy, List<Game>>{};

    for (final game in games) {
      final strategy = game.generationStrategy;
      if (strategy != null) {
        strategyGames.putIfAbsent(strategy, () => []).add(game);
      }
    }

    final performances = <GenerationStrategy, StrategyPerformance>{};

    for (final entry in strategyGames.entries) {
      performances[entry.key] = _calculateStrategyPerformance(
        entry.key,
        entry.value,
      );
    }

    return performances;
  }

  /// Calcula performance de uma estratégia específica
  StrategyPerformance _calculateStrategyPerformance(
    GenerationStrategy strategy,
    List<Game> games,
  ) {
    final totalGames = games.length;
    final checkedGames = games.where((g) => g.matchesCount != null).toList();
    final winningGames = checkedGames.where((g) => g.matchesCount! >= 11).length;

    double averagePoints = 0.0;
    double averageEdge = 0.0;
    final pointsDistribution = <int, int>{};

    if (checkedGames.isNotEmpty) {
      int totalPoints = 0;
      double totalEdge = 0;
      for (final game in checkedGames) {
        final points = game.matchesCount ?? 0;
        totalPoints += points;
        totalEdge += points - game.numbers.length * 15 / 25;
        pointsDistribution[points] = (pointsDistribution[points] ?? 0) + 1;
      }
      averagePoints = totalPoints / checkedGames.length;
      averageEdge = totalEdge / checkedGames.length;
    }

    final winRate = checkedGames.isEmpty
        ? 0.0
        : winningGames / checkedGames.length;

    return StrategyPerformance(
      strategy: strategy,
      totalGames: totalGames,
      checkedGames: checkedGames.length,
      winningGames: winningGames,
      averagePoints: averagePoints,
      winRate: winRate,
      pointsDistribution: pointsDistribution,
      averageEdge: averageEdge,
    );
  }

  /// Strategies with checked games, ranked by hits above chance (fair
  /// across 15–20 number games), then win rate. Takes the result of
  /// [analyzeStrategies] so callers analyze the games once.
  List<MapEntry<GenerationStrategy, StrategyPerformance>> rank(
    Map<GenerationStrategy, StrategyPerformance> performances,
  ) {
    return performances.entries.where((e) => e.value.checkedGames > 0).toList()
      ..sort((a, b) {
        final byEdge = b.value.averageEdge.compareTo(a.value.averageEdge);
        return byEdge != 0 ? byEdge : b.value.winRate.compareTo(a.value.winRate);
      });
  }
}
