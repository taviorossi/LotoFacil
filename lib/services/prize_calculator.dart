import '../models/prize_info.dart';

class PrizeCalculator {
  static PrizeInfo? calculatePrize(int points) {
    if (points < 11 || points > 15) {
      return null;
    }
    return PrizeInfo.getPrizeForPoints(points);
  }

  static String getPrizeDescription(int points) {
    final prize = calculatePrize(points);
    if (prize == null) {
      return 'Sem prêmio';
    }
    return prize.description;
  }
}
