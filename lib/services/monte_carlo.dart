import 'dart:math';
import '../models/game.dart';
import '../models/lottery_result.dart';

/// Resultado de uma simulação Monte Carlo
class MonteCarloResult {
  final Map<int, int> winDistribution; // pontos -> quantidade de vitórias
  final double expectedValue;
  final double winProbability;
  final Map<int, double> probabilityDistribution;
  final int totalSimulations;

  MonteCarloResult({
    required this.winDistribution,
    required this.expectedValue,
    required this.winProbability,
    required this.probabilityDistribution,
    required this.totalSimulations,
  });
}

/// Serviço para simulação Monte Carlo
class MonteCarloSimulator {
  final Random _random;

  MonteCarloSimulator({Random? random}) : _random = random ?? Random();

  /// Simula múltiplos sorteios e analisa probabilidades
  MonteCarloResult simulate({
    required Game game,
    required List<LotteryResult> historicalResults,
    int simulations = 10000,
  }) {
    if (historicalResults.isEmpty) {
      throw ArgumentError('É necessário ter resultados históricos para simulação');
    }

    final winDistribution = <int, int>{};
    int totalWins = 0;
    double totalPoints = 0.0;

    // Analisa padrões dos resultados históricos
    final numberFrequencies = _analyzeHistoricalFrequencies(historicalResults);

    for (int i = 0; i < simulations; i++) {
      // Gera um sorteio simulado baseado em probabilidades históricas
      final simulatedDraw = _generateSimulatedDraw(numberFrequencies);
      
      // Verifica quantos pontos o jogo fez
      final matches = game.numbers
          .where((n) => simulatedDraw.contains(n))
          .length;
      
      winDistribution[matches] = (winDistribution[matches] ?? 0) + 1;
      
      if (matches >= 11) {
        totalWins++;
      }
      
      totalPoints += matches;
    }

    // Calcula distribuição de probabilidades
    final probabilityDistribution = <int, double>{};
    for (int points = 0; points <= 20; points++) {
      final count = winDistribution[points] ?? 0;
      probabilityDistribution[points] = count / simulations;
    }

    // Calcula valores esperados
    final expectedValue = totalPoints / simulations;
    final winProbability = totalWins / simulations;

    return MonteCarloResult(
      winDistribution: winDistribution,
      expectedValue: expectedValue,
      winProbability: winProbability,
      probabilityDistribution: probabilityDistribution,
      totalSimulations: simulations,
    );
  }

  /// Analisa frequências históricas
  Map<int, double> _analyzeHistoricalFrequencies(
      List<LotteryResult> results) {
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

    // Converte para probabilidades
    final total = frequencies.values.fold(0, (a, b) => a + b);
    final probabilities = <int, double>{};
    
    if (total > 0) {
      for (int i = 1; i <= 25; i++) {
        probabilities[i] = (frequencies[i] ?? 0) / total;
      }
    } else {
      // Distribuição uniforme se não há dados
      for (int i = 1; i <= 25; i++) {
        probabilities[i] = 1.0 / 25;
      }
    }

    return probabilities;
  }

  /// Gera um sorteio simulado baseado em probabilidades
  Set<int> _generateSimulatedDraw(Map<int, double> probabilities) {
    final drawn = <int>{};
    
    // Seleciona 15 números baseado em probabilidades
    final available = List.generate(25, (i) => i + 1);
    final weights = available.map((n) => probabilities[n] ?? 0.0).toList();
    
    while (drawn.length < 15) {
      final selected = _weightedRandomSelect(available, weights);
      if (!drawn.contains(selected)) {
        drawn.add(selected);
        // Remove peso do número selecionado
        final index = available.indexOf(selected);
        if (index != -1) {
          weights[index] = 0.0;
        }
      }
    }
    
    return drawn;
  }

  /// Seleção aleatória ponderada
  int _weightedRandomSelect(List<int> numbers, List<double> weights) {
    final totalWeight = weights.fold(0.0, (a, b) => a + b);
    double randomValue = _random.nextDouble() * totalWeight;
    
    double cumulativeWeight = 0.0;
    for (int i = 0; i < numbers.length; i++) {
      cumulativeWeight += weights[i];
      if (randomValue <= cumulativeWeight) {
        return numbers[i];
      }
    }
    
    return numbers.last;
  }

  /// Calcula risco de um jogo (probabilidade de não ganhar)
  double calculateRisk(Game game, List<LotteryResult> historicalResults,
      {int simulations = 5000}) {
    final result = simulate(
      game: game,
      historicalResults: historicalResults,
      simulations: simulations,
    );
    
    return 1.0 - result.winProbability;
  }

  /// Compara múltiplos jogos e retorna o melhor baseado em simulação
  Game? findBestGame(
    List<Game> games,
    List<LotteryResult> historicalResults, {
    int simulations = 5000,
  }) {
    if (games.isEmpty) return null;

    Game? bestGame;
    double bestExpectedValue = -1.0;

    for (final game in games) {
      final result = simulate(
        game: game,
        historicalResults: historicalResults,
        simulations: simulations,
      );

      if (result.expectedValue > bestExpectedValue) {
        bestExpectedValue = result.expectedValue;
        bestGame = game;
      }
    }

    return bestGame;
  }
}
