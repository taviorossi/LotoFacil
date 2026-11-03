import 'dart:async' as async;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/lottery_result.dart';
import '../exceptions/api_exception.dart';
import 'api_cache_service.dart';

class LotteryApiService {
  static const String _baseUrl =
      'https://servicebus2.caixa.gov.br/portaldeloterias/api/lotofacil';

  /// Contests downloaded at once when filling gaps in the cache.
  static const int _parallelFetches = 6;

  final ApiCacheService _cacheService;
  final http.Client _client;
  final Future<bool> Function() _isOnline;

  LotteryApiService({
    ApiCacheService? cache,
    http.Client? client,
    Future<bool> Function()? isOnline,
  })  : _cacheService = cache ?? ApiCacheService(),
        _client = client ?? http.Client(),
        _isOnline = isOnline ?? _checkConnectivity;

  static Future<bool> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  /// The latest draw. Served from cache until the next draw's result can
  /// exist; [forceRefresh] (pull-to-refresh, "sync") always asks the API.
  /// Offline or on failure, the last cached result is returned if any.
  Future<LotteryResult?> getLatestResult({int retries = 3, bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _cacheService.getCachedLatestResult();
      if (cached != null) return cached;
    }

    final stale = await _cacheService.getCachedLatestResult(allowStale: true);
    if (!await _isOnline()) {
      if (stale != null) return stale;
      throw NetworkException('Sem conexão com a internet');
    }

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response = await _client
            .get(Uri.parse(_baseUrl))
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          try {
            final result = LotteryResult.fromJson(json.decode(utf8.decode(response.bodyBytes)));
            if (result.number > 0 && result.drawnNumbers.length >= 15) {
              await _cacheService.cacheLatestResult(result);
              return result;
            }
            throw ApiException('Resultado inválido recebido', response.statusCode);
          } on FormatException {
            throw ApiException('Erro ao processar resposta', response.statusCode);
          }
        } else if (response.statusCode >= 400) {
          throw ApiException('Erro ao buscar dados', response.statusCode);
        }
      } on async.TimeoutException {
        if (attempt == retries - 1) {
          if (stale != null) return stale;
          throw NetworkException('Tempo de conexão esgotado. Verifique sua internet.');
        }
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } catch (e) {
        if (attempt == retries - 1) {
          if (stale != null) return stale;
          if (e is ApiException) rethrow;
          throw NetworkException('Erro ao buscar dados');
        }
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }
    return stale;
  }

  /// One contest: from cache when final (past draws never change), else the
  /// API. Offline, any cached copy is returned.
  Future<LotteryResult?> getResultByNumber(int contestNumber, {int retries = 2}) async {
    final cached = await _cacheService.getCachedResult(contestNumber);
    if (cached != null) return cached;

    if (!await _isOnline()) {
      return _cacheService.getCachedResult(contestNumber, allowStale: true);
    }

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response = await _client
            .get(Uri.parse('$_baseUrl/$contestNumber'))
            .timeout(const Duration(seconds: 20));

        if (response.statusCode == 200) {
          try {
            final result = LotteryResult.fromJson(json.decode(utf8.decode(response.bodyBytes)));
            if (result.number > 0 && result.drawnNumbers.length >= 15) {
              await _cacheService.cacheResult(result);
              return result;
            }
          } on FormatException {
            return null;
          }
        }
      } on async.TimeoutException {
        if (attempt == retries - 1) break;
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } catch (_) {
        if (attempt == retries - 1) break;
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }
    return _cacheService.getCachedResult(contestNumber, allowStale: true);
  }

  /// The latest [limit] draws, newest first. Cached contests cost nothing;
  /// missing ones are downloaded a few at a time. Stops early when a whole
  /// batch fails (offline or API trouble) and returns what it has.
  Future<List<LotteryResult>> getRecentResults({int limit = 100, bool forceRefresh = false}) async {
    final LotteryResult? latest;
    try {
      latest = await getLatestResult(forceRefresh: forceRefresh);
    } catch (e) {
      debugPrint('LotteryApiService: Erro ao buscar último resultado: $e');
      return [];
    }
    if (latest == null) return [];

    final results = <LotteryResult>[latest];
    final wanted = [
      for (var n = latest.number - 1; n > latest.number - limit.clamp(1, 100) && n > 0; n--) n,
    ];

    for (var i = 0; i < wanted.length; i += _parallelFetches) {
      final batch = wanted.sublist(i, (i + _parallelFetches).clamp(0, wanted.length));
      final fetched = await Future.wait(batch.map((n) async {
        try {
          return await getResultByNumber(n);
        } catch (e) {
          debugPrint('LotteryApiService: Erro ao buscar resultado $n: $e');
          return null;
        }
      }));
      final ok = fetched.whereType<LotteryResult>().toList();
      results.addAll(ok);
      if (ok.isEmpty) break;
    }
    return results;
  }
}
