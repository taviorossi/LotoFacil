import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/models/game.dart';
import 'package:lotofacil/services/compression_service.dart';
import 'package:lotofacil/services/export_service.dart';

void main() {
  final service = ExportService();
  final games = [
    Game(numbers: List.generate(15, (i) => i + 1), checkedContestNumber: 3200),
    Game(numbers: List.generate(18, (i) => i + 8)),
  ];

  group('ExportService.importGames', () {
    test('round-trips a plain JSON export', () async {
      final json = await service.exportGamesAsJson(games);
      final imported = await service.importGames(json);
      expect(imported.map((g) => g.numbers), games.map((g) => g.numbers));
      expect(imported.first.checkedContestNumber, 3200);
    });

    test('round-trips a compressed JSON export (older versions)', () async {
      // Older versions exported gzip+base64 JSON.
      final json = CompressionService().compressString(await service.exportGamesAsJson(games));
      final imported = await service.importGames(json);
      expect(imported.length, 2);
    });

    test('round-trips a CSV export', () async {
      final csv = await service.exportGamesAsCsv(games);
      final imported = await service.importGames(csv.replaceAll('\n', '\r\n'));
      expect(imported.map((g) => g.sortedNumbers),
          games.map((g) => g.sortedNumbers));
    });

    test('accepts a single-game QR payload', () async {
      final qr = service.generateQrCodeData(games.first);
      final imported = await service.importGames(qr);
      expect(imported.single.sortedNumbers, games.first.sortedNumbers);
    });

    test('drops invalid games and repeats within the file', () async {
      const content = '{"games": ['
          '{"numbers": [], "createdAt": "2024-01-01T00:00:00.000"},'
          '{"numbers": [1,1,2,3,4,5,6,7,8,9,10,11,12,13,14], "createdAt": "2024-01-01T00:00:00.000"},'
          '{"numbers": [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15], "createdAt": "2024-01-01T00:00:00.000"},'
          '{"numbers": [15,14,13,12,11,10,9,8,7,6,5,4,3,2,1], "createdAt": "2024-01-02T00:00:00.000"}'
          ']}';
      final imported = await service.importGames(content);
      expect(imported.length, 1);
    });
  });
}
