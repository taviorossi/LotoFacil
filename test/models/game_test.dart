import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/models/generation_strategy.dart';

void main() {
  group('Game.fromJson', () {
    Map<String, dynamic> json(int strategyIndex) => {
          'numbers': List.generate(15, (i) => i + 1),
          'createdAt': '2025-01-01T00:00:00.000',
          'generationStrategy': strategyIndex,
        };

    test('keeps the strategies that still exist (stored by index)', () {
      expect(Game.fromJson(json(0)).generationStrategy, GenerationStrategy.conservative);
      expect(Game.fromJson(json(3)).generationStrategy, GenerationStrategy.coverage);
    });

    test('games saved with the removed ML/genetic strategies load without one', () {
      expect(Game.fromJson(json(4)).generationStrategy, isNull);
      expect(Game.fromJson(json(5)).generationStrategy, isNull);
      expect(Game.fromJson(json(5)).numbers.length, 15);
    });
  });
}
