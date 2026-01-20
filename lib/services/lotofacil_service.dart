import 'dart:math';
import '../models/game.dart';
import '../models/generation_strategy.dart';
import '../services/pattern_analyzer.dart';
import 'statistics_service.dart';

class LotofacilService {
  final StatisticsService _statisticsService;
  final Random _random;

  static const Set<int> _primes = {2, 3, 5, 7, 11, 13, 17, 19, 23};
  static const Set<int> _fibonacci = {1, 2, 3, 5, 8, 13, 21};

  static const Set<int> _lowNumbers = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12};
  static const Set<int> _highNumbers = {
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25
  };
  static const Set<int> _decade1 = {1, 2, 3, 4, 5, 6, 7, 8, 9};
  static const Set<int> _decade2 = {10, 11, 12, 13, 14, 15, 16, 17, 18, 19};
  static const Set<int> _decade3 = {20, 21, 22, 23, 24, 25};

  LotofacilService({
    StatisticsService? statisticsService,
    Random? random,
  })  : _statisticsService = statisticsService ?? StatisticsService(),
        _random = random ?? Random();

  static (int min, int max) calculateSumRange(int quantity) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }
    final min = quantity * 12;
    final max = quantity * 16;
    return (min, max);
  }

  Game generateGame(int quantity,
      {Set<int>? fixedNumbers,
      Set<int>? excludedNumbers,
      bool smartBalance = true,
      GenerationStrategy strategy = GenerationStrategy.balanced,
      bool? allowLowNumbers,
      bool? allowHighNumbers,
      bool? allowDecade1,
      bool? allowDecade2,
      bool? allowDecade3,
      int? maxGap,
      List<Pattern>? preferredPatterns}) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }

    _validateGenerationFeasibility(
      quantity,
      fixedNumbers ?? {},
      excludedNumbers ?? {},
      allowLowNumbers: allowLowNumbers,
      allowHighNumbers: allowHighNumbers,
      allowDecade1: allowDecade1,
      allowDecade2: allowDecade2,
      allowDecade3: allowDecade3,
      maxGap: maxGap,
    );

    int maxAttempts = smartBalance ? 500 : 1;
    Game? bestGame;

    for (int i = 0; i < maxAttempts; i++) {
      final game = _generateSingleCandidate(
          quantity, fixedNumbers ?? {}, excludedNumbers ?? {},
          strategy: strategy,
          allowLowNumbers: allowLowNumbers,
          allowHighNumbers: allowHighNumbers,
          allowDecade1: allowDecade1,
          allowDecade2: allowDecade2,
          allowDecade3: allowDecade3,
          preferredPatterns: preferredPatterns,
          maxGap: maxGap);

      if (!smartBalance) {
        if (maxGap != null && !_validateMaxGap(game, maxGap)) {
          continue;
        }
        return game;
      }

      if (_isBalanced(game, quantity, maxGap: maxGap)) {
        return game;
      }
      bestGame = game;
    }

    if (maxGap != null &&
        bestGame != null &&
        !_validateMaxGap(bestGame, maxGap)) {
      throw ArgumentError(
          'Não foi possível gerar um jogo com gap máximo de $maxGap. '
          'Ajuste os filtros ou aumente o gap máximo.');
    }

    return bestGame!;
  }

  bool _isBalanced(Game game, int quantity, {int? maxGap}) {
    int oddCount = game.numbers.where((n) => n.isOdd).length;
    int evenCount = game.numbers.length - oddCount;
    int diff = (oddCount - evenCount).abs();

    if (diff > 3) return false;

    final (minSum, maxSum) = calculateSumRange(quantity);
    int sum = game.numbers.reduce((a, b) => a + b);
    if (sum < minSum || sum > maxSum) return false;

    final latest = _statisticsService.latestResult;
    if (latest != null) {
      final repeating =
          game.numbers.where((n) => latest.drawnNumbers.contains(n)).length;
      if (repeating < 8 || repeating > 10) return false;
    }

    final primeCount = game.numbers.where((n) => _primes.contains(n)).length;
    if (primeCount < 4 || primeCount > 7) return false;

    final fibCount = game.numbers.where((n) => _fibonacci.contains(n)).length;
    if (fibCount < 3 || fibCount > 6) return false;

    if (_hasLongSequence(game.numbers, 5)) return false;

    if (maxGap != null && !_validateMaxGap(game, maxGap)) {
      return false;
    }

    return true;
  }

  bool _validateMaxGap(Game game, int maxGap) {
    final sorted = List<int>.from(game.numbers)..sort();
    for (int i = 0; i < sorted.length - 1; i++) {
      final gap = sorted[i + 1] - sorted[i];
      if (gap > maxGap) return false;
    }
    return true;
  }

  bool _hasLongSequence(List<int> numbers, int limit) {
    int currentSeq = 1;
    for (int i = 0; i < numbers.length - 1; i++) {
      if (numbers[i] + 1 == numbers[i + 1]) {
        currentSeq++;
        if (currentSeq > limit) return true;
      } else {
        currentSeq = 1;
      }
    }
    return false;
  }

  void _validateGenerationFeasibility(
    int quantity,
    Set<int> fixed,
    Set<int> excluded, {
    bool? allowLowNumbers,
    bool? allowHighNumbers,
    bool? allowDecade1,
    bool? allowDecade2,
    bool? allowDecade3,
    int? maxGap,
  }) {
    final rangeExcluded = <int>{};
    if (allowLowNumbers == false) {
      rangeExcluded.addAll(_lowNumbers);
    }
    if (allowHighNumbers == false) {
      rangeExcluded.addAll(_highNumbers);
    }
    if (allowDecade1 == false) {
      rangeExcluded.addAll(_decade1);
    }
    if (allowDecade2 == false) {
      rangeExcluded.addAll(_decade2);
    }
    if (allowDecade3 == false) {
      rangeExcluded.addAll(_decade3);
    }

    final allExcluded = excluded.union(rangeExcluded);
    final availableCount = 25 - allExcluded.length;
    final remainingNeeded = quantity - fixed.length;

    if (availableCount < quantity) {
      throw ArgumentError('Não há números suficientes disponíveis. '
          'Disponíveis: $availableCount | Necessários: $quantity. '
          'Reduza números excluídos ou ajuste os filtros.');
    }

    if (remainingNeeded > 0 &&
        availableCount - fixed.length < remainingNeeded) {
      throw ArgumentError('Não há números suficientes além dos fixos. '
          'Disponíveis: ${availableCount - fixed.length}, Necessários: $remainingNeeded. '
          'Reduza números fixos ou excluídos.');
    }

    if (maxGap != null && fixed.isNotEmpty) {
      final sortedFixed = List<int>.from(fixed)..sort();
      for (int i = 0; i < sortedFixed.length - 1; i++) {
        final gap = sortedFixed[i + 1] - sortedFixed[i];
        if (gap > maxGap) {
          throw ArgumentError(
              'Os números fixos excedem o gap máximo de $maxGap. '
              'Ajuste os números fixos ou aumente o gap máximo.');
        }
      }
    }
  }

  Game _generateSingleCandidate(
    int quantity,
    Set<int> fixed,
    Set<int> excluded, {
    GenerationStrategy strategy = GenerationStrategy.balanced,
    bool? allowLowNumbers,
    bool? allowHighNumbers,
    bool? allowDecade1,
    bool? allowDecade2,
    bool? allowDecade3,
    List<Pattern>? preferredPatterns,
    int? maxGap,
  }) {
    if (fixed.intersection(excluded).isNotEmpty) {
      throw ArgumentError('Números fixos e excluídos não podem ser os mesmos');
    }

    if (fixed.length > quantity) {
      throw ArgumentError(
          'Quantidade de números fixos excede o tamanho do jogo');
    }

    final rangeExcluded = <int>{};
    if (allowLowNumbers == false) {
      rangeExcluded.addAll(_lowNumbers);
    }
    if (allowHighNumbers == false) {
      rangeExcluded.addAll(_highNumbers);
    }
    if (allowDecade1 == false) {
      rangeExcluded.addAll(_decade1);
    }
    if (allowDecade2 == false) {
      rangeExcluded.addAll(_decade2);
    }
    if (allowDecade3 == false) {
      rangeExcluded.addAll(_decade3);
    }

    final allExcluded = excluded.union(rangeExcluded);
    final availableCount = 25 - allExcluded.length;
    final remainingNeeded = quantity - fixed.length;

    if (availableCount < quantity) {
      throw ArgumentError('Não há números suficientes disponíveis. '
          'Disponíveis: $availableCount, Necessários: $quantity. '
          'Reduza números excluídos ou ajuste os filtros.');
    }

    if (remainingNeeded > 0) {
      final availableAfterFixed = availableCount - fixed.length;
      if (availableAfterFixed < remainingNeeded) {
        throw ArgumentError('Não há números suficientes além dos fixos. '
            'Disponíveis: $availableAfterFixed, Necessários: $remainingNeeded. '
            'Reduza números fixos ou excluídos.');
      }
    }

    final selectedNumbers = Set<int>.from(fixed);
    final frequencyMap = _statisticsService.getAllStatistics();

    if (preferredPatterns != null && preferredPatterns.isNotEmpty) {
      final pattern =
          preferredPatterns[_random.nextInt(preferredPatterns.length)];
      final patternNumbers = pattern.numbers.toSet();

      for (final num in patternNumbers) {
        if (!allExcluded.contains(num) &&
            selectedNumbers.length < quantity &&
            !selectedNumbers.contains(num)) {
          selectedNumbers.add(num);
        }
      }
    }

    final availableNumbers = List.generate(25, (index) => index + 1)
        .where((n) => !selectedNumbers.contains(n) && !allExcluded.contains(n))
        .toList();

    if (selectedNumbers.length == quantity) {
      final numbersList = selectedNumbers.toList();
      numbersList.sort();
      return Game(numbers: numbersList);
    }

    final totalFrequency =
        availableNumbers.fold(0.0, (sum, n) => sum + (frequencyMap[n] ?? 0));

    while (selectedNumbers.length < quantity) {
      if (availableNumbers.isEmpty) break;

      List<int> validNumbers = availableNumbers;
      if (maxGap != null && selectedNumbers.isNotEmpty) {
        final sortedSelected = List<int>.from(selectedNumbers)..sort();
        final preferredNumbers = <int>[];

        for (final number in availableNumbers) {
          int insertIndex = 0;
          for (int i = 0; i < sortedSelected.length; i++) {
            if (number > sortedSelected[i]) {
              insertIndex = i + 1;
            } else {
              break;
            }
          }

          bool fitsGap = true;
          if (insertIndex > 0) {
            final gapBefore = number - sortedSelected[insertIndex - 1];
            if (gapBefore > maxGap) {
              fitsGap = false;
            }
          }

          if (insertIndex < sortedSelected.length) {
            final gapAfter = sortedSelected[insertIndex] - number;
            if (gapAfter > maxGap) {
              fitsGap = false;
            }
          }

          if (fitsGap) {
            preferredNumbers.add(number);
          }
        }

        validNumbers =
            preferredNumbers.isNotEmpty ? preferredNumbers : availableNumbers;
      }

      if (validNumbers.isEmpty) {
        if (availableNumbers.isEmpty) {
          throw ArgumentError(
              'Não há números disponíveis para completar o jogo. '
              'Reduza números fixos ou excluídos.');
        }
        validNumbers = availableNumbers;
      }

      final weights = validNumbers.map((number) {
        final frequency = frequencyMap[number] ?? 1;
        double baseWeight =
            totalFrequency > 0 ? (frequency / totalFrequency) * 100 + 1 : 1.0;

        double multiplier = _getStrategyMultiplier(
            strategy, number, frequencyMap, totalFrequency);

        if (maxGap != null && selectedNumbers.isNotEmpty) {
          final sortedSelected = List<int>.from(selectedNumbers)..sort();
          double gapMultiplier = 1.0;
          int insertIndex = 0;
          for (int i = 0; i < sortedSelected.length; i++) {
            if (number > sortedSelected[i]) {
              insertIndex = i + 1;
            } else {
              break;
            }
          }

          if (insertIndex > 0) {
            final gapBefore = number - sortedSelected[insertIndex - 1];
            gapMultiplier = 1.0 + (maxGap - gapBefore) / maxGap * 0.5;
          }

          if (insertIndex < sortedSelected.length) {
            final gapAfter = sortedSelected[insertIndex] - number;
            gapMultiplier =
                (gapMultiplier + 1.0 + (maxGap - gapAfter) / maxGap * 0.5) / 2;
          }

          multiplier *= gapMultiplier;
        }

        return baseWeight * multiplier;
      }).toList();

      final selectedNumber = _weightedRandomSelect(validNumbers, weights);
      selectedNumbers.add(selectedNumber);
      final indexToRemove = availableNumbers.indexOf(selectedNumber);
      if (indexToRemove != -1) {
        availableNumbers.removeAt(indexToRemove);
      }
    }

    final numbersList = selectedNumbers.toList();
    numbersList.sort();

    return Game(numbers: numbersList);
  }

  double _getStrategyMultiplier(GenerationStrategy strategy, int number,
      Map<int, int> frequencyMap, double totalFrequency) {
    final frequency = frequencyMap[number] ?? 1;
    final avgFrequency = totalFrequency / 25;

    switch (strategy) {
      case GenerationStrategy.conservative:
        return frequency > avgFrequency ? 2.0 : 0.5;

      case GenerationStrategy.balanced:
        return 1.0;

      case GenerationStrategy.aggressive:
        return frequency < avgFrequency ? 2.0 : 0.5;

      case GenerationStrategy.coverage:
        return 1.0;

      case GenerationStrategy.mlBased:
        final mlProbs = _statisticsService.mlPredictor.getAllProbabilities();
        if (mlProbs.isNotEmpty && mlProbs.containsKey(number)) {
          final mlProb = mlProbs[number] ?? 0.0;
          return mlProb * 25.0;
        }
        return 1.0;
    }
  }

  int _weightedRandomSelect(List<int> numbers, List<double> weights) {
    if (numbers.isEmpty)
      throw StateError('Nenhum número disponível para seleção');

    final totalWeight = weights.fold(0.0, (sum, weight) => sum + weight);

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

  List<Game> generateMultipleGames(int quantity, int numberOfGames,
      {Set<int>? fixedNumbers,
      Set<int>? excludedNumbers,
      bool smartBalance = true,
      GenerationStrategy strategy = GenerationStrategy.balanced,
      bool? allowLowNumbers,
      bool? allowHighNumbers,
      bool? allowDecade1,
      bool? allowDecade2,
      bool? allowDecade3,
      int? maxGap,
      List<Pattern>? preferredPatterns}) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }

    final games = <Game>[];
    for (int i = 0; i < numberOfGames; i++) {
      games.add(generateGame(
        quantity,
        fixedNumbers: fixedNumbers,
        excludedNumbers: excludedNumbers,
        smartBalance: smartBalance,
        strategy: strategy,
        allowLowNumbers: allowLowNumbers,
        allowHighNumbers: allowHighNumbers,
        allowDecade1: allowDecade1,
        allowDecade2: allowDecade2,
        allowDecade3: allowDecade3,
        maxGap: maxGap,
        preferredPatterns: preferredPatterns,
      ));
    }

    return games;
  }
}
