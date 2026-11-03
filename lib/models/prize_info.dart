import 'lottery_result.dart';

class PrizeInfo {
  final int points;
  final double? estimatedPrize;
  final int winners;
  final String description;

  PrizeInfo({
    required this.points,
    this.estimatedPrize,
    this.winners = 0,
    required this.description,
  });

  /// Typical recent Lotofácil prizes per tier (BRL). Used as offline fallback
  /// when the contest hasn't been parsed or no tier data is available.
  static const Map<int, double> _typicalPrize = {
    15: 1500000,
    14: 1500,
    13: 25,
    12: 10,
    11: 5,
  };

  static List<PrizeInfo> getPrizeLevels() {
    return [
      for (final p in [15, 14, 13, 12, 11])
        PrizeInfo(
          points: p,
          estimatedPrize: _typicalPrize[p],
          description: '$p pontos',
        ),
    ];
  }

  static PrizeInfo? getPrizeForPoints(int points) {
    if (points < 11 || points > 15) return null;
    return PrizeInfo(
      points: points,
      estimatedPrize: _typicalPrize[points],
      description: '$points pontos',
    );
  }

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
      final count = _choose(hits, k) * _choose(gameSize - hits, 15 - k);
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

  static int _choose(int n, int k) {
    if (k < 0 || n < 0 || k > n) return 0;
    var result = 1;
    for (var i = 1; i <= k; i++) {
      result = result * (n - k + i) ~/ i;
    }
    return result;
  }

  /// Prefer the real per-contest tier when supplied; fall back to typical.
  static PrizeInfo? fromResult(LotteryResult? result, int points) {
    if (points < 11 || points > 15) return null;
    final tier = result?.tierForMatches(points);
    return PrizeInfo(
      points: points,
      estimatedPrize: tier?.prize ?? _typicalPrize[points],
      winners: tier?.winners ?? 0,
      description: '$points pontos',
    );
  }
}
