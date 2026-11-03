import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/bet_odds.dart';

void main() {
  test('a ticket with n numbers is C(n,15) bets', () {
    expect(BetOdds.bets(15), 1);
    expect(BetOdds.bets(16), 16);
    expect(BetOdds.bets(18), 816);
    expect(BetOdds.bets(20), 15504);
    expect(BetOdds.cost(16), 16 * BetOdds.betPrice);
  });

  test('official odds of 15 points', () {
    expect(BetOdds.oneInFifteen(15), 3268760);
    expect(BetOdds.oneInFifteen(16), closeTo(204297.5, 0.01));
    expect(BetOdds.oneInFifteen(20), closeTo(210.8, 0.1));
  });

  test('any prize (11+ hits) with 15 numbers is about 1 in 9.4', () {
    expect(BetOdds.oneInAnyPrize(15), closeTo(9.44, 0.01));
    // More numbers, better odds.
    expect(BetOdds.oneInAnyPrize(18), lessThan(BetOdds.oneInAnyPrize(15)));
  });

  test('hit probabilities sum to 1', () {
    for (var n = 15; n <= 20; n++) {
      var total = 0.0;
      for (var k = 0; k <= 15; k++) {
        total += BetOdds.hitProbability(n, k);
      }
      expect(total, closeTo(1, 1e-9));
    }
  });
}
