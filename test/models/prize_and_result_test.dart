import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/lottery_result.dart';
import 'package:lotofacil/models/prize_info.dart';

void main() {
  group('PrizeInfo.winningBets', () {
    test('a 15-number game is a single bet', () {
      expect(PrizeInfo.winningBets(15, 13), {13: 1});
      expect(PrizeInfo.winningBets(15, 10), isEmpty);
    });

    test('an 18-number game with 13 hits wins many bets', () {
      // C(13,13)C(5,2)=10, C(13,12)C(5,3)=130, C(13,11)C(5,4)=390
      expect(PrizeInfo.winningBets(18, 13), {13: 10, 12: 130, 11: 390});
    });

    test('a 20-number game needs 11 hits to win anything', () {
      expect(PrizeInfo.winningBets(20, 10), isEmpty);
      expect(PrizeInfo.winningBets(20, 11), {11: 126}); // C(9,4)
    });
  });

  group('PrizeInfo.totalPrize', () {
    test('sums every winning bet using the contest tiers', () {
      final result = LotteryResult(
        number: 3000,
        date: DateTime(2024),
        drawnNumbers: const [],
        tiers: [
          PrizeTier(matches: 13, winners: 1, prize: 30),
          PrizeTier(matches: 12, winners: 1, prize: 12),
          PrizeTier(matches: 11, winners: 1, prize: 6),
        ],
      );
      expect(PrizeInfo.totalPrize(result, 18, 13), 10 * 30 + 130 * 12 + 390 * 6);
      expect(PrizeInfo.totalPrize(result, 15, 10), isNull);
    });
  });

  group('LotteryResult dates', () {
    test('survives a toJson/fromJson round trip (cache path)', () {
      final original = LotteryResult(
        number: 3200,
        date: DateTime(2024, 9, 14),
        drawnNumbers: List.generate(15, (i) => i + 1),
        nextDrawDate: DateTime(2024, 9, 16),
      );
      final restored = LotteryResult.fromJson(original.toJson());
      expect(restored.date, DateTime(2024, 9, 14));
      expect(restored.nextDrawDate, DateTime(2024, 9, 16));
    });

    test('parses the Caixa dd/MM/yyyy format', () {
      final r = LotteryResult.fromJson({
        'numero': 3200,
        'dataApuracao': '14/09/2024',
        'listaDezenas': ['01', '02'],
      });
      expect(r.date, DateTime(2024, 9, 14));
    });
  });
}
