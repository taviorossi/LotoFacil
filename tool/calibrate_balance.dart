// One-shot calibration tool. Fetches recent Lotofácil contests from Caixa
// and prints the p5..p95 windows of the metrics tracked in
// `lib/models/balance_criteria.dart`. Use to refresh defaults.
//
// Usage:
//   dart run tool/calibrate_balance.dart [count]
// Default count = 2000.

import 'dart:convert';
import 'dart:io';

const _base = 'https://servicebus2.caixa.gov.br/portaldeloterias/api/lotofacil';
const _primes = <int>{2, 3, 5, 7, 11, 13, 17, 19, 23};
const _fib = <int>{1, 2, 3, 5, 8, 13, 21};

Future<Map<String, dynamic>> _fetch(HttpClient client, int? n) async {
  final uri = Uri.parse(n == null ? _base : '$_base/$n');
  final req = await client.getUrl(uri);
  req.headers.set(HttpHeaders.userAgentHeader, 'lotofacil-calibration/1.0');
  final resp = await req.close().timeout(const Duration(seconds: 30));
  if (resp.statusCode != 200) {
    throw HttpException('status ${resp.statusCode}', uri: uri);
  }
  final body = await resp.transform(utf8.decoder).join();
  return json.decode(body) as Map<String, dynamic>;
}

List<int> _parseNumbers(Map<String, dynamic> d) {
  final field = d['listaDezenas'] ?? d['dezenas'];
  if (field is List) {
    return field
        .map((e) => int.tryParse(e.toString()) ?? 0)
        .where((n) => n >= 1 && n <= 25)
        .toList()
      ..sort();
  }
  return [];
}

int _longestConsecutiveRun(List<int> sorted) {
  var longest = 1;
  var run = 1;
  for (var i = 1; i < sorted.length; i++) {
    if (sorted[i] == sorted[i - 1] + 1) {
      run++;
      if (run > longest) longest = run;
    } else {
      run = 1;
    }
  }
  return longest;
}

Map<int, num> _pcts(List<num> values, List<int> ps) {
  final s = List<num>.from(values)..sort();
  final out = <int, num>{};
  if (s.isEmpty) {
    for (final p in ps) {
      out[p] = 0;
    }
    return out;
  }
  for (final p in ps) {
    final idx = ((p / 100) * (s.length - 1)).round().clamp(0, s.length - 1);
    out[p] = s[idx];
  }
  return out;
}

Future<void> main(List<String> args) async {
  final n = args.isNotEmpty ? int.parse(args.first) : 2000;
  final client = HttpClient();

  stderr.writeln('Fetching latest contest...');
  final latest = await _fetch(client, null);
  final top = (latest['numero'] as num).toInt();
  stderr.writeln('latest=$top, sampling $n most recent');

  final results = <int, List<int>>{};
  const concurrency = 16;
  final contests = [for (var i = 0; i < n; i++) top - i].where((c) => c > 0).toList();

  // Simple worker pool.
  final queue = List<int>.from(contests);
  Future<void> worker() async {
    while (queue.isNotEmpty) {
      final c = queue.removeLast();
      try {
        final d = await _fetch(client, c);
        final nums = _parseNumbers(d);
        if (nums.length == 15) results[c] = nums;
      } catch (_) {
        // tolerate occasional 429/timeout
      }
    }
  }

  await Future.wait(List.generate(concurrency, (_) => worker()));
  client.close();

  final sorted = results.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  stderr.writeln('fetched ${sorted.length} valid contests');

  final oddDiffs = <int>[];
  final sums = <int>[];
  final primes = <int>[];
  final fibs = <int>[];
  final runs = <int>[];
  final repeats = <int>[];

  for (var i = 0; i < sorted.length; i++) {
    final nums = sorted[i].value;
    final odd = nums.where((x) => x.isOdd).length;
    oddDiffs.add((odd - (nums.length - odd)).abs());
    sums.add(nums.reduce((a, b) => a + b));
    primes.add(nums.where(_primes.contains).length);
    fibs.add(nums.where(_fib.contains).length);
    runs.add(_longestConsecutiveRun(nums));
    if (i > 0) {
      final prev = sorted[i - 1].value.toSet();
      repeats.add(nums.where(prev.contains).length);
    }
  }

  void report(String name, List<int> v) {
    final p = _pcts(v.cast<num>(), [5, 25, 50, 75, 95]);
    final mean = v.fold<num>(0, (a, b) => a + b) / v.length;
    stdout.writeln('$name: mean=${mean.toStringAsFixed(2)}  '
        'p5=${p[5]} p25=${p[25]} p50=${p[50]} p75=${p[75]} p95=${p[95]}');
  }

  stdout.writeln('\nsample size: ${sorted.length}');
  report('odd/even |diff|', oddDiffs);
  report('sum            ', sums);
  report('prime count    ', primes);
  report('fib count      ', fibs);
  report('max consec run ', runs);
  report('repeats vs prev', repeats);
  stdout.writeln('\nRecommended BalanceCriteria (p5..p95 windows):');
  final ps = _pcts(sums.cast<num>(), [5, 95]);
  stdout.writeln('  maxOddEvenDiff        = ${_pcts(oddDiffs.cast<num>(), [95])[95]}');
  stdout.writeln('  sum range (15 nums)   = [${ps[5]}, ${ps[95]}]');
  stdout.writeln('  prime count           = [${_pcts(primes.cast<num>(), [5])[5]}, '
      '${_pcts(primes.cast<num>(), [95])[95]}]');
  stdout.writeln('  fibonacci count       = [${_pcts(fibs.cast<num>(), [5])[5]}, '
      '${_pcts(fibs.cast<num>(), [95])[95]}]');
  stdout.writeln('  repeats from latest   = [${_pcts(repeats.cast<num>(), [5])[5]}, '
      '${_pcts(repeats.cast<num>(), [95])[95]}]');
  stdout.writeln('  maxConsecutiveRun     = ${_pcts(runs.cast<num>(), [95])[95]}');
}
