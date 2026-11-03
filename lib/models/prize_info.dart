import 'bet_odds.dart';
import 'lottery_result.dart';

/// Prizes of a Lotofácil ticket, from a contest's prize tiers.
abstract final class PrizeInfo {
  /// Fallback per-bet prizes (BRL) when the contest's tiers aren't loaded.
  /// 11–13 points are fixed amounts set by CAIXA with the bet price (see
  /// [BetOdds.betPrice]); 14–15 vary per contest, so these are rough.
  static const Map<int, double> _typicalPrize = {
    15: 1500000,
    14: 1500,
    13: 35,
    12: 14,
    11: 7,
  };

  /// Prize per winning bet for [points] hits: the contest's real tier when
  /// [result] has one, otherwise the typical value.
  static double? tierPrize(LotteryResult? result, int points) =>
      result?.tierForMatches(points)?.prize ?? _typicalPrize[points];

  /// A ticket with [gameSize] numbers (16–20) is every 15-number combination
  /// of them. Returns how many of those bets hit each tier (11..15) when the
  /// ticket matched [hits] drawn numbers. Tiers with no bets are omitted.
  static Map<int, int> winningBets(int gameSize, int hits) {
    final bets = <int, int>{};
    for (var k = 15; k >= 11; k--) {
      final count = BetOdds.choose(hits, k) * BetOdds.choose(gameSize - hits, 15 - k);
      if (count > 0) bets[k] = count;
    }
    return bets;
  }

  /// Total prize for a ticket of [gameSize] numbers with [hits] matches,
  /// summed over all its winning 15-number bets. Null when nothing is won.
  static double? totalPrize(LotteryResult? result, int gameSize, int hits) {
    final bets = winningBets(gameSize, hits);
    if (bets.isEmpty) return null;
    var total = 0.0;
    bets.forEach((points, count) => total += count * (tierPrize(result, points) ?? 0));
    return total;
  }
}
