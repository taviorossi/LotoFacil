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

  static List<PrizeInfo> getPrizeLevels() {
    return [
      PrizeInfo(
        points: 15,
        description: '15 pontos - Acumula',
        estimatedPrize: null,
      ),
      PrizeInfo(
        points: 14,
        description: '14 pontos - Acumula',
        estimatedPrize: null,
      ),
      PrizeInfo(
        points: 13,
        description: '13 pontos',
        estimatedPrize: null,
      ),
      PrizeInfo(
        points: 12,
        description: '12 pontos',
        estimatedPrize: null,
      ),
      PrizeInfo(
        points: 11,
        description: '11 pontos',
        estimatedPrize: null,
      ),
    ];
  }

  static PrizeInfo? getPrizeForPoints(int points) {
    return getPrizeLevels().firstWhere(
      (p) => p.points == points,
      orElse: () => PrizeInfo(
        points: points,
        description: '$points pontos',
      ),
    );
  }
}
