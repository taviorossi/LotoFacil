import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/services/ticket_parser.dart';

void main() {
  group('TicketQrData.tryParse', () {
    test('reads a Lotofácil receipt QR', () {
      final qr = TicketQrData.tryParse(
        'APOSTA{"pro":"8","ci":"2615","cf":"","vlt":"","tm":"708","ul":"007204",'
        '"url":"HTTP://LOTERIAS.CAIXA.GOV.BR/WPS/PORTAL/LOTERIAS","barcodeText":"",'
        '"nsb":"927010B2FA246E0A92BD427"}',
      )!;
      expect(qr.isLotofacil, isTrue);
      expect(qr.firstContest, 2615);
      expect(qr.lastContest, isNull);
    });

    test('flags other products and multi-contest bets', () {
      final qr = TicketQrData.tryParse('APOSTA{"pro":"2","ci":"2700","cf":"2703"}')!;
      expect(qr.isLotofacil, isFalse);
      expect(qr.lastContest, 2703);
    });

    test('rejects anything that is not a receipt QR', () {
      expect(TicketQrData.tryParse('https://example.com'), isNull);
      expect(TicketQrData.tryParse('APOSTA not json'), isNull);
      expect(TicketQrData.tryParse('{"type":"lotofacil_game"}'), isNull);
    });
  });

  group('TicketParser.rowsFromLines', () {
    test('joins the label and numbers printed on the same row', () {
      final rows = TicketParser.rowsFromLines(const [
        OcrLine('01 03 05 07 08 11 13 14', top: 100, bottom: 120, left: 40),
        OcrLine('A', top: 102, bottom: 118, left: 10),
        OcrLine('16 17 18 19 22 23 25', top: 125, bottom: 145, left: 40),
      ]);
      expect(rows, ['A 01 03 05 07 08 11 13 14', '16 17 18 19 22 23 25']);
    });
  });

  group('TicketParser.parseBets', () {
    const header = [
      'LOTOFACIL',
      'CAIXA PRA ELAS: CUIDADO E OPORTUNIDADES',
      '16SET2022 HORA DF 08:48:44',
    ];
    const footer = [
      'E. LOTERICO TERMINAL',
      'CONC 2615 16SET2022',
      'TOTAL R\$ 2,50',
      'CONFIRA O RECIBO DA APOSTA',
    ];

    test('reads a bet wrapped over two rows', () {
      final bets = TicketParser.parseBets([
        ...header,
        'A 01 03 05 07 08 11 13 14',
        '16 17 18 19 22 23 25',
        ...footer,
      ]);
      expect(bets, [
        [1, 3, 5, 7, 8, 11, 13, 14, 16, 17, 18, 19, 22, 23, 25],
      ]);
    });

    test('reads several labelled bets, including 16+ numbers', () {
      final bets = TicketParser.parseBets([
        'A 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15',
        'B- 05 06 07 08 09 10 11 12 13',
        '14 15 16 17 18 19 20 21',
        ...footer,
      ]);
      expect(bets.length, 2);
      expect(bets[1].length, 17);
    });

    test('fixes common OCR confusions in numbers', () {
      final bets = TicketParser.parseBets(['A O1 O3 05 07 08 l1 13 14 16 17 18 19 22 23 2S']);
      expect(bets.single, [1, 3, 5, 7, 8, 11, 13, 14, 16, 17, 18, 19, 22, 23, 25]);
    });

    test('splits unlabelled consecutive bets', () {
      final bets = TicketParser.parseBets([
        '01 02 03 04 05 06 07 08 09 10 11 12 13 14 15',
        '11 12 13 14 15 16 17 18 19 20 21 22 23 24 25',
      ]);
      expect(bets.length, 2);
    });

    test('ignores bets that are too short or not Lotofácil', () {
      expect(TicketParser.parseBets(['A 01 02 03 04 05 06 07 08']), isEmpty);
      // 26 is not a Lotofácil number.
      expect(TicketParser.parseBets(['A 01 02 03 04 05 06 07 08 09 10 11 12 13 14 26']), isEmpty);
    });

    test('returns a labelled bet with a misread number for the user to fix', () {
      // "02" misread as "01": the repeat is dropped, leaving 14 numbers.
      final bets = TicketParser.parseBets(['A 01 01 03 04 05 06 07 08 09 10 11 12 13 14 15']);
      expect(bets.single.length, 14);
    });

    test('reads a real Lotofácil receipt with notes written on it', () {
      // Layout of a real 3-bet receipt (8 + 7 numbers per bet). People
      // circle hits, write hit counts at the end of rows, and the photo
      // includes hand-written numbers on the paper around the receipt.
      final bets = TicketParser.parseBets(const [
        '04-05-07-09-10-11-13',
        '17-18-19-22-24-25',
        'ORA = 01-02-06-08-12-15-1',
        'lotofácil',
        'Chegou a QUINA DE SAO JOAO',
        'Entre no jogo e venha festejar!',
        'A373-F4A8D06F262826BA66-9',
        '02JUN2026 HORA DF 16:19:01',
        'A (03)(04) 05 07 (09)(10) 11 13 10',
        '(14)(17) 18 19 22 (24)(25)',
        '8 (01) 03 (04) 07 (08)(10) 12 13 11',
        '15 17 18 19 22 23 25',
        'C (02) 03 (04) 07 08 (09) 12 13 11',
        '15 17 18 21 23 24 25',
        'E. LOTERICO 06.018877-4 TERMINAL 029395',
        'CONC 3701 02JUN2026',
        'TOTAL R\$ 10.50',
        '4292154303100760093228660018cacff',
        'CONFIRA O RECIBO DA APOSTA',
      ]);
      expect(bets, [
        [3, 4, 5, 7, 9, 10, 11, 13, 14, 17, 18, 19, 22, 24, 25],
        [1, 3, 4, 7, 8, 10, 12, 13, 15, 17, 18, 19, 22, 23, 25],
        [2, 3, 4, 7, 8, 9, 12, 13, 15, 17, 18, 21, 23, 24, 25],
      ]);
    });

    test('ignores dates, times and values', () {
      expect(TicketParser.parseBets([...header, ...footer]), isEmpty);
    });

    test('tolerates pen marks around ticked numbers', () {
      final bets = TicketParser.parseBets([
        "A 01 03~ 05 07 , 08 11' 13 14",
        "~ 16 17 18 . 19 22 ~~ 23 25",
      ]);
      expect(bets.single, [1, 3, 5, 7, 8, 11, 13, 14, 16, 17, 18, 19, 22, 23, 25]);
    });

    test('never imports bets from another lottery (real Mega da Virada receipt)', () {
      // Transcription of a Mega da Virada receipt: 6 numbers per bet, up to 60.
      final bets = TicketParser.parseBets(const [
        'MEGA DA VIRADA! R\$ 450 MILHOES!',
        'JA PENSOU? PODE APOSTAR!',
        '29DEZ2022 9374-973CCECE37545ACC5-9C',
        'HORA DF 10:20:13',
        'A 02 03 05 07 10 19',
        '- - - - - - - - - - - - - - -',
        'B 04 05 10 17 34 59',
        'C 01 04 06 08 10 23',
        'E. LOTÉRICO 22.010517-0 TERMINAL 061975',
        'CONC 2550 31DEZ2022',
        'TOTAL R\$ 13.50',
        '3291360314722520027437 12001aa0b4f',
        'CONFIRA O RECIBO DA APOSTA',
      ]);
      expect(bets, isEmpty);
    });
  });
}
