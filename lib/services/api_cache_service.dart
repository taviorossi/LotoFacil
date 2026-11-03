import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lottery_result.dart';
import 'draw_schedule.dart';

/// Cache of draw results in SharedPreferences.
///
/// Past draws never change, so once a result is final (its prize split has
/// been published) it is kept for good — the app then only downloads new
/// contests. The latest result stays fresh until the next draw can have
/// happened, so opening the app between draws needs no network at all.
class ApiCacheService {
  static const String _cachePrefix = 'api_cache_';
  static const String _cacheTimestampPrefix = 'api_cache_ts_';
  static const String _latestResultKey = 'api_cache_latest';
  static const String _latestResultTimestampKey = 'api_cache_latest_ts';

  /// A draw's prize tiers are published the same night; after this long
  /// the result is treated as final and never refetched.
  static const Duration _finalAfter = Duration(hours: 36);

  /// Results that may still change are refetched after this long.
  static const Duration _provisionalTtl = Duration(hours: 1);

  /// How long after a draw's scheduled time its result may take to appear.
  static const Duration _publishDelay = Duration(hours: 2);

  /// Short TTL once a new result could exist but hasn't shown up yet.
  static const Duration _latestRetryTtl = Duration(minutes: 5);

  final DateTime Function() _now;

  ApiCacheService({DateTime Function()? now}) : _now = now ?? DateTime.now;

  bool _isFinal(LotteryResult result) =>
      _now().isAfter(result.date.add(_finalAfter));

  /// Earliest moment a result newer than [latest] can be published.
  DateTime _nextResultTime(LotteryResult latest) {
    final drawDay = latest.date;
    final nextDraw = nextDrawDateTime(
      apiNextDate: latest.nextDrawDate,
      // Evening of the draw day, so the search starts after that draw.
      now: DateTime(drawDay.year, drawDay.month, drawDay.day, 21),
    );
    return nextDraw.add(_publishDelay);
  }

  Future<(LotteryResult, DateTime)?> _read(String key, String tsKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(key);
      final ts = DateTime.tryParse(prefs.getString(tsKey) ?? '');
      if (data == null || ts == null) return null;
      return (LotteryResult.fromJson(json.decode(data)), ts);
    } catch (e) {
      debugPrint('Cache de resultados ilegível ($key): $e');
      return null;
    }
  }

  Future<void> _write(String key, String tsKey, LotteryResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, json.encode(result.toJson()));
      await prefs.setString(tsKey, _now().toIso8601String());
    } catch (e) {
      debugPrint('Erro ao salvar no cache: $e');
    }
  }

  /// A cached contest: always when final, otherwise only while recent.
  /// With [allowStale] (offline), any cached copy is returned.
  Future<LotteryResult?> getCachedResult(int contestNumber, {bool allowStale = false}) async {
    final cached = await _read('$_cachePrefix$contestNumber', '$_cacheTimestampPrefix$contestNumber');
    if (cached == null) return null;
    final (result, savedAt) = cached;
    if (allowStale || _isFinal(result) || _now().difference(savedAt) < _provisionalTtl) {
      return result;
    }
    return null;
  }

  Future<void> cacheResult(LotteryResult result) =>
      _write('$_cachePrefix${result.number}', '$_cacheTimestampPrefix${result.number}', result);

  /// The cached latest result while no newer one can exist yet (before the
  /// next draw's results are due), or within a short TTL after that. With
  /// [allowStale] (offline), any cached copy is returned.
  Future<LotteryResult?> getCachedLatestResult({bool allowStale = false}) async {
    final cached = await _read(_latestResultKey, _latestResultTimestampKey);
    if (cached == null) return null;
    final (result, savedAt) = cached;
    final now = _now();
    if (allowStale ||
        now.isBefore(_nextResultTime(result)) ||
        now.difference(savedAt) < _latestRetryTtl) {
      return result;
    }
    return null;
  }

  Future<void> cacheLatestResult(LotteryResult result) async {
    await _write(_latestResultKey, _latestResultTimestampKey, result);
    await cacheResult(result);
  }
}
