import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/balance_criteria.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/models/generation_strategy.dart';
import 'package:lotofacil/services/game_quality_analyzer.dart';
import 'package:lotofacil/services/lotofacil_service.dart';

void main() {
  group('LotofacilService.calculateSumRange', () {
    test('returns empirically derived sum range for valid quantities', () {
      // Empirical p5..p95 from 1973-contest history: ~11..15 per number.
      expect(LotofacilService.calculateSumRange(15), (165, 225));
      expect(LotofacilService.calculateSumRange(20), (220, 300));
    });

    test('rejects quantities outside 15..20', () {
      expect(() => LotofacilService.calculateSumRange(14), throwsArgumentError);
      expect(() => LotofacilService.calculateSumRange(21), throwsArgumentError);
    });
  });

  group('LotofacilService.generateGame', () {
    LotofacilService newService() => LotofacilService(random: Random(42));

    test('returns a game of requested size in 1..25 range', () {
      final svc = newService();
      final game = svc.generateGame(15);
      expect(game.numbers.length, 15);
      expect(game.numbers.every((n) => n >= 1 && n <= 25), isTrue);
      expect(game.numbers.toSet().length, 15, reason: 'no duplicates');
    });

    test('respects fixedNumbers', () {
      final svc = newService();
      final fixed = {1, 5, 10};
      final game = svc.generateGame(15, fixedNumbers: fixed);
      expect(fixed.every(game.numbers.contains), isTrue);
    });

    test('respects excludedNumbers', () {
      final svc = newService();
      final excluded = {1, 2, 3, 4, 5};
      final game = svc.generateGame(15, excludedNumbers: excluded);
      expect(game.numbers.any(excluded.contains), isFalse);
    });

    test('throws when filters leave fewer numbers than requested', () {
      final svc = newService();
      // Exclude 11 numbers, leaving 14 available for a 15-number game.
      final excluded = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
      expect(
        () => svc.generateGame(15, excludedNumbers: excluded),
        throwsArgumentError,
      );
    });

    test('throws when decade filters wipe out all numbers', () {
      final svc = newService();
      expect(
        () => svc.generateGame(15,
            allowDecade1: false, allowDecade2: false, allowDecade3: false),
        throwsArgumentError,
      );
    });

    test('throws when fixed numbers violate maxGap', () {
      final svc = newService();
      expect(
        () => svc.generateGame(15, fixedNumbers: {1, 25}, maxGap: 3),
        throwsArgumentError,
      );
    });

    test('generated games default to meetsBalanceCriteria=true', () {
      final svc = newService();
      final game = svc.generateGame(15);
      expect(game.meetsBalanceCriteria, isTrue);
    });

    test('smartBalance=false bypasses balance checks', () {
      final svc = newService();
      final game = svc.generateGame(15, smartBalance: false);
      expect(game.numbers.length, 15);
      expect(game.meetsBalanceCriteria, isTrue);
    });
  });

  group('LotofacilService coverage strategy', () {
    test('biases away from numbers used in previousGames', () {
      // With a heavily skewed previousGames batch, the coverage strategy
      // should make at least one of the saturated numbers less likely to
      // appear than under the balanced strategy. We compare frequencies
      // across many runs.
      final saturated = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};
      final previousGames = List<Game>.generate(
        20,
        (_) => Game(numbers: saturated.toList()),
      );

      int coverageSaturatedCount = 0;
      int balancedSaturatedCount = 0;
      const runs = 30;

      for (var seed = 0; seed < runs; seed++) {
        final svcCov = LotofacilService(random: Random(seed));
        final cov = svcCov.generateGame(15,
            smartBalance: false,
            strategy: GenerationStrategy.coverage,
            previousGames: previousGames);
        coverageSaturatedCount +=
            cov.numbers.where(saturated.contains).length;

        final svcBal = LotofacilService(random: Random(seed));
        final bal = svcBal.generateGame(15,
            smartBalance: false, strategy: GenerationStrategy.balanced);
        balancedSaturatedCount +=
            bal.numbers.where(saturated.contains).length;
      }

      expect(coverageSaturatedCount, lessThan(balancedSaturatedCount),
          reason:
              'coverage should pick fewer saturated numbers than balanced');
    });

    test('coverage with no previousGames behaves like balanced', () {
      final svc = LotofacilService(random: Random(1));
      final game = svc.generateGame(15,
          strategy: GenerationStrategy.coverage, previousGames: const []);
      expect(game.numbers.length, 15);
    });
  });

  group('LotofacilService.generateMultipleGames', () {
    test('returns the requested number of games', () {
      final svc = LotofacilService(random: Random(7));
      final games = svc.generateMultipleGames(15, 5);
      expect(games.length, 5);
      for (final g in games) {
        expect(g.numbers.length, 15);
      }
    });
  });

  group('LotofacilService BalanceCriteria injection', () {
    bool isBalancedDefault(Game g) {
      // Mirrors the default BalanceCriteria check (empirical p5..p95
      // windows) used to detect that a smart-balance generation actually
      // satisfied the criteria.
      const c = BalanceCriteria();
      final odd = g.numbers.where((n) => n.isOdd).length;
      final even = g.numbers.length - odd;
      if ((odd - even).abs() > c.maxOddEvenDiff) return false;
      final sum = g.numbers.reduce((a, b) => a + b);
      final (minSum, maxSum) = LotofacilService.calculateSumRange(g.numbers.length);
      if (sum < minSum || sum > maxSum) return false;
      const primes = {2, 3, 5, 7, 11, 13, 17, 19, 23};
      const fib = {1, 2, 3, 5, 8, 13, 21};
      final p = g.numbers.where(primes.contains).length;
      if (p < c.minPrimeCount || p > c.maxPrimeCount) return false;
      final f = g.numbers.where(fib.contains).length;
      if (f < c.minFibonacciCount || f > c.maxFibonacciCount) return false;
      final sorted = List<int>.from(g.numbers)..sort();
      int run = 1;
      for (var i = 0; i < sorted.length - 1; i++) {
        if (sorted[i] + 1 == sorted[i + 1]) {
          run++;
          if (run > c.maxConsecutiveRun) return false;
        } else {
          run = 1;
        }
      }
      return true;
    }

    test('smartBalance generation satisfies default BalanceCriteria', () {
      // Run many seeds and assert: in the vast majority of cases the
      // returned game actually passes the default criteria.
      var passes = 0;
      const runs = 30;
      for (var seed = 0; seed < runs; seed++) {
        final svc = LotofacilService(random: Random(seed));
        final game = svc.generateGame(15);
        if (game.meetsBalanceCriteria && isBalancedDefault(game)) {
          passes++;
        }
      }
      expect(passes, greaterThanOrEqualTo((runs * 0.9).floor()),
          reason:
              'constraint solver should hit balance on the vast majority of seeds');
    });

    test('smartBalance respects fixed numbers even when tight', () {
      // 10 fixed numbers leave only 5 slots — the constraint solver should
      // still find a balanced game (or fail honestly, not lose the fixed
      // numbers).
      final svc = LotofacilService(random: Random(2));
      final fixed = {1, 4, 7, 10, 13, 16, 19, 22, 25, 2};
      final game = svc.generateGame(15, fixedNumbers: fixed);
      expect(fixed.every(game.numbers.contains), isTrue,
          reason: 'fixed numbers must be preserved regardless of balance');
      expect(game.numbers.length, 15);
    });

    test('empirical defaults accept real historical Lotofácil draws', () {
      // Spot-check 5 real Caixa results (contests 3686, 3685, 3684, 3683,
      // 3682 — fetched 2026-05-16 during calibration). With the empirical
      // p5..p95 defaults, all should pass _isBalanced reachability bounds.
      const realDraws = <List<int>>[
        // Real Caixa draws 3686..3682 from tool/history_sample.json.
        [1, 2, 4, 5, 6, 8, 9, 10, 13, 15, 18, 19, 23, 24, 25],
        [1, 2, 4, 8, 10, 11, 14, 15, 17, 19, 20, 21, 23, 24, 25],
        [1, 3, 5, 6, 9, 10, 11, 12, 13, 17, 18, 19, 20, 21, 23],
        [2, 3, 5, 7, 8, 9, 10, 11, 12, 14, 16, 19, 20, 24, 25],
        [1, 2, 4, 5, 7, 9, 10, 11, 12, 13, 17, 18, 21, 22, 24],
      ];
      var passing = 0;
      for (final nums in realDraws) {
        if (isBalancedDefault(Game(numbers: nums))) passing++;
      }
      expect(passing, realDraws.length,
          reason:
              'every real historical draw should satisfy the empirical criteria');
    });

    test('relaxed criteria let games through that strict would reject', () {
      // Inject impossibly tight criteria so default would fall back to
      // best-effort; verify the flag flips false.
      final strictSvc = LotofacilService(
        random: Random(1),
        balanceCriteria: const BalanceCriteria(
          minPrimeCount: 9,
          maxPrimeCount: 9,
          minFibonacciCount: 7,
          maxFibonacciCount: 7,
        ),
      );
      final strictGame = strictSvc.generateGame(15);
      expect(strictGame.meetsBalanceCriteria, isFalse,
          reason: 'impossible criteria must surface as best-effort');

      // The relaxed (default) variant should pass.
      final defaultSvc = LotofacilService(random: Random(1));
      final defaultGame = defaultSvc.generateGame(15);
      expect(defaultGame.meetsBalanceCriteria, isTrue);
    });
  });

  group('LotofacilService quality-weighted selection', () {
    test('smartBalance games meet a reasonable quality floor', () {
      // Generated balanced games should consistently score above 60/100.
      // Run multiple seeds and check the median.
      final analyzer = GameQualityAnalyzer();
      final scores = <int>[];
      for (var seed = 0; seed < 20; seed++) {
        final svc = LotofacilService(random: Random(seed));
        final game = svc.generateGame(15);
        scores.add(analyzer.calculateQualityScore(game));
      }
      scores.sort();
      final median = scores[scores.length ~/ 2];
      expect(median, greaterThanOrEqualTo(60),
          reason: 'median quality should be solid (>=60/100)');
    });
  });

  group('LotofacilService genetic strategy', () {
    test('produces a valid 15-number game', () {
      final svc = LotofacilService(random: Random(3));
      final game = svc.generateGame(15,
          strategy: GenerationStrategy.genetic, smartBalance: false);
      expect(game.numbers.length, 15);
      expect(game.numbers.toSet().length, 15);
      expect(game.numbers.every((n) => n >= 1 && n <= 25), isTrue);
    });

    test('honors fixedNumbers under genetic strategy', () {
      final svc = LotofacilService(random: Random(11));
      final fixed = {7, 14, 21};
      final game = svc.generateGame(15,
          fixedNumbers: fixed,
          strategy: GenerationStrategy.genetic,
          smartBalance: false);
      expect(fixed.every(game.numbers.contains), isTrue);
    });

    test('honors excludedNumbers under genetic strategy', () {
      final svc = LotofacilService(random: Random(13));
      final excluded = {1, 2, 3, 4};
      final game = svc.generateGame(15,
          excludedNumbers: excluded,
          strategy: GenerationStrategy.genetic,
          smartBalance: false);
      expect(game.numbers.any(excluded.contains), isFalse);
    });
  });
}
