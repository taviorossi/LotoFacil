import '../models/lottery_result.dart';

/// Indicador de tendência
enum TrendDirection {
  rising,
  falling,
  stable,
}

/// Análise de tendência para um número
class NumberTrend {
  final int number;
  final TrendDirection direction;
  final double changeRate; // Taxa de mudança (0-1)
  final int recentFrequency;
  final int historicalFrequency;

  NumberTrend({
    required this.number,
    required this.direction,
    required this.changeRate,
    required this.recentFrequency,
    required this.historicalFrequency,
  });
}

/// Serviço para análise de tendências em tempo real
class TrendAnalyzer {
  /// Compares each number's frequency in the last [recentWindow] draws with
  /// the [recentWindow] draws before them.
  List<NumberTrend> analyzeTrends(List<LotteryResult> results, {int recentWindow = 10}) {
    if (results.length < recentWindow) return [];

    final trends = <NumberTrend>[];
    final recentResults = results.take(recentWindow).toList();
    final historicalResults = results.skip(recentWindow).take(recentWindow).toList();

    // Calcula frequências
    final recentFrequencies = drawFrequencies(recentResults);
    final historicalFrequencies = drawFrequencies(historicalResults);

    for (int i = 1; i <= 25; i++) {
      final recentFreq = recentFrequencies[i] ?? 0;
      final historicalFreq = historicalFrequencies[i] ?? 0;

      TrendDirection direction;
      double changeRate;

      if (historicalFreq == 0) {
        direction = recentFreq > 0 ? TrendDirection.rising : TrendDirection.stable;
        changeRate = recentFreq > 0 ? 1.0 : 0.0;
      } else {
        final change = (recentFreq - historicalFreq) / historicalFreq;
        changeRate = change.abs();
        
        if (change > 0.2) {
          direction = TrendDirection.rising;
        } else if (change < -0.2) {
          direction = TrendDirection.falling;
        } else {
          direction = TrendDirection.stable;
        }
      }

      trends.add(NumberTrend(
        number: i,
        direction: direction,
        changeRate: changeRate.clamp(0.0, 1.0),
        recentFrequency: recentFreq,
        historicalFrequency: historicalFreq,
      ));
    }

    return trends;
  }
}
