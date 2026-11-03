import 'dart:math';
import '../models/balance_criteria.dart';
import '../models/game.dart';
import '../models/generation_strategy.dart';
import '../services/pattern_analyzer.dart';
import 'game_quality_analyzer.dart';
import 'genetic_algorithm.dart';
import 'statistics_service.dart';

class LotofacilService {
  final StatisticsService _statisticsService;
  final Random _random;
  late final GeneticAlgorithm _geneticAlgorithm;
  final BalanceCriteria _balanceCriteria;
  late final GameQualityAnalyzer _qualityAnalyzer;

  GameQualityAnalyzer get qualityAnalyzer => _qualityAnalyzer;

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
    GeneticAlgorithm? geneticAlgorithm,
    BalanceCriteria? balanceCriteria,
    GameQualityAnalyzer? qualityAnalyzer,
  })  : _statisticsService = statisticsService ?? StatisticsService(),
        _random = random ?? Random(),
        _balanceCriteria = balanceCriteria ?? const BalanceCriteria() {
    _qualityAnalyzer = qualityAnalyzer ??
        GameQualityAnalyzer(statisticsService: _statisticsService);
    _geneticAlgorithm = geneticAlgorithm ??
        GeneticAlgorithm(random: random, qualityAnalyzer: _qualityAnalyzer);
  }

  /// Sum range for a balanced game. Derived from a 1973-contest historical
  /// sample (see `lib/models/balance_criteria.dart`): for 15-number draws,
  /// p5=166, p95=225 ⇒ ~11..15 per number. Scaling linearly to other
  /// quantities is an approximation since Caixa only draws 15.
  static (int min, int max) calculateSumRange(int quantity) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }
    final min = quantity * 11;
    final max = quantity * 15;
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
      List<Pattern>? preferredPatterns,
      List<Game>? previousGames}) {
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

    final coverageUsage = strategy == GenerationStrategy.coverage
        ? _buildCoverageUsage(previousGames)
        : null;

    if (strategy == GenerationStrategy.genetic) {
      final evolved = _generateGeneticGame(
        quantity,
        fixedNumbers ?? {},
        excludedNumbers ?? {},
        allowLowNumbers: allowLowNumbers,
        allowHighNumbers: allowHighNumbers,
        allowDecade1: allowDecade1,
        allowDecade2: allowDecade2,
        allowDecade3: allowDecade3,
        maxGap: maxGap,
        preferredPatterns: preferredPatterns,
        smartBalance: smartBalance,
      );
      if (evolved != null) return evolved;
      // Fall through to balanced generation if evolution produced no game
      // that still satisfies the filters.
      strategy = GenerationStrategy.balanced;
    }

    // Constraint-satisfaction fast path: try several attempts that propagate
    // the balance criteria during selection, then return the *highest-quality*
    // balanced candidate seen (not just the first). This trades a few extra
    // attempts for a measurably better game when multiple constraint
    // solutions exist.
    if (smartBalance) {
      Game? bestQuality;
      var bestScore = -1;
      var validSeen = 0;
      const validTarget = 5; // stop once we've seen this many balanced
      const maxAttempts = 20;
      for (var i = 0; i < maxAttempts; i++) {
        final candidate = _buildConstrainedCandidate(
          quantity,
          fixedNumbers ?? {},
          excludedNumbers ?? {},
          strategy: strategy,
          allowLowNumbers: allowLowNumbers,
          allowHighNumbers: allowHighNumbers,
          allowDecade1: allowDecade1,
          allowDecade2: allowDecade2,
          allowDecade3: allowDecade3,
          preferredPatterns: preferredPatterns,
          maxGap: maxGap,
          coverageUsage: coverageUsage,
        );
        if (candidate == null) continue;
        if (!_isBalanced(candidate, quantity, maxGap: maxGap)) continue;
        validSeen++;
        final score = _qualityAnalyzer.calculateQualityScore(candidate);
        if (score > bestScore) {
          bestScore = score;
          bestQuality = candidate;
        }
        if (validSeen >= validTarget) break;
      }
      if (bestQuality != null) return bestQuality;
    }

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
          maxGap: maxGap,
          coverageUsage: coverageUsage);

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

    return bestGame!.copyWith(meetsBalanceCriteria: false);
  }

  /// Builds a usage histogram for the coverage strategy: how often each
  /// number 1..25 appears across previously generated games.
  Map<int, int> _buildCoverageUsage(List<Game>? previousGames) {
    final usage = <int, int>{for (var i = 1; i <= 25; i++) i: 0};
    if (previousGames == null) return usage;
    for (final game in previousGames) {
      for (final n in game.numbers) {
        if (n >= 1 && n <= 25) usage[n] = usage[n]! + 1;
      }
    }
    return usage;
  }

  /// Seeds an initial population with balanced candidates (so user filters
  /// are honored), evolves it, then picks the best result that still
  /// satisfies the original filters. Returns null if evolution couldn't
  /// produce a valid game — caller falls back to balanced generation.
  Game? _generateGeneticGame(
    int quantity,
    Set<int> fixed,
    Set<int> excluded, {
    bool? allowLowNumbers,
    bool? allowHighNumbers,
    bool? allowDecade1,
    bool? allowDecade2,
    bool? allowDecade3,
    int? maxGap,
    List<Pattern>? preferredPatterns,
    bool smartBalance = true,
  }) {
    const populationSize = 20;
    final initial = <Game>[];
    for (var i = 0; i < populationSize; i++) {
      initial.add(_generateSingleCandidate(
        quantity,
        fixed,
        excluded,
        strategy: GenerationStrategy.balanced,
        allowLowNumbers: allowLowNumbers,
        allowHighNumbers: allowHighNumbers,
        allowDecade1: allowDecade1,
        allowDecade2: allowDecade2,
        allowDecade3: allowDecade3,
        maxGap: maxGap,
        preferredPatterns: preferredPatterns,
      ));
    }

    final evolved = _geneticAlgorithm.evolve(
      initialPopulation: initial,
      targetSize: populationSize,
    );

    bool respectsFilters(Game g) {
      if (g.numbers.length != quantity) return false;
      if (!fixed.every(g.numbers.contains)) return false;
      if (g.numbers.any(excluded.contains)) return false;
      if (allowLowNumbers == false && g.numbers.any(_lowNumbers.contains)) {
        return false;
      }
      if (allowHighNumbers == false && g.numbers.any(_highNumbers.contains)) {
        return false;
      }
      if (allowDecade1 == false && g.numbers.any(_decade1.contains)) return false;
      if (allowDecade2 == false && g.numbers.any(_decade2.contains)) return false;
      if (allowDecade3 == false && g.numbers.any(_decade3.contains)) return false;
      if (maxGap != null && !_validateMaxGap(g, maxGap)) return false;
      return true;
    }

    final valid = evolved.where(respectsFilters).toList();
    if (valid.isEmpty) return null;

    if (smartBalance) {
      for (final g in valid) {
        if (_isBalanced(g, quantity, maxGap: maxGap)) return g;
      }
      // Evolution found something that satisfies filters but not balance.
      return valid.first.copyWith(meetsBalanceCriteria: false);
    }
    return valid.first;
  }

  bool _isBalanced(Game game, int quantity, {int? maxGap}) {
    final c = _balanceCriteria;
    int oddCount = game.numbers.where((n) => n.isOdd).length;
    int evenCount = game.numbers.length - oddCount;
    int diff = (oddCount - evenCount).abs();

    if (diff > c.maxOddEvenDiff) return false;

    final (minSum, maxSum) = calculateSumRange(quantity);
    int sum = game.numbers.reduce((a, b) => a + b);
    if (sum < minSum || sum > maxSum) return false;

    final latest = _statisticsService.latestResult;
    if (latest != null) {
      final repeating =
          game.numbers.where((n) => latest.drawnNumbers.contains(n)).length;
      if (repeating < c.minRepeatingFromLatest ||
          repeating > c.maxRepeatingFromLatest) {
        return false;
      }
    }

    final primeCount = game.numbers.where((n) => _primes.contains(n)).length;
    if (primeCount < c.minPrimeCount || primeCount > c.maxPrimeCount) {
      return false;
    }

    final fibCount = game.numbers.where((n) => _fibonacci.contains(n)).length;
    if (fibCount < c.minFibonacciCount || fibCount > c.maxFibonacciCount) {
      return false;
    }

    if (_hasLongSequence(game.numbers, c.maxConsecutiveRun)) return false;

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

  /// Builds a candidate one number at a time and rejects any pick that
  /// would make any [BalanceCriteria] window unreachable in the remaining
  /// slots. Returns null when no valid pick exists at some step — the
  /// caller can retry (different RNG path) or fall back to brute force.
  ///
  /// This is the constraint-satisfaction replacement for the old
  /// "spray random picks and hope" strategy. It does not enforce the
  /// consecutive-run cap until the end (picks arrive out of order), but
  /// every other criterion is propagated as a feasibility bound.
  Game? _buildConstrainedCandidate(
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
    Map<int, int>? coverageUsage,
  }) {
    if (fixed.intersection(excluded).isNotEmpty) return null;
    if (fixed.length > quantity) return null;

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

    final selected = Set<int>.from(fixed);
    if (preferredPatterns != null && preferredPatterns.isNotEmpty) {
      final pattern = preferredPatterns[_random.nextInt(preferredPatterns.length)];
      for (final n in pattern.numbers) {
        if (selected.length >= quantity) break;
        if (!allExcluded.contains(n) && !selected.contains(n)) {
          selected.add(n);
        }
      }
    }

    final available = List<int>.generate(25, (i) => i + 1)
        .where((n) => !selected.contains(n) && !allExcluded.contains(n))
        .toList();

    final frequencyMap = _statisticsService.getAllStatistics();
    final totalFrequency =
        available.fold(0.0, (s, n) => s + (frequencyMap[n] ?? 0));

    while (selected.length < quantity) {
      if (available.isEmpty) return null;

      // Order candidates by weight (desc) so strategy bias still influences
      // which feasible number wins. We try in weighted order and take the
      // first one that keeps the partial game feasible.
      final ranked = List<int>.from(available);
      final weights = <int, double>{};
      for (final n in ranked) {
        final freq = frequencyMap[n] ?? 1;
        double base = totalFrequency > 0
            ? (freq / totalFrequency) * 100 + 1
            : 1.0;
        double mult = _getStrategyMultiplier(
            strategy, n, frequencyMap, totalFrequency,
            coverageUsage: coverageUsage);
        weights[n] = base * mult;
      }

      // Weighted-random pick over the entire remaining pool, but verify
      // feasibility; if infeasible, drop and re-pick from what's left.
      final pool = List<int>.from(ranked);
      final poolWeights = pool.map((n) => weights[n]!).toList();
      int? chosen;
      while (pool.isNotEmpty) {
        final pick = _weightedRandomSelect(pool, poolWeights);
        // Tentatively place 'pick', test feasibility for the remaining set.
        final tentative = Set<int>.from(selected)..add(pick);
        final remaining = available.where((n) => n != pick).toList();
        if (_remainingIsFeasible(
            tentative, remaining, quantity, maxGap)) {
          chosen = pick;
          break;
        }
        final idx = pool.indexOf(pick);
        pool.removeAt(idx);
        poolWeights.removeAt(idx);
      }

      if (chosen == null) return null;
      selected.add(chosen);
      available.remove(chosen);
    }

    final numbers = selected.toList()..sort();
    if (_hasLongSequence(numbers, _balanceCriteria.maxConsecutiveRun)) {
      return null;
    }
    return Game(numbers: numbers);
  }

  /// Feasibility check for a partial pick. Returns false iff at least one
  /// criterion window cannot be satisfied given the slots remaining and the
  /// pool of numbers still available.
  bool _remainingIsFeasible(
    Set<int> selected,
    List<int> remaining,
    int quantity,
    int? maxGap,
  ) {
    final c = _balanceCriteria;
    final slotsLeft = quantity - selected.length;
    if (slotsLeft < 0) return false;
    if (remaining.length < slotsLeft) return false;
    if (slotsLeft == 0) return true;

    // Sum window: range of additional sum we can still achieve.
    final sortedRem = List<int>.from(remaining)..sort();
    int minAdd = 0;
    int maxAdd = 0;
    for (var i = 0; i < slotsLeft; i++) {
      minAdd += sortedRem[i];
      maxAdd += sortedRem[sortedRem.length - 1 - i];
    }
    final currentSum = selected.fold(0, (s, n) => s + n);
    final (minSum, maxSum) = calculateSumRange(quantity);
    if (currentSum + maxAdd < minSum) return false;
    if (currentSum + minAdd > maxSum) return false;

    // Odd/even reachability.
    final oddCurrent = selected.where((n) => n.isOdd).length;
    final remOdd = remaining.where((n) => n.isOdd).length;
    final remEven = remaining.length - remOdd;
    final minOddFinal =
        oddCurrent + (slotsLeft - remEven).clamp(0, slotsLeft);
    final maxOddFinal = oddCurrent + remOdd.clamp(0, slotsLeft);
    // |2*odd - quantity| must be <= maxOddEvenDiff
    final oddLow = ((quantity - c.maxOddEvenDiff) / 2).ceil();
    final oddHigh = ((quantity + c.maxOddEvenDiff) / 2).floor();
    if (maxOddFinal < oddLow || minOddFinal > oddHigh) return false;

    bool windowReachable(Set<int> pool, int minWant, int maxWant) {
      final cur = selected.where(pool.contains).length;
      final rem = remaining.where(pool.contains).length;
      final remOther = remaining.length - rem;
      final minFinal = cur + (slotsLeft - remOther).clamp(0, slotsLeft);
      final maxFinal = cur + rem.clamp(0, slotsLeft);
      return !(maxFinal < minWant || minFinal > maxWant);
    }

    if (!windowReachable(_primes, c.minPrimeCount, c.maxPrimeCount)) {
      return false;
    }
    if (!windowReachable(
        _fibonacci, c.minFibonacciCount, c.maxFibonacciCount)) {
      return false;
    }

    final latest = _statisticsService.latestResult;
    if (latest != null) {
      final draw = latest.drawnNumbers.toSet();
      if (!windowReachable(
          draw, c.minRepeatingFromLatest, c.maxRepeatingFromLatest)) {
        return false;
      }
    }

    if (maxGap != null) {
      final sortedSel = (List<int>.from(selected))..sort();
      for (var i = 0; i < sortedSel.length - 1; i++) {
        if (sortedSel[i + 1] - sortedSel[i] > maxGap) return false;
      }
    }

    return true;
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
    Map<int, int>? coverageUsage,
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
            strategy, number, frequencyMap, totalFrequency,
            coverageUsage: coverageUsage);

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
      Map<int, int> frequencyMap, double totalFrequency,
      {Map<int, int>? coverageUsage}) {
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
        // Penalize numbers used heavily across previously generated games.
        // With no history, behaves like balanced. Multiplier sits in (0, 1]
        // and never zeros a number out, so any candidate can still appear.
        if (coverageUsage == null) return 1.0;
        final usage = coverageUsage[number] ?? 0;
        return 1.0 / (1.0 + usage * 0.5);

      case GenerationStrategy.mlBased:
        final mlProbs = _statisticsService.mlPredictor.getAllProbabilities();
        if (mlProbs.isNotEmpty && mlProbs.containsKey(number)) {
          final mlProb = mlProbs[number] ?? 0.0;
          return mlProb * 25.0;
        }
        return 1.0;

      case GenerationStrategy.genetic:
        // Genetic is handled in _generateGeneticGame before the per-number
        // weighting loop is reached. Treat as balanced if it ever lands here.
        return 1.0;
    }
  }

  int _weightedRandomSelect(List<int> numbers, List<double> weights) {
    if (numbers.isEmpty) {
      throw StateError('Nenhum número disponível para seleção');
    }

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
      List<Pattern>? preferredPatterns,
      List<Game>? previousGames}) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }

    final games = <Game>[];
    // For Coverage, feed each new game's usage histogram back in so the next
    // pick is biased away from numbers already chosen in this batch.
    final accumulated = <Game>[...?previousGames];
    for (int i = 0; i < numberOfGames; i++) {
      final game = generateGame(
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
        previousGames: accumulated,
      );
      games.add(game);
      accumulated.add(game);
    }

    return games;
  }
}
