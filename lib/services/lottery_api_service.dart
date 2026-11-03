import 'dart:async';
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
  final ApiCacheService _cacheService = ApiCacheService();

  Future<bool> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<LotteryResult?> getLatestResult({int retries = 3}) async {
    // Tenta obter do cache primeiro
    final cachedResult = await _cacheService.getCachedLatestResult();
    if (cachedResult != null) {
      return cachedResult;
    }

    if (!await _checkConnectivity()) {
      throw NetworkException('Sem conexão com a internet');
    }

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final url = Uri.parse(_baseUrl);
        final response = await http.get(url).timeout(
              const Duration(seconds: 30),
            );

        if (response.statusCode == 200) {
          try {
            final jsonData = json.decode(utf8.decode(response.bodyBytes));
            final result = LotteryResult.fromJson(jsonData);

            if (result.number > 0 && result.drawnNumbers.length >= 15) {
              // Salva no cache
              await _cacheService.cacheLatestResult(result);
              return result;
            } else {
              throw ApiException(
                  'Resultado inválido recebido', response.statusCode);
            }
          } on FormatException {
            throw ApiException(
                'Erro ao processar resposta', response.statusCode);
          }
        } else if (response.statusCode >= 400) {
          throw ApiException('Erro ao buscar dados', response.statusCode);
        }
      } on TimeoutException {
        if (attempt == retries - 1) {
          throw NetworkException(
              'Tempo de conexão esgotado. Verifique sua internet.');
        }
        final delay = Duration(seconds: (attempt + 1) * 2);
        await Future.delayed(delay);
      } on http.ClientException {
        if (attempt == retries - 1) {
          throw NetworkException('Erro de conexão');
        }
        await Future.delayed(Duration(seconds: attempt + 1));
      } catch (e) {
        if (attempt == retries - 1) {
          if (e is ApiException) rethrow;
          if (e is NetworkException) rethrow;
          throw NetworkException('Erro ao buscar dados');
        }
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }
    return null;
  }

  Future<LotteryResult?> getResultByNumber(int contestNumber,
      {int retries = 2}) async {
    // Tenta obter do cache primeiro
    final cachedResult = await _cacheService.getCachedResult(contestNumber);
    if (cachedResult != null) {
      return cachedResult;
    }

    if (!await _checkConnectivity()) {
      return null;
    }

    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final url = Uri.parse('$_baseUrl/$contestNumber');
        final response = await http.get(url).timeout(
              const Duration(seconds: 20),
            );

        if (response.statusCode == 200) {
          try {
            final jsonData = json.decode(utf8.decode(response.bodyBytes));
            final result = LotteryResult.fromJson(jsonData);
            if (result.number > 0 && result.drawnNumbers.length >= 15) {
              // Salva no cache
              await _cacheService.cacheResult(result);
              return result;
            }
          } on FormatException {
            return null;
          }
        }
      } on TimeoutException {
        if (attempt == retries - 1) return null;
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } catch (_) {
        if (attempt == retries - 1) return null;
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }
    return null;
  }

  Future<List<LotteryResult>> getRecentResults({int limit = 100}) async {
    final results = <LotteryResult>[];

    try {
      final latest = await getLatestResult();
      if (latest != null) {
        results.add(latest);
        final maxFetch = limit > 100 ? 100 : limit;
        int consecutiveFailures = 0;

        for (int i = 1; i < maxFetch; i++) {
          try {
            final previous = await getResultByNumber(latest.number - i);
            if (previous != null &&
                previous.number > 0 &&
                previous.drawnNumbers.length >= 15) {
              results.add(previous);
              consecutiveFailures = 0;
            } else {
              consecutiveFailures++;
              if (consecutiveFailures >= 3) {
                break;
              }
            }
          } catch (e) {
            // Log erro mas continua tentando outros resultados
            debugPrint(
                'LotteryApiService: Erro ao buscar resultado ${latest.number - i}: $e');
            consecutiveFailures++;
            if (consecutiveFailures >= 3) {
              break;
            }
          }
        }
      }
    } catch (e, stackTrace) {
      // Em vez de relançar, loga o erro e retorna resultados parciais
      // Isso evita que o app trave se houver problema na API
      debugPrint('LotteryApiService: Erro ao buscar último resultado: $e');
      debugPrint('Stack trace: $stackTrace');
      // Retorna lista vazia ou resultados parciais já obtidos
      // O app pode funcionar sem dados completos da API
    }

    return results;
  }
}
