import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotofacil/models/lottery_result.dart';
import 'package:lotofacil/services/api_cache_service.dart';
import 'package:lotofacil/services/lottery_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contest 3500 was drawn on Monday 2025-10-27; one contest per day back.
DateTime drawDate(int contest) => DateTime(2025, 10, 27).subtract(Duration(days: 3500 - contest));

LotteryResult result(int contest) => LotteryResult(
      number: contest,
      date: drawDate(contest),
      drawnNumbers: List.generate(15, (i) => i + 1),
    );

Map<String, dynamic> apiJson(int contest) {
  final d = drawDate(contest);
  return {
    'numero': contest,
    'dataApuracao': '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}',
    'listaDezenas': [for (var i = 1; i <= 15; i++) i.toString().padLeft(2, '0')],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late int requests;
  late ApiCacheService cache;

  /// Serves the latest contest [latest] and any older one.
  MockClient api(int latest) => MockClient((req) async {
        requests++;
        final last = req.url.pathSegments.last;
        final contest = last == 'lotofacil' ? latest : int.parse(last);
        return http.Response(json.encode(apiJson(contest)), 200);
      });

  LotteryApiService service({int latest = 3500, bool online = true}) => LotteryApiService(
        cache: cache,
        client: api(latest),
        isOnline: () async => online,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2025, 10, 28, 10); // Tuesday morning, day after 3500.
    requests = 0;
    cache = ApiCacheService(now: () => now);
  });

  group('ApiCacheService', () {
    test('final results are kept for good', () async {
      now = DateTime(2025, 9, 1);
      await cache.cacheResult(result(3400));
      now = DateTime(2026, 1, 1);
      expect(await cache.getCachedResult(3400), isNotNull);
    });

    test('a result from last night is refetched after an hour', () async {
      now = DateTime(2025, 10, 27, 21);
      await cache.cacheResult(result(3500));
      now = DateTime(2025, 10, 27, 21, 30);
      expect(await cache.getCachedResult(3500), isNotNull);
      now = DateTime(2025, 10, 27, 23);
      expect(await cache.getCachedResult(3500), isNull);
      expect(await cache.getCachedResult(3500, allowStale: true), isNotNull);
    });

    test('latest result stays fresh until the next draw is due', () async {
      now = DateTime(2025, 10, 27, 21);
      await cache.cacheLatestResult(result(3500));
      now = DateTime(2025, 10, 28, 18); // Tuesday, before the 20:00 draw.
      expect(await cache.getCachedLatestResult(), isNotNull);
      now = DateTime(2025, 10, 28, 22, 30); // Tuesday's result may be out.
      expect(await cache.getCachedLatestResult(), isNull);
    });
  });

  group('LotteryApiService', () {
    test('with everything cached, loading 100 draws makes no request', () async {
      for (var c = 3401; c < 3500; c++) {
        await cache.cacheResult(result(c));
      }
      await cache.cacheLatestResult(result(3500));
      final results = await service().getRecentResults();
      expect(results.length, 100);
      expect(requests, 0);
    });

    test('downloads only the contests missing from the cache, newest first', () async {
      for (var c = 3401; c < 3490; c++) {
        await cache.cacheResult(result(c));
      }
      final results = await service().getRecentResults();
      expect(results.map((r) => r.number).take(3), [3500, 3499, 3498]);
      expect(results.length, 100);
      expect(requests, 11); // latest + 3490..3499
    });

    test('pull-to-refresh asks the API even with a fresh latest', () async {
      await cache.cacheLatestResult(result(3500));
      await service(latest: 3501).getLatestResult(forceRefresh: true);
      expect(requests, 1);
    });

    test('offline, the cached draws are still served', () async {
      now = DateTime(2025, 10, 1);
      await cache.cacheLatestResult(result(3480));
      for (var c = 3450; c < 3480; c++) {
        await cache.cacheResult(result(c));
      }
      now = DateTime(2025, 10, 28, 10);
      final results = await service(online: false).getRecentResults();
      expect(results.first.number, 3480);
      expect(results.length, 31);
      expect(requests, 0);
    });
  });
}
