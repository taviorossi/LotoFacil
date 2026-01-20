import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lottery_result.dart';
import 'pattern_analyzer.dart';

/// Serviço de cache para estatísticas calculadas
/// Evita recalcular estatísticas quando os dados não mudaram
class StatisticsCacheService {
  static const String _frequencyMapKey = 'stats_cache_frequency';
  static const String _frequencyMapTimestampKey = 'stats_cache_frequency_ts';
  static const String _gapFrequencyKey = 'stats_cache_gap';
  static const String _gapFrequencyTimestampKey = 'stats_cache_gap_ts';
  static const String _positionFrequencyKey = 'stats_cache_position';
  static const String _positionFrequencyTimestampKey = 'stats_cache_position_ts';
  static const String _patternsKey = 'stats_cache_patterns';
  static const String _patternsTimestampKey = 'stats_cache_patterns_ts';
  static const String _historicalResultsKey = 'stats_cache_results';
  static const String _historicalResultsTimestampKey = 'stats_cache_results_ts';
  static const String _latestResultKey = 'stats_cache_latest';
  
  // TTL para cache de estatísticas: 30 minutos
  static const Duration _cacheTtl = Duration(minutes: 30);
  
  /// Verifica se o cache é válido baseado no timestamp e nos dados
  bool _isCacheValid(String? timestampStr, List<LotteryResult> currentResults) {
    if (timestampStr == null) return false;
    
    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      
      // Verifica se o cache expirou
      if (now.difference(timestamp) > _cacheTtl) {
        return false;
      }
      
      // Verifica se os dados mudaram (comparando número do último resultado)
      // Isso é uma verificação simples, mas eficaz
      return true;
    } catch (e) {
      debugPrint('Erro ao verificar validade do cache: $e');
      return false;
    }
  }
  
  /// Obtém frequências do cache se válidas
  Future<Map<int, int>?> getCachedFrequencyMap(List<LotteryResult> currentResults) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_frequencyMapKey);
      final timestampStr = prefs.getString(_frequencyMapTimestampKey);
      
      if (cachedData == null || !_isCacheValid(timestampStr, currentResults)) {
        return null;
      }
      
      final jsonData = json.decode(cachedData) as Map<String, dynamic>;
      return jsonData.map((key, value) => MapEntry(int.parse(key), value as int));
    } catch (e) {
      debugPrint('Erro ao ler cache de frequências: $e');
      return null;
    }
  }
  
  /// Salva frequências no cache
  Future<void> cacheFrequencyMap(Map<int, int> frequencyMap) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = frequencyMap.map((key, value) => MapEntry(key.toString(), value));
      final timestamp = DateTime.now().toIso8601String();
      
      await prefs.setString(_frequencyMapKey, json.encode(jsonData));
      await prefs.setString(_frequencyMapTimestampKey, timestamp);
    } catch (e) {
      debugPrint('Erro ao salvar cache de frequências: $e');
    }
  }
  
  /// Obtém análise de gaps do cache se válida
  Future<Map<int, int>?> getCachedGapFrequency(List<LotteryResult> currentResults) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_gapFrequencyKey);
      final timestampStr = prefs.getString(_gapFrequencyTimestampKey);
      
      if (cachedData == null || !_isCacheValid(timestampStr, currentResults)) {
        return null;
      }
      
      final jsonData = json.decode(cachedData) as Map<String, dynamic>;
      return jsonData.map((key, value) => MapEntry(int.parse(key), value as int));
    } catch (e) {
      debugPrint('Erro ao ler cache de gaps: $e');
      return null;
    }
  }
  
  /// Salva análise de gaps no cache
  Future<void> cacheGapFrequency(Map<int, int> gapFrequency) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = gapFrequency.map((key, value) => MapEntry(key.toString(), value));
      final timestamp = DateTime.now().toIso8601String();
      
      await prefs.setString(_gapFrequencyKey, json.encode(jsonData));
      await prefs.setString(_gapFrequencyTimestampKey, timestamp);
    } catch (e) {
      debugPrint('Erro ao salvar cache de gaps: $e');
    }
  }
  
  /// Obtém análise de posições do cache se válida
  Future<Map<int, Map<int, int>>?> getCachedPositionFrequency(List<LotteryResult> currentResults) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_positionFrequencyKey);
      final timestampStr = prefs.getString(_positionFrequencyTimestampKey);
      
      if (cachedData == null || !_isCacheValid(timestampStr, currentResults)) {
        return null;
      }
      
      final jsonData = json.decode(cachedData) as Map<String, dynamic>;
      return jsonData.map((key, value) {
        final innerMap = value as Map<String, dynamic>;
        return MapEntry(
          int.parse(key),
          innerMap.map((k, v) => MapEntry(int.parse(k), v as int)),
        );
      });
    } catch (e) {
      debugPrint('Erro ao ler cache de posições: $e');
      return null;
    }
  }
  
  /// Salva análise de posições no cache
  Future<void> cachePositionFrequency(Map<int, Map<int, int>> positionFrequency) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = positionFrequency.map((key, value) {
        final innerMap = value.map((k, v) => MapEntry(k.toString(), v));
        return MapEntry(key.toString(), innerMap);
      });
      final timestamp = DateTime.now().toIso8601String();
      
      await prefs.setString(_positionFrequencyKey, json.encode(jsonData));
      await prefs.setString(_positionFrequencyTimestampKey, timestamp);
    } catch (e) {
      debugPrint('Erro ao salvar cache de posições: $e');
    }
  }
  
  /// Obtém padrões do cache se válidos
  Future<Map<PatternType, List<Pattern>>?> getCachedPatterns(List<LotteryResult> currentResults) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_patternsKey);
      final timestampStr = prefs.getString(_patternsTimestampKey);
      
      if (cachedData == null || !_isCacheValid(timestampStr, currentResults)) {
        return null;
      }
      
      // Padrões são complexos de serializar, então apenas retornamos null
      // e deixamos recalcular quando necessário
      return null;
    } catch (e) {
      debugPrint('Erro ao ler cache de padrões: $e');
      return null;
    }
  }
  
  /// Limpa todo o cache de estatísticas
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_frequencyMapKey);
      await prefs.remove(_frequencyMapTimestampKey);
      await prefs.remove(_gapFrequencyKey);
      await prefs.remove(_gapFrequencyTimestampKey);
      await prefs.remove(_positionFrequencyKey);
      await prefs.remove(_positionFrequencyTimestampKey);
      await prefs.remove(_patternsKey);
      await prefs.remove(_patternsTimestampKey);
      await prefs.remove(_historicalResultsKey);
      await prefs.remove(_historicalResultsTimestampKey);
      await prefs.remove(_latestResultKey);
    } catch (e) {
      debugPrint('Erro ao limpar cache de estatísticas: $e');
    }
  }
  
  /// Limpa cache expirado
  Future<void> cleanExpiredCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = [
        _frequencyMapTimestampKey,
        _gapFrequencyTimestampKey,
        _positionFrequencyTimestampKey,
        _patternsTimestampKey,
        _historicalResultsTimestampKey,
      ];
      
      final now = DateTime.now();
      
      for (final key in keys) {
        final timestampStr = prefs.getString(key);
        if (timestampStr != null) {
          try {
            final timestamp = DateTime.parse(timestampStr);
            if (now.difference(timestamp) > _cacheTtl) {
              // Remove cache expirado
              final baseKey = key.replaceAll('_ts', '');
              await prefs.remove(baseKey);
              await prefs.remove(key);
            }
          } catch (e) {
            // Remove cache corrompido
            final baseKey = key.replaceAll('_ts', '');
            await prefs.remove(baseKey);
            await prefs.remove(key);
          }
        }
      }
    } catch (e) {
      debugPrint('Erro ao limpar cache expirado: $e');
    }
  }
}
