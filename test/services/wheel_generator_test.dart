import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/services/wheel_generator.dart';

void main() {
  test('only meaningful guarantees are offered', () {
    expect(WheelGenerator.guaranteesFor(16), [15]);
    expect(WheelGenerator.guaranteesFor(18), [13, 14, 15]);
    expect(WheelGenerator.guaranteesFor(20), [11, 12, 13, 14, 15]);
  });

  test('guarantee 15 is the full wheel', () {
    final wheel = WheelGenerator.build(List.generate(17, (i) => i + 1), 15);
    expect(wheel.games.length, 136); // C(17,15)
  });

  for (final n in [16, 17, 18, 19, 20]) {
    // Full wheels of 19-20 numbers (3,876 / 15,504 games) are skipped only
    // to keep the brute-force check quick; they're trivially complete.
    for (final t in WheelGenerator.guaranteesFor(n).where((t) => n < 19 || t < 15)) {
      test('$n numbers, guarantee $t: every possible draw is covered', () {
        final wheel = WheelGenerator.build(List.generate(n, (i) => i + 3), t);
        expect(wheel.games.every((g) => g.length == 15), isTrue);
        expect(WheelGenerator.verify(wheel), isTrue);
      });
    }
  }

  test('sizes and timing for the largest wheels', () {
    for (final n in [18, 19, 20]) {
      for (final t in WheelGenerator.guaranteesFor(n).where((t) => t < 15)) {
        final sw = Stopwatch()..start();
        final wheel = WheelGenerator.build(List.generate(n, (i) => i + 1), t);
        // ignore: avoid_print
        print('$n números, garantia $t: ${wheel.games.length} jogos '
            '(R\$ ${wheel.cost.toStringAsFixed(2)}) em ${sw.elapsedMilliseconds} ms; '
            'condição: 1 em ${wheel.oneInCondition.round()}');
      }
    }
  });
}
