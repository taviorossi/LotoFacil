import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/bet_odds.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/models/spending.dart';

void main() {
  List<int> nums(int count) => List.generate(count, (i) => i + 1);

  test('only played games count, grouped by month, newest first', () {
    final games = [
      Game(numbers: nums(15), playedAt: DateTime(2026, 10, 5)),
      Game(numbers: nums(16), playedAt: DateTime(2026, 11, 2)),
      Game(numbers: nums(15), playedAt: DateTime(2026, 11, 3), matchesCount: 13, checkedContestNumber: 1),
      Game(numbers: nums(15)), // generated only
    ];
    final months = Spending.byMonth(games, (_) => null);
    expect(months.map((m) => m.month), [DateTime(2026, 11), DateTime(2026, 10)]);
    expect(months.first.staked, 17 * BetOdds.betPrice);
    expect(months.first.won, 25); // typical 13-point prize
    expect(months.first.games, 2);
    expect(months.last.balance, -BetOdds.betPrice);
    expect(Spending.stakedThisMonth(games, DateTime(2026, 11, 20)), 17 * BetOdds.betPrice);
  });

  test('playedAt survives a save/load round trip', () {
    final g = Game(numbers: nums(15), playedAt: DateTime(2026, 11, 3, 10));
    expect(Game.fromJson(g.toJson()).playedAt, DateTime(2026, 11, 3, 10));
    expect(Game.fromJson(Game(numbers: nums(15)).toJson()).playedAt, isNull);
  });
}
