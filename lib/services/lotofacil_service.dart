import 'dart:math';
import '../models/balance_criteria.dart';
import '../models/game.dart';
import '../models/generation_strategy.dart';
import 'game_quality_analyzer.dart';
import 'statistics_service.dart';

class LotofacilService {
  final StatisticsService _statisticsService;
  final Random _random;
  final BalanceCriteria _balanceCriteria;
  late final GameQualityAnalyzer _qualityAnalyzer;

  GameQualityAnalyzer get qualityAnalyzer => _qualityAnalyzer;

  static final Set<int> _lowNumbers = {for (var n = 1; n <= 12; n++) n};
  static final Set<int> _highNumbers = {for (var n = 13; n <= 25; n++) n};
  static final Set<int> _decade1 = {for (var n = 1; n <= 9; n++) n};
  static final Set<int> _decade2 = {for (var n = 10; n <= 19; n++) n};
  static final Set<int> _decade3 = {for (var n = 20; n <= 25; n++) n};

  LotofacilService({
    StatisticsService? statisticsService,
    Random? random,
    BalanceCriteria? balanceCriteria,
    GameQualityAnalyzer? qualityAnalyzer,
  })  : _statisticsService = statisticsService ?? StatisticsService(),
        _random = random ?? Random(),
        _balanceCriteria = balanceCriteria ?? const BalanceCriteria() {
    _qualityAnalyzer = qualityAnalyzer ??
        GameQualityAnalyzer(statisticsService: _statisticsService);
  }

  /// Sum range for a balanced game. Derived from a 1973-contest historical
  /// sample (see `lib/models/balance_criteria.dart`): for 15-number draws,
  /// p5=166, p95=225 ⇒ ~11..15 per number. Scaling linearly to other
  /// quantities is an approximation since Caixa only draws 15.
  static (int min, int max) calculateSumRange(int quantity) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }
    return (quantity * 11, quantity * 15);
  }

  /// Numbers 1–25 a game may use: all but [excluded] and any range turned
  /// off (`false`; null means no restriction).
  static Set<int> _allowedNumbers(
    Set<int> excluded, {
    bool? allowLowNumbers,
    bool? allowHighNumbers,
    bool? allowDecade1,
    bool? allowDecade2,
    bool? allowDecade3,
  }) {
    final blocked = {
      ...excluded,
      if (allowLowNumbers == false) ..._lowNumbers,
      if (allowHighNumbers == false) ..._highNumbers,
      if (allowDecade1 == false) ..._decade1,
      if (allowDecade2 == false) ..._decade2,
      if (allowDecade3 == false) ..._decade3,
    };
    return {for (var n = 1; n <= 25; n++) if (!blocked.contains(n)) n};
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
      List<Game>? previousGames}) {
    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('A quantidade deve estar entre 15 e 20');
    }

    final fixed = fixedNumbers ?? <int>{};
    final excluded = excludedNumbers ?? <int>{};
    final allowed = _allowedNumbers(
      excluded,
      allowLowNumbers: allowLowNumbers,
      allowHighNumbers: allowHighNumbers,
      allowDecade1: allowDecade1,
      allowDecade2: allowDecade2,
      allowDecade3: allowDecade3,
    );
    _validateFeasibility(quantity, fixed, excluded, allowed);

    final coverageUsage = strategy == GenerationStrategy.coverage
        ? _buildCoverageUsage(previousGames)
        : null;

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
          fixed,
          allowed,
          strategy: strategy,
          coverageUsage: coverageUsage,
        );
        if (candidate == null || !_isBalanced(candidate, quantity)) continue;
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

    final maxAttempts = smartBalance ? 500 : 1;
    late Game lastGame;
    for (var i = 0; i < maxAttempts; i++) {
      lastGame = _generateSingleCandidate(quantity, fixed, allowed,
          strategy: strategy, coverageUsage: coverageUsage);
      if (!smartBalance || _isBalanced(lastGame, quantity)) return lastGame;
    }
    return lastGame.copyWith(meetsBalanceCriteria: false);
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

  bool _isBalanced(Game game, int quantity) {
    final c = _balanceCriteria;
    final oddCount = game.numbers.where((n) => n.isOdd).length;
    final evenCount = game.numbers.length - oddCount;
    if ((oddCount - evenCount).abs() > c.maxOddEvenDiff) return false;

    final (minSum, maxSum) = calculateSumRange(quantity);
    final sum = game.numbers.reduce((a, b) => a + b);
    if (sum < minSum || sum > maxSum) return false;

    final latest = _statisticsService.latestResult;
    if (latest != null) {
      final repeating = game.numbers.where(latest.drawnNumbers.contains).length;
      if (repeating < c.minRepeatingFromLatest || repeating > c.maxRepeatingFromLatest) {
        return false;
      }
    }

    final primeCount = game.numbers.where(BalanceCriteria.primes.contains).length;
    if (primeCount < c.minPrimeCount || primeCount > c.maxPrimeCount) return false;

    final fibCount = game.numbers.where(BalanceCriteria.fibonacci.contains).length;
    if (fibCount < c.minFibonacciCount || fibCount > c.maxFibonacciCount) return false;

    return !_hasLongSequence(game.numbers, c.maxConsecutiveRun);
  }

  bool _hasLongSequence(List<int> numbers, int limit) {
    var currentSeq = 1;
    for (var i = 0; i < numbers.length - 1; i++) {
      if (numbers[i] + 1 == numbers[i + 1]) {
        currentSeq++;
        if (currentSeq > limit) return true;
      } else {
        currentSeq = 1;
      }
    }
    return false;
  }

  /// Throws [ArgumentError] (message for logs; the UI shows a localized
  /// "filters too restrictive") when no game can satisfy the filters.
  void _validateFeasibility(int quantity, Set<int> fixed, Set<int> excluded, Set<int> allowed) {
    if (fixed.intersection(excluded).isNotEmpty) {
      throw ArgumentError('Números fixos e excluídos não podem ser os mesmos');
    }
    if (fixed.length > quantity) {
      throw ArgumentError('Quantidade de números fixos excede o tamanho do jogo');
    }
    if (allowed.length < quantity) {
      throw ArgumentError('Não há números suficientes disponíveis. '
          'Disponíveis: ${allowed.length} | Necessários: $quantity.');
    }
    final remainingNeeded = quantity - fixed.length;
    if (remainingNeeded > 0 && allowed.length - fixed.length < remainingNeeded) {
      throw ArgumentError('Não há números suficientes além dos fixos. '
          'Disponíveis: ${allowed.length - fixed.length}, Necessários: $remainingNeeded.');
    }
  }

  /// Selection weight of [number]: its share of the frequencies, scaled by
  /// the strategy's bias.
  double _weight(
    int number,
    GenerationStrategy strategy,
    Map<int, int> frequencyMap,
    double totalFrequency,
    Map<int, int>? coverageUsage,
  ) {
    final frequency = frequencyMap[number] ?? 1;
    final base = totalFrequency > 0 ? (frequency / totalFrequency) * 100 + 1 : 1.0;
    return base *
        _getStrategyMultiplier(strategy, number, frequencyMap, totalFrequency,
            coverageUsage: coverageUsage);
  }

  /// Builds a candidate one number at a time and rejects any pick that
  /// would make any [BalanceCriteria] window unreachable in the remaining
  /// slots. Returns null when no valid pick exists at some step — the
  /// caller can retry (different RNG path) or fall back to brute force.
  ///
  /// It does not enforce the consecutive-run cap until the end (picks
  /// arrive out of order), but every other criterion is propagated as a
  /// feasibility bound.
  Game? _buildConstrainedCandidate(
    int quantity,
    Set<int> fixed,
    Set<int> allowed, {
    GenerationStrategy strategy = GenerationStrategy.balanced,
    Map<int, int>? coverageUsage,
  }) {
    final selected = Set<int>.from(fixed);
    final available = [for (final n in allowed) if (!selected.contains(n)) n];

    final frequencyMap = _statisticsService.getAllStatistics();
    final totalFrequency = available.fold(0.0, (s, n) => s + (frequencyMap[n] ?? 0));

    while (selected.length < quantity) {
      if (available.isEmpty) return null;

      // Weighted-random pick over the remaining pool, verifying
      // feasibility; if infeasible, drop it and re-pick from what's left.
      final pool = List<int>.from(available);
      final poolWeights = [
        for (final n in pool) _weight(n, strategy, frequencyMap, totalFrequency, coverageUsage),
      ];
      int? chosen;
      while (pool.isNotEmpty) {
        final pick = _weightedRandomSelect(pool, poolWeights);
        final tentative = Set<int>.from(selected)..add(pick);
        final remaining = available.where((n) => n != pick).toList();
        if (_remainingIsFeasible(tentative, remaining, quantity)) {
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
    if (_hasLongSequence(numbers, _balanceCriteria.maxConsecutiveRun)) return null;
    return Game(numbers: numbers);
  }

  /// Feasibility check for a partial pick. Returns false iff at least one
  /// criterion window cannot be satisfied given the slots remaining and the
  /// pool of numbers still available.
  bool _remainingIsFeasible(Set<int> selected, List<int> remaining, int quantity) {
    final c = _balanceCriteria;
    final slotsLeft = quantity - selected.length;
    if (slotsLeft < 0) return false;
    if (remaining.length < slotsLeft) return false;
    if (slotsLeft == 0) return true;

    // Sum window: range of additional sum we can still achieve.
    final sortedRem = List<int>.from(remaining)..sort();
    var minAdd = 0;
    var maxAdd = 0;
    for (var i = 0; i < slotsLeft; i++) {
      minAdd += sortedRem[i];
      maxAdd += sortedRem[sortedRem.length - 1 - i];
    }
    final currentSum = selected.fold(0, (s, n) => s + n);
    final (minSum, maxSum) = calculateSumRange(quantity);
    if (currentSum + maxAdd < minSum) return false;
    if (currentSum + minAdd > maxSum) return false;

    // Odd/even reachability: |2*odd - quantity| must be <= maxOddEvenDiff.
    final oddCurrent = selected.where((n) => n.isOdd).length;
    final remOdd = remaining.where((n) => n.isOdd).length;
    final remEven = remaining.length - remOdd;
    final minOddFinal = oddCurrent + (slotsLeft - remEven).clamp(0, slotsLeft);
    final maxOddFinal = oddCurrent + remOdd.clamp(0, slotsLeft);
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

    if (!windowReachable(BalanceCriteria.primes, c.minPrimeCount, c.maxPrimeCount)) return false;
    if (!windowReachable(BalanceCriteria.fibonacci, c.minFibonacciCount, c.maxFibonacciCount)) {
      return false;
    }

    final latest = _statisticsService.latestResult;
    if (latest != null &&
        !windowReachable(latest.drawnNumbers.toSet(), c.minRepeatingFromLatest, c.maxRepeatingFromLatest)) {
      return false;
    }
    return true;
  }

  /// Weighted random fill of the game after the fixed numbers, without
  /// balance checks (the caller decides whether to keep it).
  Game _generateSingleCandidate(
    int quantity,
    Set<int> fixed,
    Set<int> allowed, {
    GenerationStrategy strategy = GenerationStrategy.balanced,
    Map<int, int>? coverageUsage,
  }) {
    final selected = Set<int>.from(fixed);
    final available = [for (final n in allowed) if (!selected.contains(n)) n];
    final frequencyMap = _statisticsService.getAllStatistics();
    final totalFrequency = available.fold(0.0, (s, n) => s + (frequencyMap[n] ?? 0));

    while (selected.length < quantity && available.isNotEmpty) {
      final weights = [
        for (final n in available) _weight(n, strategy, frequencyMap, totalFrequency, coverageUsage),
      ];
      final pick = _weightedRandomSelect(available, weights);
      selected.add(pick);
      available.remove(pick);
    }
    return Game(numbers: selected.toList()..sort());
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
    }
  }

  int _weightedRandomSelect(List<int> numbers, List<double> weights) {
    if (numbers.isEmpty) {
      throw StateError('Nenhum número disponível para seleção');
    }
    final totalWeight = weights.fold(0.0, (sum, weight) => sum + weight);
    final randomValue = _random.nextDouble() * totalWeight;
    var cumulativeWeight = 0.0;
    for (var i = 0; i < numbers.length; i++) {
      cumulativeWeight += weights[i];
      if (randomValue <= cumulativeWeight) return numbers[i];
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
      List<Game>? previousGames}) {
    final games = <Game>[];
    // For Coverage, feed each new game's usage histogram back in so the next
    // pick is biased away from numbers already chosen in this batch.
    final accumulated = <Game>[...?previousGames];
    for (var i = 0; i < numberOfGames; i++) {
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
        previousGames: accumulated,
      );
      games.add(game);
      accumulated.add(game);
    }
    return games;
  }
}
