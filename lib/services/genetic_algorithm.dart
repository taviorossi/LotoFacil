import 'dart:math';
import '../models/game.dart';
import '../services/game_quality_analyzer.dart';
import '../services/coverage_analyzer.dart';
import '../services/diversity_analyzer.dart';

/// Representa um indivíduo na população genética
class GeneticIndividual {
  final Game game;
  double fitness;

  GeneticIndividual({
    required this.game,
    required this.fitness,
  });
}

/// Serviço para otimização usando algoritmo genético
class GeneticAlgorithm {
  final Random _random;
  final GameQualityAnalyzer _qualityAnalyzer;
  final CoverageAnalyzer _coverageAnalyzer;
  final DiversityAnalyzer _diversityAnalyzer;

  GeneticAlgorithm({
    Random? random,
    GameQualityAnalyzer? qualityAnalyzer,
    CoverageAnalyzer? coverageAnalyzer,
    DiversityAnalyzer? diversityAnalyzer,
  })  : _random = random ?? Random(),
        _qualityAnalyzer = qualityAnalyzer ?? GameQualityAnalyzer(),
        _coverageAnalyzer = coverageAnalyzer ?? CoverageAnalyzer(),
        _diversityAnalyzer = diversityAnalyzer ?? DiversityAnalyzer();

  /// Evolui uma população de jogos por múltiplas gerações
  List<Game> evolve({
    required List<Game> initialPopulation,
    required int targetSize,
    int generations = 10,
    double mutationRate = 0.1,
    double crossoverRate = 0.7,
  }) {
    if (initialPopulation.isEmpty) return [];

    var population = initialPopulation
        .map((game) => GeneticIndividual(
              game: game,
              fitness: _calculateFitness(game, initialPopulation),
            ))
        .toList();

    for (int generation = 0; generation < generations; generation++) {
      // Avalia fitness
      for (var individual in population) {
        individual.fitness = _calculateFitness(individual.game, population.map((i) => i.game).toList());
      }

      // Ordena por fitness
      population.sort((a, b) => b.fitness.compareTo(a.fitness));

      // Seleciona os melhores
      final eliteCount = (population.length * 0.2).round();
      final elite = population.take(eliteCount).toList();

      // Gera nova população
      final newPopulation = <GeneticIndividual>[];
      newPopulation.addAll(elite);

      while (newPopulation.length < targetSize) {
        // Seleção (tournament selection)
        final parent1 = _tournamentSelection(population);
        final parent2 = _tournamentSelection(population);

        // Crossover
        GeneticIndividual child;
        if (_random.nextDouble() < crossoverRate) {
          child = _crossover(parent1, parent2);
        } else {
          child = _random.nextDouble() < 0.5 ? parent1 : parent2;
        }

        // Mutação
        if (_random.nextDouble() < mutationRate) {
          child = _mutate(child);
        }

        newPopulation.add(child);
      }

      population = newPopulation;
    }

    // Retorna os melhores jogos
    population.sort((a, b) => b.fitness.compareTo(a.fitness));
    return population.take(targetSize).map((i) => i.game).toList();
  }

  /// Calcula fitness de um jogo baseado em múltiplos critérios
  double _calculateFitness(Game game, List<Game> population) {
    double fitness = 0.0;

    // 1. Qualidade do jogo (0-100) -> peso 0.4
    final qualityScore = _qualityAnalyzer.calculateQualityScore(game);
    fitness += (qualityScore / 100.0) * 0.4;

    // 2. Diversidade em relação à população (0-1) -> peso 0.3
    if (population.length > 1) {
      double avgSimilarity = 0.0;
      int comparisons = 0;
      for (final other in population) {
        if (other != game) {
          avgSimilarity += _diversityAnalyzer.calculateSimilarity(game, other);
          comparisons++;
        }
      }
      if (comparisons > 0) {
        final diversity = 1.0 - (avgSimilarity / comparisons);
        fitness += diversity * 0.3;
      }
    } else {
      fitness += 0.3; // Se é o único jogo, dá score máximo de diversidade
    }

    // 3. Cobertura de números (0-1) -> peso 0.2
    final coverage = _coverageAnalyzer.analyzeCoverage([game]);
    final coverageScore = _coverageAnalyzer.calculateCoverageScore(coverage, 1);
    fitness += (coverageScore / 100.0) * 0.2;

    // 4. Balanceamento (0-1) -> peso 0.1
    final oddCount = game.numbers.where((n) => n.isOdd).length;
    final evenCount = game.numbers.length - oddCount;
    final balance = 1.0 - ((oddCount - evenCount).abs() / game.numbers.length);
    fitness += balance * 0.1;

    return fitness.clamp(0.0, 1.0);
  }

  /// Seleção por torneio
  GeneticIndividual _tournamentSelection(List<GeneticIndividual> population, {int tournamentSize = 3}) {
    final tournament = <GeneticIndividual>[];
    for (int i = 0; i < tournamentSize; i++) {
      tournament.add(population[_random.nextInt(population.length)]);
    }
    tournament.sort((a, b) => b.fitness.compareTo(a.fitness));
    return tournament.first;
  }

  /// Crossover entre dois pais
  GeneticIndividual _crossover(GeneticIndividual parent1, GeneticIndividual parent2) {
    final numbers1 = parent1.game.sortedNumbers.toSet();
    final numbers2 = parent2.game.sortedNumbers.toSet();
    
    // Crossover uniforme: pega números de ambos os pais
    final childNumbers = <int>{};
    
    // 50% chance de pegar de cada pai
    for (final num in numbers1.union(numbers2)) {
      if (_random.nextDouble() < 0.5 && numbers1.contains(num)) {
        childNumbers.add(num);
      } else if (numbers2.contains(num)) {
        childNumbers.add(num);
      }
    }
    
    // Garante que tem pelo menos 15 números
    while (childNumbers.length < 15) {
      final allNumbers = numbers1.union(numbers2);
      if (allNumbers.length <= childNumbers.length) break;
      final available = allNumbers.difference(childNumbers).toList();
      if (available.isEmpty) break;
      childNumbers.add(available[_random.nextInt(available.length)]);
    }
    
    // Limita a 20 números
    while (childNumbers.length > 20) {
      final list = childNumbers.toList()..sort();
      childNumbers.remove(list[_random.nextInt(list.length)]);
    }
    
    final sorted = childNumbers.toList()..sort();
    return GeneticIndividual(
      game: Game(numbers: sorted),
      fitness: 0.0, // Será recalculado
    );
  }

  /// Mutação de um indivíduo
  GeneticIndividual _mutate(GeneticIndividual individual) {
    final numbers = individual.game.sortedNumbers.toSet();
    
    // 30% chance de adicionar um número aleatório
    if (_random.nextDouble() < 0.3 && numbers.length < 20) {
      final available = List.generate(25, (i) => i + 1)
          .where((n) => !numbers.contains(n))
          .toList();
      if (available.isNotEmpty) {
        numbers.add(available[_random.nextInt(available.length)]);
      }
    }
    
    // 30% chance de remover um número
    if (_random.nextDouble() < 0.3 && numbers.length > 15) {
      final list = numbers.toList()..sort();
      numbers.remove(list[_random.nextInt(list.length)]);
    }
    
    // 40% chance de trocar um número
    if (_random.nextDouble() < 0.4) {
      final list = numbers.toList()..sort();
      if (list.isNotEmpty) {
        numbers.remove(list[_random.nextInt(list.length)]);
        final available = List.generate(25, (i) => i + 1)
            .where((n) => !numbers.contains(n))
            .toList();
        if (available.isNotEmpty) {
          numbers.add(available[_random.nextInt(available.length)]);
        }
      }
    }
    
    final sorted = numbers.toList()..sort();
    return GeneticIndividual(
      game: Game(numbers: sorted),
      fitness: 0.0, // Será recalculado
    );
  }
}
