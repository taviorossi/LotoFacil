import 'bet_odds.dart';
import 'game.dart';
import 'lottery_result.dart';
import 'prize_info.dart';

/// Money put into and won from the games played in one month.
class MonthSpending {
  final DateTime month; // first day of the month
  final double staked;
  final double won;
  final int games;
  const MonthSpending({required this.month, required this.staked, required this.won, required this.games});

  double get balance => won - staked;
}

/// Spending of the games marked as played ([Game.playedAt]), by month.
/// Prizes count in the month the game was played; [resultFor] gives the
/// checked contest's tiers (typical prizes when unknown).
class Spending {
  static List<MonthSpending> byMonth(
    List<Game> games,
    LotteryResult? Function(int? contest) resultFor,
  ) {
    final staked = <DateTime, double>{};
    final won = <DateTime, double>{};
    final count = <DateTime, int>{};
    for (final g in games) {
      final played = g.playedAt;
      if (played == null) continue;
      final month = DateTime(played.year, played.month);
      staked[month] = (staked[month] ?? 0) + BetOdds.cost(g.numbers.length);
      count[month] = (count[month] ?? 0) + 1;
      final hits = g.matchesCount;
      if (hits != null) {
        won[month] = (won[month] ?? 0) +
            (PrizeInfo.totalPrize(resultFor(g.checkedContestNumber), g.numbers.length, hits) ?? 0);
      }
    }
    final months = staked.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final m in months)
        MonthSpending(month: m, staked: staked[m]!, won: won[m] ?? 0, games: count[m]!),
    ];
  }

  /// Amount staked in [now]'s month.
  static double stakedThisMonth(List<Game> games, DateTime now) {
    var total = 0.0;
    for (final g in games) {
      final played = g.playedAt;
      if (played != null && played.year == now.year && played.month == now.month) {
        total += BetOdds.cost(g.numbers.length);
      }
    }
    return total;
  }
}
