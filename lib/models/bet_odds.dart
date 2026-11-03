/// Cost and real odds of a Lotofácil ticket with 15–20 numbers.
///
/// A ticket with n numbers is every 15-number combination of them, so it
/// costs C(n, 15) bets and wins whenever enough of its numbers are drawn.
class BetOdds {
  /// Price of one 15-number bet, in BRL. Set by CAIXA; last checked on a
  /// June 2026 receipt (contest 3701: 3 bets for R$ 10,50). Update here.
  static const double betPrice = 3.50;

  static const int _pool = 25;
  static const int _drawn = 15;

  /// C(n, k), exact for the small values used here.
  static int choose(int n, int k) {
    if (k < 0 || n < 0 || k > n) return 0;
    var result = 1;
    for (var i = 1; i <= k; i++) {
      result = result * (n - k + i) ~/ i;
    }
    return result;
  }

  /// Number of 15-number bets a ticket of [numbers] numbers stands for.
  static int bets(int numbers) => choose(numbers, _drawn);

  /// Ticket price for [numbers] numbers.
  static double cost(int numbers) => bets(numbers) * betPrice;

  /// Probability that exactly [hits] of the ticket's [numbers] are drawn.
  static double hitProbability(int numbers, int hits) =>
      choose(_drawn, hits) * choose(_pool - _drawn, numbers - hits) / choose(_pool, numbers);

  /// "1 in X" chance of 15 points (all 15 drawn numbers on the ticket).
  static double oneInFifteen(int numbers) => choose(_pool, _drawn) / bets(numbers);

  /// "1 in X" chance of winning any prize (11 or more hits).
  static double oneInAnyPrize(int numbers) {
    var p = 0.0;
    for (var k = 11; k <= _drawn; k++) {
      p += hitProbability(numbers, k);
    }
    return 1 / p;
  }
}
