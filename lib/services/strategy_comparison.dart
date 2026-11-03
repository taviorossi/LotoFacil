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

  /// Retorna a melhor estratégia baseada em critério específico
  GenerationStrategy? getBestStrategy(
    List<Game> games, {
    String criterion = 'winRate',
  }) {
    final performances = analyzeStrategies(games);
    
    if (performances.isEmpty) return null;

    StrategyPerformance? best;
    GenerationStrategy? bestStrategy;

    for (final entry in performances.entries) {
      final perf = entry.value;
      
      if (best == null) {
        best = perf;
        bestStrategy = entry.key;
        continue;
      }

      bool isBetter = false;
      switch (criterion) {
        case 'winRate':
          isBetter = perf.winRate > best.winRate;
          break;
        case 'averagePoints':
          isBetter = perf.averagePoints > best.averagePoints;
          break;
        case 'totalWins':
          isBetter = perf.winningGames > best.winningGames;
          break;
        default:
          isBetter = perf.winRate > best.winRate;
      }

      if (isBetter) {
        best = perf;
        bestStrategy = entry.key;
      }
    }

    return bestStrategy;
  }

  /// Compara duas estratégias específicas
  Map<String, dynamic> compareStrategies(
    List<Game> games,
    GenerationStrategy strategy1,
    GenerationStrategy strategy2,
  ) {
    final performances = analyzeStrategies(games);
    final perf1 = performances[strategy1];
    final perf2 = performances[strategy2];

    if (perf1 == null || perf2 == null) {
      return {
        'error': 'Uma ou ambas as estratégias não têm dados suficientes',
      };
    }

    return {
      'strategy1': {
        'name': strategy1.displayName,
        'winRate': perf1.winRate,
        'averagePoints': perf1.averagePoints,
        'winningGames': perf1.winningGames,
        'totalGames': perf1.totalGames,
      },
      'strategy2': {
        'name': strategy2.displayName,
        'winRate': perf2.winRate,
        'averagePoints': perf2.averagePoints,
        'winningGames': perf2.winningGames,
        'totalGames': perf2.totalGames,
      },
      'winner': perf1.winRate > perf2.winRate ? strategy1.displayName : strategy2.displayName,
      'difference': {
        'winRate': (perf1.winRate - perf2.winRate).abs(),
        'averagePoints': (perf1.averagePoints - perf2.averagePoints).abs(),
      },
    };
  }

  /// Retorna ranking de estratégias. Only strategies with checked games are
  /// ranked (nothing to compare otherwise). The default order is hits above
  /// chance, which doesn't favour strategies used with bigger games.
  List<MapEntry<GenerationStrategy, StrategyPerformance>> getStrategyRanking(
    List<Game> games, {
    String sortBy = 'edge',
  }) {
    final performances = analyzeStrategies(games);
    final entries = performances.entries
        .where((e) => e.value.checkedGames > 0)
        .toList();

    entries.sort((a, b) {
      final perfA = a.value;
      final perfB = b.value;

      switch (sortBy) {
        case 'winRate':
          return perfB.winRate.compareTo(perfA.winRate);
        case 'averagePoints':
          return perfB.averagePoints.compareTo(perfA.averagePoints);
        case 'totalWins':
          return perfB.winningGames.compareTo(perfA.winningGames);
        case 'totalGames':
          return perfB.totalGames.compareTo(perfA.totalGames);
        case 'edge':
          final byEdge = perfB.averageEdge.compareTo(perfA.averageEdge);
          return byEdge != 0 ? byEdge : perfB.winRate.compareTo(perfA.winRate);
        default:
          return perfB.winRate.compareTo(perfA.winRate);
      }
    });

    return entries;
  }
}
