import 'package:flutter/foundation.dart';
import '../models/lottery_result.dart';
import '../models/number_statistics.dart';
import '../services/statistics_service.dart';
import '../services/trend_analyzer.dart';

class StatisticsProvider with ChangeNotifier {
  final StatisticsService _service;

  StatisticsProvider({StatisticsService? service})
      : _service = service ?? StatisticsService();

  bool get isLoading => _service.isLoading;
  LotteryResult? get latestResult => _service.latestResult;

  /// Like [resultForContest], but fetches contests outside the loaded window.
  Future<LotteryResult?> fetchResult(int contestNumber) =>
      _service.fetchResult(contestNumber);

  /// The loaded result for [contestNumber], or null if it isn't among the
  /// fetched contests (callers then fall back to typical prize values).
  LotteryResult? resultForContest(int? contestNumber) =>
      contestNumber == null ? null : _service.knownResult(contestNumber);

  /// True once real draw results are loaded; until then frequencies are
  /// placeholders and screens should show a loading/empty state instead.
  bool get hasData => _service.historicalResults.isNotEmpty;

  /// Loads the recent draws; cached past contests cost no network. Use
  /// [refresh] when the user explicitly asks for new data.
  Future<void> loadStatistics({bool forceRefresh = false}) async {
    final load = _service.loadStatisticsFromApi(forceRefresh: forceRefresh);
    // The service marks itself loading synchronously; let screens show it.
    notifyListeners();
    await load;
    notifyListeners();
  }

  /// User-requested update (pull-to-refresh, "Sincronizar"): always checks
  /// the API for a newer draw.
  Future<void> refresh() => loadStatistics(forceRefresh: true);

  List<NumberStatistics> getStatisticsSortedByFrequency() {
    return _service.getStatisticsSortedByFrequency();
  }

  /// Retorna os resultados históricos
  List<LotteryResult> get historicalResults => _service.historicalResults;

  /// Retorna o analisador de tendências
  TrendAnalyzer get trendAnalyzer => _service.trendAnalyzer;
}
