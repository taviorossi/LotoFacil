import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/exceptions/game_exception.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/models/lottery_result.dart';
import 'package:lotofacil/providers/game_provider.dart';
import 'package:lotofacil/services/compression_service.dart';
import 'package:lotofacil/services/lotofacil_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GameProvider> newProvider([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final provider =
      GameProvider(service: LotofacilService(random: Random(7)));
  // Let the async initial load finish.
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GameProvider generation', () {
    test('keeps generating 20-number games as the saved list grows', () async {
      final provider = await newProvider();
      expect(provider.setQuantity(20), isTrue);
      for (var i = 0; i < 40; i++) {
        provider.generateGame();
      }
      expect(provider.generatedGames.length, 40);
    });

    test('batch returns exactly the games it added, all distinct', () async {
      final provider = await newProvider();
      provider.generateGame();
      final batch = provider.generateMultipleGames(10);
      expect(batch.length, 10);
      expect(provider.generatedGames.length, 11);
      expect(provider.generatedGames.sublist(1), batch);
      final keys = provider.generatedGames.map((g) => g.formattedNumbers).toSet();
      expect(keys.length, 11);
    });

    test('with 13 fixed numbers only exact repeats are blocked', () async {
      final provider = await newProvider();
      for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]) {
        provider.toggleFixedNumber(n);
      }
      provider.generateGame();
      provider.generateGame();
      expect(provider.generatedGames.length, 2);
    });

    test('throws a typed error when no distinct game is left', () async {
      final provider = await newProvider();
      // 15 fixed numbers: exactly one possible game.
      for (var n = 1; n <= 15; n++) {
        provider.toggleFixedNumber(n);
      }
      provider.generateGame();
      expect(
        () => provider.generateGame(),
        throwsA(isA<GameGenerationException>().having(
            (e) => e.code, 'code', GameGenerationError.tooSimilar)),
      );
    });
  });

  group('GameProvider filters', () {
    test('quantity cannot drop below the fixed count', () async {
      final provider = await newProvider();
      provider.setQuantity(18);
      for (var n = 1; n <= 17; n++) {
        provider.toggleFixedNumber(n);
      }
      expect(provider.setQuantity(15), isFalse);
      expect(provider.quantity, 18);
    });

    test('quantity is restored after restart', () async {
      final first = await newProvider();
      first.setQuantity(19);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('game_quantity'), 19);
    });

    test('excluded numbers are capped at 25 - quantity', () async {
      final provider = await newProvider();
      for (var n = 1; n <= 10; n++) {
        expect(provider.toggleExcludedNumber(n), isTrue);
      }
      expect(provider.toggleExcludedNumber(11), isFalse);
      expect(provider.excludedNumbers.length, 10);
    });
  });

  group('GameProvider persistence', () {
    test('a corrupt record does not discard the other saved games', () async {
      final good = Game(numbers: List.generate(15, (i) => i + 1));
      final records = [
        json.encode(good.toJson()),
        '{"numbers": [], "createdAt": "x"}',
        'not json',
      ];
      final provider = await newProvider({
        'saved_games_compressed':
            CompressionService().compressStringList(records),
      });
      expect(provider.generatedGames.length, 1);
      expect(provider.generatedGames.single.numbers, good.numbers);
    });

    test('addGames skips duplicates and invalid games', () async {
      final provider = await newProvider();
      final g = Game(numbers: List.generate(15, (i) => i + 1));
      expect(provider.addGames([g]), 1);
      expect(provider.addGames([g, Game(numbers: const [1, 2, 3])]), 0);
      expect(provider.generatedGames.length, 1);
    });

    test('ticket games are checked against the receipt contest when known', () async {
      final provider = await newProvider();
      final result = LotteryResult(
        number: 2615,
        date: DateTime(2022, 9, 16),
        drawnNumbers: List.generate(15, (i) => i + 1),
      );
      final added = provider.addTicketGames(
        [Game(numbers: List.generate(15, (i) => i + 3))], // 3..17 → 13 hits
        result: result,
      );
      expect(added, 1);
      final saved = provider.generatedGames.single;
      expect(saved.checkedContestNumber, 2615);
      expect(saved.matchesCount, 13);
    });

    test('wins and best score count only checked games', () async {
      final provider = await newProvider();
      expect(provider.winningGames, 0);
      expect(provider.bestScore, 0);
      provider.addGames([
        Game(numbers: List.generate(15, (i) => i + 3)), // 3..17 → 13 hits
        Game(numbers: List.generate(15, (i) => i + 11)), // 11..25 → 5 hits
      ]);
      expect(provider.bestScore, 0);
      provider.checkGames(LotteryResult(
        number: 3000,
        date: DateTime(2024, 1, 2),
        drawnNumbers: List.generate(15, (i) => i + 1),
      ));
      expect(provider.winningGames, 1);
      expect(provider.bestScore, 13);
    });

    test('checkGame checks only the chosen game', () async {
      final provider = await newProvider();
      provider.addGames([
        Game(numbers: List.generate(15, (i) => i + 3)), // 3..17 → 13 hits
        Game(numbers: List.generate(15, (i) => i + 11)),
      ]);
      final result = LotteryResult(
        number: 3001,
        date: DateTime(2024, 1, 3),
        drawnNumbers: List.generate(15, (i) => i + 1),
      );
      final checked = provider.checkGame(0, result);
      expect(checked?.matchesCount, 13);
      expect(provider.generatedGames[0].checkedContestNumber, 3001);
      expect(provider.generatedGames[1].matchesCount, isNull);
      expect(provider.checkGame(5, result), isNull);
    });

    test('countNew counts only valid games not saved yet', () async {
      final provider = await newProvider();
      final saved = Game(numbers: List.generate(15, (i) => i + 1));
      provider.addGames([saved]);
      final batch = [
        Game(numbers: List.generate(15, (i) => i + 1)), // already saved
        Game(numbers: List.generate(15, (i) => i + 5)),
        Game(numbers: const [1, 2, 3]), // invalid
      ];
      expect(provider.countNew(batch), 1);
      expect(provider.addGames(batch), 1);
    });
  });
}
