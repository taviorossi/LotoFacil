import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/number_statistics.dart';
import '../models/lottery_result.dart';
import 'lottery_api_service.dart';
import 'trend_analyzer.dart';
import 'notification_service.dart';

/// Recent draws and the number frequencies derived from them, shared by the
/// statistics UI and the generator.
class StatisticsService {
  // Key name kept from when it also drove ML evaluation; it now only decides
  // when to announce a new result.
  static const String _lastSeenContestKey = 'ml_last_seen_contest';

  /// Data older versions stored and no longer use; removed on load.
  static const List<String> _legacyKeys = ['ml_pending_predictions', 'ml_performance_history'];
  static const String _legacyStatsCachePrefix = 'stats_cache_';

  final LotteryApiService _apiService;

  /// Until real draws load, every number weighs the same, so hot/cold
  /// strategies behave like "Inteligente" instead of using invented data.
  static final Map<int, int> _uniformFrequencies = {for (var n = 1; n <= 25; n++) n: 1};

  Map<int, int> _frequencyMap = _uniformFrequencies;
  bool _isLoadingFromApi = false;
  LotteryResult? _latestResult;
  List<LotteryResult> _historicalResults = [];
  final TrendAnalyzer _trendAnalyzer = TrendAnalyzer();

  StatisticsService({LotteryApiService? apiService})
      : _apiService = apiService ?? LotteryApiService();

  /// Retorna o último resultado carregado, se houver
  LotteryResult? get latestResult => _latestResult;

  /// Results fetched individually (e.g. old contests from imported
  /// receipts), so their real prize tiers can be shown.
  final Map<int, LotteryResult> _fetchedResults = {};

  /// [contestNumber]'s result if it's already in memory (loaded or fetched).
  LotteryResult? knownResult(int contestNumber) {
    if (_latestResult?.number == contestNumber) return _latestResult;
    for (final r in _historicalResults) {
      if (r.number == contestNumber) return r;
    }
    return _fetchedResults[contestNumber];
  }

  /// The result of [contestNumber]: from the loaded draws when available,
  /// otherwise fetched from the API. Null if it hasn't been drawn yet or
  /// can't be fetched (e.g. offline).
  Future<LotteryResult?> fetchResult(int contestNumber) async {
    final known = knownResult(contestNumber);
    if (known != null) return known;
    final latest = _latestResult?.number;
    if (latest != null && contestNumber > latest) return null;
    try {
      final result = await _apiService.getResultByNumber(contestNumber);
      if (result != null) _fetchedResults[contestNumber] = result;
      return result;
    } catch (e) {
      debugPrint('StatisticsService: concurso $contestNumber indisponível: $e');
      return null;
    }
  }

  /// Loads the recent draws and recomputes the frequencies. Keeps the
  /// previous data when nothing could be loaded. [forceRefresh] skips the
  /// cached latest result (pull-to-refresh, sync).
  Future<void> loadStatisticsFromApi({int maxResults = 100, bool forceRefresh = false}) async {
    if (_isLoadingFromApi) return;
    _isLoadingFromApi = true;

    try {
      final results = await _apiService.getRecentResults(
        limit: maxResults,
        forceRefresh: forceRefresh,
      );
      if (results.isEmpty) {
        debugPrint('StatisticsService: nenhum resultado carregado');
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final previousLatestNumber = _latestResult?.number ?? prefs.getInt(_lastSeenContestKey);
      _latestResult = results.first;
      _historicalResults = results;
      _frequencyMap = drawFrequencies(results);
      await prefs.setInt(_lastSeenContestKey, _latestResult!.number);

      if (previousLatestNumber == null || _latestResult!.number > previousLatestNumber) {
        NotificationService().notifyNewResult(_latestResult!);
      }

      await _removeLegacyData(prefs);
    } catch (e, stackTrace) {
      debugPrint('StatisticsService: Erro ao carregar estatísticas: $e\n$stackTrace');
    } finally {
      _isLoadingFromApi = false;
    }
  }

  Future<void> _removeLegacyData(SharedPreferences prefs) async {
    for (final key in prefs.getKeys().toList()) {
      if (_legacyKeys.contains(key) || key.startsWith(_legacyStatsCachePrefix)) {
        await prefs.remove(key);
      }
    }
  }

  /// Retorna se está carregando dados da API
  bool get isLoading => _isLoadingFromApi;

  /// Numbers ordered from most to least drawn.
  List<NumberStatistics> getStatisticsSortedByFrequency() {
    final stats = _frequencyMap.entries
        .map((entry) => NumberStatistics(number: entry.key, frequency: entry.value))
        .toList()
      ..sort((a, b) => b.frequency.compareTo(a.frequency));
    return stats;
  }

  /// Frequency of every number 1–25 over the loaded draws.
  Map<int, int> getAllStatistics() => Map.unmodifiable(_frequencyMap);

  /// Retorna os resultados históricos carregados
  List<LotteryResult> get historicalResults => List.unmodifiable(_historicalResults);

  /// Retorna o analisador de tendências
  TrendAnalyzer get trendAnalyzer => _trendAnalyzer;
}
