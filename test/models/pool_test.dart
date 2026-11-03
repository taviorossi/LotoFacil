import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/bet_odds.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/models/lottery_result.dart';
import 'package:lotofacil/models/pool.dart';

void main() {
  final fifteen = Game(numbers: List.generate(15, (i) => i + 1));
  final sixteen = Game(numbers: List.generate(16, (i) => i + 1));

  test('splits the cost of every bet the games stand for', () {
    final pool = Pool(games: [fifteen, sixteen], participants: 4);
    expect(pool.totalCost, 17 * BetOdds.betPrice); // 1 + 16 bets
    expect(pool.costPerPerson, 17 * BetOdds.betPrice / 4);
  });

  test('splits prizes of checked games using their contest tiers', () {
    final result = LotteryResult(
      number: 3500,
      date: DateTime(2025),
      drawnNumbers: const [],
      tiers: [PrizeTier(matches: 13, winners: 1, prize: 30)],
    );
    final won = fifteen.copyWith(matchesCount: 13, checkedContestNumber: 3500);
    final unchecked = Game(numbers: List.generate(15, (i) => i + 10));
    final pool = Pool(games: [won, unchecked], participants: 3);
    LotteryResult? resultFor(int? c) => c == 3500 ? result : null;
    expect(pool.totalPrize(resultFor), 30);
    expect(pool.prizePerPerson(resultFor), 10);
  });
}
