import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lottery_result.dart';

/// Serviço de cache inteligente para resultados da API
/// Implementa TTL (Time To Live) e invalidação automática
class ApiCacheService {
  static const String _cachePrefix = 'api_cache_';
  static const String _cacheTimestampPrefix = 'api_cache_ts_';
  static const String _latestResultKey = 'api_cache_latest';
  static const String _latestResultTimestampKey = 'api_cache_latest_ts';
  
  // TTL padrão: 1 hora para resultados individuais, 5 minutos para último resultado
  static const Duration _defaultTtl = Duration(hours: 1);
  static const Duration _latestResultTtl = Duration(minutes: 5);
  
  /// Obtém um resultado do cache se ainda válido
  Future<LotteryResult?> getCachedResult(int contestNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachePrefix$contestNumber';
      final timestampKey = '$_cacheTimestampPrefix$contestNumber';
      
      final cachedData = prefs.getString(cacheKey);
      final timestampStr = prefs.getString(timestampKey);
      
      if (cachedData == null || timestampStr == null) {
        return null;
      }
      
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      
      // Verifica se o cache ainda é válido
      if (now.difference(timestamp) > _defaultTtl) {
        // Cache expirado, remove
        await prefs.remove(cacheKey);
        await prefs.remove(timestampKey);
        return null;
      }
      
      try {
        final jsonData = json.decode(cachedData);
        return LotteryResult.fromJson(jsonData);
      } catch (e) {
        debugPrint('Erro ao decodificar cache: $e');
        // Remove cache corrompido
        await prefs.remove(cacheKey);
        await prefs.remove(timestampKey);
        return null;
      }
    } catch (e) {
      debugPrint('Erro ao ler cache: $e');
      return null;
    }
  }
  
  /// Salva um resultado no cache
  Future<void> cacheResult(LotteryResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachePrefix${result.number}';
      final timestampKey = '$_cacheTimestampPrefix${result.number}';
      
      final jsonData = json.encode(result.toJson());
      final timestamp = DateTime.now().toIso8601String();
      
      await prefs.setString(cacheKey, jsonData);
      await prefs.setString(timestampKey, timestamp);
    } catch (e) {
      debugPrint('Erro ao salvar no cache: $e');
    }
  }
  
  /// Obtém o último resultado do cache se ainda válido
  Future<LotteryResult?> getCachedLatestResult() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_latestResultKey);
      final timestampStr = prefs.getString(_latestResultTimestampKey);
      
      if (cachedData == null || timestampStr == null) {
        return null;
      }
      
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      
      // Verifica se o cache ainda é válido (TTL menor para último resultado)
      if (now.difference(timestamp) > _latestResultTtl) {
        // Cache expirado, remove
        await prefs.remove(_latestResultKey);
        await prefs.remove(_latestResultTimestampKey);
        return null;
      }
      
      try {
        final jsonData = json.decode(cachedData);
        return LotteryResult.fromJson(jsonData);
      } catch (e) {
        debugPrint('Erro ao decodificar cache do último resultado: $e');
        // Remove cache corrompido
        await prefs.remove(_latestResultKey);
        await prefs.remove(_latestResultTimestampKey);
        return null;
      }
    } catch (e) {
      debugPrint('Erro ao ler cache do último resultado: $e');
      return null;
    }
  }
  
  /// Salva o último resultado no cache
  Future<void> cacheLatestResult(LotteryResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = json.encode(result.toJson());
      final timestamp = DateTime.now().toIso8601String();
      
      await prefs.setString(_latestResultKey, jsonData);
      await prefs.setString(_latestResultTimestampKey, timestamp);
      
      // Também salva no cache individual
      await cacheResult(result);
    } catch (e) {
      debugPrint('Erro ao salvar último resultado no cache: $e');
    }
  }
  
  /// Limpa todo o cache
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key.startsWith(_cachePrefix) || 
            key.startsWith(_cacheTimestampPrefix) ||
            key == _latestResultKey ||
            key == _latestResultTimestampKey) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      debugPrint('Erro ao limpar cache: $e');
    }
  }
  
  /// Limpa cache expirado (chamado periodicamente)
  Future<void> cleanExpiredCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final now = DateTime.now();
      
      for (final key in keys) {
        if (key.startsWith(_cacheTimestampPrefix)) {
          final timestampStr = prefs.getString(key);
          if (timestampStr != null) {
            final timestamp = DateTime.parse(timestampStr);
            final ttl = key.contains('latest') ? _latestResultTtl : _defaultTtl;
            
            if (now.difference(timestamp) > ttl) {
              // Remove cache expirado
              final contestNumber = key.replaceAll(_cacheTimestampPrefix, '');
              await prefs.remove('$_cachePrefix$contestNumber');
              await prefs.remove(key);
            }
          }
        } else if (key == _latestResultTimestampKey) {
          final timestampStr = prefs.getString(key);
          if (timestampStr != null) {
            final timestamp = DateTime.parse(timestampStr);
            if (now.difference(timestamp) > _latestResultTtl) {
              await prefs.remove(_latestResultKey);
              await prefs.remove(_latestResultTimestampKey);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Erro ao limpar cache expirado: $e');
    }
  }
  
  /// Obtém estatísticas do cache
  Map<String, dynamic> getCacheStats() {
    // Esta função pode ser expandida para retornar estatísticas úteis
    return {
      'hasCache': false, // Será implementado se necessário
    };
  }
}
