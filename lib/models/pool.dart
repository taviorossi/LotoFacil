import 'bet_odds.dart';
import 'game.dart';
import 'lottery_result.dart';
import 'prize_info.dart';

/// A bolão: games whose cost and prizes are split equally among
/// [participants].
class Pool {
  final List<Game> games;
  final int participants;

  const Pool({required this.games, required this.participants})
      : assert(participants > 0);

  double get totalCost =>
      games.fold(0.0, (sum, g) => sum + BetOdds.cost(g.numbers.length));

  double get costPerPerson => totalCost / participants;

  /// Total won by the checked games, using each game's checked contest
  /// ([resultFor] returns null when unknown; typical prizes are used then).
  double totalPrize(LotteryResult? Function(int? contest) resultFor) {
    var total = 0.0;
    for (final g in games) {
      final hits = g.matchesCount;
      if (hits == null) continue;
      total += PrizeInfo.totalPrize(resultFor(g.checkedContestNumber), g.numbers.length, hits) ?? 0;
    }
    return total;
  }

  double prizePerPerson(LotteryResult? Function(int? contest) resultFor) =>
      totalPrize(resultFor) / participants;
}
