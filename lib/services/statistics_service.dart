import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/number_statistics.dart';
import '../models/lottery_result.dart';
import 'lottery_api_service.dart';
import 'gap_analyzer.dart';
import 'position_analyzer.dart';
import 'pattern_analyzer.dart';
import 'ml_predictor.dart';
import 'trend_analyzer.dart';
import 'correlation_analyzer.dart';
import 'pattern_predictor.dart';
import 'ml_performance_tracker.dart';
import 'statistics_cache_service.dart';
import 'notification_service.dart';

/// Serviço para gerenciar estatísticas dos números mais sorteados da Lotofácil
class StatisticsService {
  static const String _lastSeenContestKey = 'ml_last_seen_contest';

  final LotteryApiService? _apiService;

  static final Map<int, int> _defaultFrequencyMap = {
    1: 1450,
    2: 1380,
    3: 1420,
    4: 1430,
    5: 1350,
    6: 1300,
    7: 1320,
    8: 1280,
    9: 1360,
    10: 1480,
    11: 1470,
    12: 1400,
    13: 1460,
    14: 1440,
    15: 1370,
    16: 1290,
    17: 1310,
    18: 1390,
    19: 1410,
    20: 1500,
    21: 1425,
    22: 1385,
    23: 1275,
    24: 1450,
    25: 1490,
  };

  Map<int, int> _frequencyMap = Map.from(_defaultFrequencyMap);
  bool _isLoadingFromApi = false;
  LotteryResult? _latestResult;
  List<LotteryResult> _historicalResults = [];
  final GapAnalyzer _gapAnalyzer = GapAnalyzer();
  final PositionAnalyzer _positionAnalyzer = PositionAnalyzer();
  final PatternAnalyzer _patternAnalyzer = PatternAnalyzer();
  final MLPredictor _mlPredictor = MLPredictor();
  final TrendAnalyzer _trendAnalyzer = TrendAnalyzer();
  final CorrelationAnalyzer _correlationAnalyzer = CorrelationAnalyzer();
  final PatternPredictor _patternPredictor = PatternPredictor();
  final MLPerformanceTracker _performanceTracker = MLPerformanceTracker();
  final StatisticsCacheService _cacheService = StatisticsCacheService();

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
      final result = await _apiService?.getResultByNumber(contestNumber);
      if (result != null) _fetchedResults[contestNumber] = result;
      return result;
    } catch (e) {
      debugPrint('StatisticsService: concurso $contestNumber indisponível: $e');
      return null;
    }
  }

  /// Carrega estatísticas da API e calcula frequências reais
  Future<void> loadStatisticsFromApi({int maxResults = 100}) async {
    if (_apiService == null) {
      debugPrint('StatisticsService: API service é null');
      return;
    }
    
    if (_isLoadingFromApi) {
      debugPrint('StatisticsService: Já está carregando, ignorando nova requisição');
      return;
    }

    _isLoadingFromApi = true;
    debugPrint('StatisticsService: Iniciando carregamento de estatísticas...');
    
    try {
      final results = await _apiService!.getRecentResults(limit: maxResults);
      debugPrint('StatisticsService: Recebeu ${results.length} resultados da API');
      
      if (results.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        // Falls back to the persisted contest number so evaluation still runs
        // on the first refresh after a cold start.
        final previousLatestNumber =
            _latestResult?.number ?? prefs.getInt(_lastSeenContestKey);
        _latestResult = results.first;
        _historicalResults = results;
        await prefs.setInt(_lastSeenContestKey, _latestResult!.number);
        
        // Notifica sobre novo resultado se for diferente do anterior
        if (previousLatestNumber == null || _latestResult!.number > previousLatestNumber) {
          NotificationService().notifyNewResult(_latestResult!);
        }
        
        // Tenta obter do cache primeiro
        final cachedFrequencyMap = await _cacheService.getCachedFrequencyMap(results);
        if (cachedFrequencyMap != null) {
          _frequencyMap = cachedFrequencyMap;
          debugPrint('StatisticsService: Usando frequências do cache');
        } else {
          _frequencyMap = _calculateFrequenciesFromResults(results);
          // Salva no cache
          await _cacheService.cacheFrequencyMap(_frequencyMap, results);
          debugPrint('StatisticsService: Frequências calculadas e salvas no cache');
        }
        
        debugPrint('StatisticsService: Último resultado - Concurso ${_latestResult?.number}, Números: ${_latestResult?.drawnNumbers.length}');
        debugPrint('StatisticsService: Total de resultados históricos: ${_historicalResults.length}');
        
        // Detecta se há um novo resultado para avaliar performance
        final newLatestNumber = results.isNotEmpty ? results.first.number : null;
        
        // Se detectou um novo concurso, avalia a previsão anterior contra o novo resultado.
        // Uses the prediction persisted by an earlier run, so it must not depend
        // on the in-memory model being trained yet (it never is on a cold start).
        if (previousLatestNumber != null &&
            newLatestNumber != null &&
            newLatestNumber > previousLatestNumber) {
          try {
            // Avalia a última previsão contra o NOVO resultado
            final newResult = results.first;
            await _performanceTracker.evaluateLastPrediction(newResult);
            debugPrint('StatisticsService: Performance avaliada para concurso $newLatestNumber');
          } catch (e) {
            debugPrint('StatisticsService: Erro ao avaliar performance: $e');
          }
        }
        
        // Treina o ML predictor apenas se temos dados suficientes
        if (results.length >= 10) {
          try {
            _mlPredictor.train(results);
            debugPrint('StatisticsService: ML predictor treinado com ${results.length} resultados');
            final confidence = _mlPredictor.getConfidence();
            debugPrint('StatisticsService: Confiança do ML: ${(confidence * 100).toStringAsFixed(2)}%');
            
            // Registra a previsão atual para avaliação futura
            if (_mlPredictor.isTrained) {
              try {
                await _performanceTracker.recordPrediction(_mlPredictor);
                debugPrint('StatisticsService: Previsão registrada para avaliação futura');
              } catch (e) {
                debugPrint('StatisticsService: Erro ao registrar previsão: $e');
              }
            }
          } catch (e, stackTrace) {
            debugPrint('StatisticsService: Erro ao treinar ML predictor: $e');
            debugPrint('Stack trace: $stackTrace');
          }
        } else {
          debugPrint('StatisticsService: Poucos resultados (${results.length}), ML não será treinado');
        }
      } else {
        debugPrint('StatisticsService: Nenhum resultado recebido da API');
        // Se não conseguiu carregar resultados, mantém os dados anteriores ou usa defaults
        if (_historicalResults.isEmpty) {
          debugPrint('StatisticsService: Usando dados padrão (sem resultados anteriores)');
          _frequencyMap = Map.from(_defaultFrequencyMap);
        } else {
          debugPrint('StatisticsService: Mantendo ${_historicalResults.length} resultados anteriores');
        }
      }
    } catch (e, stackTrace) {
      debugPrint('StatisticsService: Erro ao carregar estatísticas: $e');
      debugPrint('Stack trace: $stackTrace');
      // Em caso de erro, mantém os dados anteriores se existirem
      // Caso contrário, usa os defaults
      if (_historicalResults.isEmpty) {
        debugPrint('StatisticsService: Usando dados padrão devido a erro');
        _frequencyMap = Map.from(_defaultFrequencyMap);
      } else {
        debugPrint('StatisticsService: Mantendo ${_historicalResults.length} resultados anteriores após erro');
      }
    } finally {
      _isLoadingFromApi = false;
      debugPrint('StatisticsService: Carregamento finalizado');
    }
  }

  /// Calcula frequências dos números baseado em uma lista de resultados
  Map<int, int> _calculateFrequenciesFromResults(
      List<LotteryResult> results) {
    final frequencyMap = <int, int>{};

    for (int i = 1; i <= 25; i++) {
      frequencyMap[i] = 0;
    }

    for (final result in results) {
      for (final number in result.drawnNumbers) {
        if (number >= 1 && number <= 25) {
          frequencyMap[number] = (frequencyMap[number] ?? 0) + 1;
        }
      }
    }

    if (results.isEmpty) {
      return Map.from(_defaultFrequencyMap);
    }

    return frequencyMap;
  }

  /// Retorna se está carregando dados da API
  bool get isLoading => _isLoadingFromApi;

  /// Retorna se está usando dados da API ou dados estáticos
  bool get isUsingApiData => _frequencyMap != _defaultFrequencyMap;

  /// Retorna a lista de estatísticas ordenadas por frequência (maior para menor)
  List<NumberStatistics> getStatisticsSortedByFrequency() {
    final stats = _frequencyMap.entries
        .map((entry) => NumberStatistics(
              number: entry.key,
              frequency: entry.value,
            ))
        .toList();

    stats.sort((a, b) => b.frequency.compareTo(a.frequency));
    return stats;
  }

  /// Retorna os N números mais sorteados
  List<int> getTopNumbers(int quantity) {
    final sorted = getStatisticsSortedByFrequency();
    return sorted.take(quantity).map((stat) => stat.number).toList();
  }

  /// Retorna a frequência de um número específico
  int getFrequency(int number) {
    return _frequencyMap[number] ?? 0;
  }

  /// Retorna todas as estatísticas como mapa
  Map<int, int> getAllStatistics() {
    return Map.unmodifiable(_frequencyMap);
  }

  /// Retorna análise de gaps dos resultados históricos
  Map<int, int> getGapFrequency() {
    if (_historicalResults.isEmpty) return {};
    
    // Tenta obter do cache (síncrono para manter compatibilidade)
    // Em uma implementação futura, isso pode ser assíncrono
    return _gapAnalyzer.analyzeGapFrequencyFromResults(_historicalResults);
  }
  
  /// Retorna análise de gaps dos resultados históricos (versão assíncrona com cache)
  Future<Map<int, int>> getGapFrequencyAsync() async {
    if (_historicalResults.isEmpty) return {};
    
    final cached = await _cacheService.getCachedGapFrequency(_historicalResults);
    if (cached != null) {
      return cached;
    }
    
    final result = _gapAnalyzer.analyzeGapFrequencyFromResults(_historicalResults);
    await _cacheService.cacheGapFrequency(result, _historicalResults);
    return result;
  }

  /// Retorna análise de posições dos resultados históricos
  Map<int, Map<int, int>> getPositionFrequency() {
    if (_historicalResults.isEmpty) return {};
    return _positionAnalyzer
        .analyzePositionFrequencyFromResults(_historicalResults);
  }
  
  /// Retorna análise de posições dos resultados históricos (versão assíncrona com cache)
  Future<Map<int, Map<int, int>>> getPositionFrequencyAsync() async {
    if (_historicalResults.isEmpty) return {};
    
    final cached = await _cacheService.getCachedPositionFrequency(_historicalResults);
    if (cached != null) {
      return cached;
    }
    
    final result = _positionAnalyzer.analyzePositionFrequencyFromResults(_historicalResults);
    await _cacheService.cachePositionFrequency(result, _historicalResults);
    return result;
  }

  /// Retorna os resultados históricos carregados
  List<LotteryResult> get historicalResults => List.unmodifiable(_historicalResults);

  /// Retorna análise de padrões dos resultados históricos
  Map<PatternType, List<Pattern>> getPatterns() {
    if (_historicalResults.isEmpty) {
      // Retorna mapa vazio com todas as chaves para que o UI saiba que não há dados
      return {
        PatternType.sequence: [],
        PatternType.cluster: [],
        PatternType.pair: [],
      };
    }
    return _patternAnalyzer.analyzeAllPatterns(_historicalResults);
  }

  /// Retorna o predictor ML
  MLPredictor get mlPredictor => _mlPredictor;

  /// Retorna o analisador de tendências
  TrendAnalyzer get trendAnalyzer => _trendAnalyzer;

  /// Retorna o analisador de correlação
  CorrelationAnalyzer get correlationAnalyzer => _correlationAnalyzer;

  /// Retorna o preditor de padrões
  PatternPredictor get patternPredictor => _patternPredictor;

  /// Retorna o tracker de performance do ML
  MLPerformanceTracker get performanceTracker => _performanceTracker;
}
