/// Numeric criteria a generated Lotofácil game must satisfy to be considered
/// "balanced" by [LotofacilService]. Pulled out of the service so the
/// thresholds are inspectable, tunable, and testable.
///
/// **Defaults are empirically derived** from a sample of 1973 historical
/// Caixa draws (contests 1687–3686, fetched 2026-05-16). Each threshold is
/// the p5..p95 window for that metric — i.e., values that 90% of all real
/// historical draws fell within. Earlier versions used tighter community
/// heuristics that rejected many historically valid draws.
///
/// See `tool/fetch_history.py` and `tool/analyze_thresholds.py` to
/// reproduce, or `tool/calibrate_balance.dart` for the in-app variant.
///
/// Empirical summary (sample n=1973, primes = {2,3,5,7,11,13,17,19,23},
/// Fibonacci = {1,2,3,5,8,13,21}):
///
/// - **odd/even |diff|**: mean=2.12, p95=5
/// - **sum (15 numbers)**: mean=195.19, p5=166, p95=225 → coefficients
///   11..15 per number (see [LotofacilService.calculateSumRange])
/// - **prime count**: mean=5.34, p5=3, p95=7
/// - **Fibonacci count**: mean=4.18, p5=2, p95=6
/// - **repeats vs previous draw**: mean=8.99, p5=7, p95=11
/// - **longest consecutive run**: mean=4.93, p95=8 (the old heuristic of 5
///   rejected ~50% of real draws — a major false-negative source)
///
/// Override any of these to widen/tighten the filter for experiments.
class BalanceCriteria {
  /// Maximum allowed absolute difference between odd and even count.
  final int maxOddEvenDiff;

  /// Inclusive minimum count of repeating numbers from the latest draw.
  final int minRepeatingFromLatest;

  /// Inclusive maximum count of repeating numbers from the latest draw.
  final int maxRepeatingFromLatest;

  /// Inclusive minimum count of primes in the game.
  final int minPrimeCount;

  /// Inclusive maximum count of primes in the game.
  final int maxPrimeCount;

  /// Inclusive minimum count of Fibonacci numbers in the game.
  final int minFibonacciCount;

  /// Inclusive maximum count of Fibonacci numbers in the game.
  final int maxFibonacciCount;

  /// Maximum allowed length of any run of consecutive integers in the game.
  /// e.g. a value of 8 rejects games containing 9+ consecutive numbers.
  final int maxConsecutiveRun;

  const BalanceCriteria({
    this.maxOddEvenDiff = 5,
    this.minRepeatingFromLatest = 7,
    this.maxRepeatingFromLatest = 11,
    this.minPrimeCount = 3,
    this.maxPrimeCount = 7,
    this.minFibonacciCount = 2,
    this.maxFibonacciCount = 6,
    this.maxConsecutiveRun = 8,
  });

  /// A permissive variant useful when filters are tight and the strict
  /// defaults can't be satisfied. Widens every count window by 1 on each
  /// side and bumps the consecutive-run cap by 1.
  BalanceCriteria relaxed() {
    return BalanceCriteria(
      maxOddEvenDiff: maxOddEvenDiff + 1,
      minRepeatingFromLatest:
          minRepeatingFromLatest > 0 ? minRepeatingFromLatest - 1 : 0,
      maxRepeatingFromLatest: maxRepeatingFromLatest + 1,
      minPrimeCount: minPrimeCount > 0 ? minPrimeCount - 1 : 0,
      maxPrimeCount: maxPrimeCount + 1,
      minFibonacciCount:
          minFibonacciCount > 0 ? minFibonacciCount - 1 : 0,
      maxFibonacciCount: maxFibonacciCount + 1,
      maxConsecutiveRun: maxConsecutiveRun + 1,
    );
  }
}
