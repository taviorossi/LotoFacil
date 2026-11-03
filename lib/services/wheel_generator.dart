import '../models/bet_odds.dart';

/// A guaranteed wheel ("desdobramento"): games that cover the chosen
/// numbers so that, **if all 15 drawn numbers are among them**, at least
/// one game scores [guarantee] points.
class Wheel {
  final List<int> numbers;
  final int guarantee;
  final List<List<int>> games;
  const Wheel({required this.numbers, required this.guarantee, required this.games});

  double get cost => games.length * BetOdds.betPrice;

  /// "1 in X" chance that the condition holds (all 15 drawn among [numbers]).
  double get oneInCondition => BetOdds.oneInFifteen(numbers.length);
}

/// Builds guaranteed wheels for Lotofácil.
///
/// Work on complements: a 15-number game G from n chosen numbers leaves out
/// r = n − 15 of them, and so does a draw D inside the chosen numbers. Then
/// |G ∩ D| = 15 − r + |G' ∩ D'|, so guaranteeing T points means every
/// r-subset D' must share at least T − 15 + r numbers with some game's G'.
/// That covering problem is solved greedily (bitmasks; small for n ≤ 20)
/// and the result always covers every possible draw by construction.
class WheelGenerator {
  static const int minNumbers = 16;
  static const int maxNumbers = 20;

  /// Guarantees that mean something for [n] chosen numbers: below
  /// 15 − r + 1 any single game already scores it.
  static List<int> guaranteesFor(int n) {
    final r = n - 15;
    return [for (var t = 15 - r + 1; t <= 15; t++) t];
  }

  static Wheel build(List<int> chosen, int guarantee) {
    final numbers = [...{...chosen}]..sort();
    final n = numbers.length;
    if (n < minNumbers || n > maxNumbers) {
      throw ArgumentError('Escolha de $minNumbers a $maxNumbers números');
    }
    if (!guaranteesFor(n).contains(guarantee)) {
      throw ArgumentError('Garantia inválida para $n números');
    }
    final r = n - 15;
    final need = guarantee - 15 + r;

    // All r-subsets of positions 0..n-1 as bitmasks: the possible "left out"
    // sets of both games and draws.
    final subsets = _subsets(n, r);

    // How many left-out sets each one "covers" (shares ≥ need numbers with).
    var degree = 0;
    for (var k = need; k <= r; k++) {
      degree += BetOdds.choose(r, k) * BetOdds.choose(n - r, r - k);
    }

    final chosenBlocks = degree <= _maxExactDegree
        ? _exactGreedy(n, r, need, subsets, degree)
        : _sampledGreedy(need, subsets);

    final games = [
      for (final leftOut in chosenBlocks)
        [for (var i = 0; i < n; i++) if (leftOut & (1 << i) == 0) numbers[i]],
    ];
    return Wheel(numbers: numbers, guarantee: guarantee, games: games);
  }

  /// Brute-force check that [wheel] keeps its promise for every possible
  /// draw inside its numbers. Used by tests; cheap enough for n ≤ 20.
  static bool verify(Wheel wheel) {
    final n = wheel.numbers.length;
    final gameSets = [for (final g in wheel.games) g.toSet()];
    var ok = true;
    void draws(int start, List<int> current) {
      if (!ok) return;
      if (current.length == 15) {
        ok = gameSets.any((g) => current.where(g.contains).length >= wheel.guarantee);
        return;
      }
      for (var i = start; i <= n - (15 - current.length); i++) {
        draws(i + 1, [...current, wheel.numbers[i]]);
      }
    }

    draws(0, []);
    return ok;
  }

  /// Above this, tracking every neighbour gets expensive; such low
  /// guarantees need only a handful of games, so sampling candidates works.
  static const int _maxExactDegree = 1500;
  static const int _sampleSize = 400;

  static List<int> _subsets(int n, int size) {
    final out = <int>[];
    void collect(int start, int left, int mask) {
      if (left == 0) {
        out.add(mask);
        return;
      }
      for (var i = start; i <= n - left; i++) {
        collect(i + 1, left - 1, mask | (1 << i));
      }
    }

    collect(0, size, 0);
    return out;
  }

  /// Every r-subset sharing at least [need] positions with [mask].
  static void _forEachNeighbour(int n, int r, int need, int mask, void Function(int) visit) {
    final inside = [for (var i = 0; i < n; i++) if (mask & (1 << i) != 0) i];
    final outside = [for (var i = 0; i < n; i++) if (mask & (1 << i) == 0) i];
    for (var k = need; k <= r; k++) {
      _combinations(inside, k, 0, 0, (keep) {
        _combinations(outside, r - k, 0, keep, visit);
      });
    }
  }

  /// Calls [visit] with [base] plus each k-combination of [positions] from
  /// [start] (as bits). Recursion without allocation: this is the hot loop.
  static void _combinations(List<int> positions, int k, int start, int base, void Function(int) visit) {
    if (k == 0) {
      visit(base);
      return;
    }
    for (var i = start; i <= positions.length - k; i++) {
      _combinations(positions, k - 1, i + 1, base | (1 << positions[i]), visit);
    }
  }

  /// Greedy set cover keeping each candidate's gain up to date: when a draw
  /// becomes covered, only its neighbours' gains change.
  static List<int> _exactGreedy(int n, int r, int need, List<int> subsets, int degree) {
    final index = <int, int>{for (var i = 0; i < subsets.length; i++) subsets[i]: i};
    final gain = List<int>.filled(subsets.length, degree);
    final covered = List<bool>.filled(subsets.length, false);
    var remaining = subsets.length;
    final chosen = <int>[];

    while (remaining > 0) {
      var best = 0;
      for (var i = 1; i < gain.length; i++) {
        if (gain[i] > gain[best]) best = i;
      }
      chosen.add(subsets[best]);
      _forEachNeighbour(n, r, need, subsets[best], (draw) {
        final d = index[draw]!;
        if (covered[d]) return;
        covered[d] = true;
        remaining--;
        _forEachNeighbour(n, r, need, draw, (block) => gain[index[block]!]--);
      });
    }
    return chosen;
  }

  /// Greedy set cover over a fixed sample of candidates per round (plus
  /// one uncovered draw, so every round makes progress).
  static List<int> _sampledGreedy(int need, List<int> subsets) {
    final step = (subsets.length / _sampleSize).ceil().clamp(1, subsets.length);
    final sample = [for (var i = 0; i < subsets.length; i += step) subsets[i]];
    var uncovered = [...subsets];
    final chosen = <int>[];
    while (uncovered.isNotEmpty) {
      var best = uncovered.first;
      var bestCount = -1;
      for (final block in [...sample, uncovered.first]) {
        var count = 0;
        for (final draw in uncovered) {
          if (_bits(block & draw) >= need) count++;
        }
        if (count > bestCount) {
          bestCount = count;
          best = block;
        }
      }
      chosen.add(best);
      uncovered = [for (final d in uncovered) if (_bits(best & d) < need) d];
    }
    return chosen;
  }

  static int _bits(int x) {
    var count = 0;
    while (x != 0) {
      x &= x - 1;
      count++;
    }
    return count;
  }
}
