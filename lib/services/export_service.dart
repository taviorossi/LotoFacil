import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/game.dart';
import 'compression_service.dart';

class ExportService {
  final CompressionService _compressionService = CompressionService();
  
  /// Plain JSON by default: the file is named `.json`, and [importGames]
  /// still accepts the compressed (gzip+base64) form older versions wrote.
  Future<String> exportGamesAsJson(List<Game> games, {bool compress = false}) async {
    final jsonData = {
      'version': '1.0',
      'exportDate': DateTime.now().toIso8601String(),
      'games': games.map((g) => g.toJson()).toList(),
      'totalGames': games.length,
      'compressed': compress,
    };
    
    final jsonString = json.encode(jsonData);
    
    if (compress) {
      // Retorna dados comprimidos em base64
      return _compressionService.compressString(jsonString);
    }
    
    return jsonString;
  }

  Future<String> exportGamesAsCsv(
    List<Game> games, {
    ExportLabels labels = const ExportLabels(),
  }) async {
    final buffer = StringBuffer();
    buffer.writeln(labels.csvHeader);
    
    for (int i = 0; i < games.length; i++) {
      final game = games[i];
      final numbers = game.sortedNumbers.map((n) => n.toString().padLeft(2, '0')).join(' ');
      final date = game.createdAt.toIso8601String();
      final points = game.matchesCount?.toString() ?? '';
      final contest = game.checkedContestNumber?.toString() ?? '';
      buffer.writeln('${i + 1},"$numbers",$date,$points,$contest');
    }
    
    return buffer.toString();
  }

  /// Writes [content] to the app documents dir. Throws on failure so the
  /// caller can report it instead of silently doing nothing.
  Future<File> saveToFile(String content, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(content);
    return file;
  }

  /// Imports games from any format this app produces: JSON export (plain or
  /// compressed), a single-game QR payload, or CSV. Games that aren't valid
  /// Lotofácil games and repeats within the file are dropped.
  Future<List<Game>> importGames(String content) async {
    final trimmed = content.trim();
    final games = _tryParseJson(trimmed) ?? _parseCsv(trimmed);

    final seen = <String>{};
    return games
        .where((g) => g.isValid && seen.add(g.formattedNumbers))
        .toList();
  }

  /// Returns null when [content] isn't JSON (plain or compressed).
  List<Game>? _tryParseJson(String content) {
    dynamic data;
    try {
      data = json.decode(content);
    } catch (_) {
      try {
        data = json.decode(_compressionService.decompressString(content));
      } catch (_) {
        return null;
      }
    }

    if (data is Map && data['type'] == 'lotofacil_game') {
      return [_gameFromMap(data)].whereType<Game>().toList();
    }
    if (data is Map && data['games'] is List) {
      return (data['games'] as List)
          .whereType<Map>()
          .map(_gameFromMap)
          .whereType<Game>()
          .toList();
    }
    return const [];
  }

  Game? _gameFromMap(Map raw) {
    try {
      final map = Map<String, dynamic>.from(raw);
      map['createdAt'] ??= DateTime.now().toIso8601String();
      return Game.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  List<Game> _parseCsv(String csvString) {
    final games = <Game>[];
    final lines = const LineSplitter().convert(csvString);
    // Line 0 is the header written by exportGamesAsCsv.
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final parts = line.split(',');
      if (parts.length < 2) continue;
      final numbers = parts[1]
          .replaceAll('"', '')
          .trim()
          .split(RegExp(r'\s+'))
          .map((n) => int.tryParse(n))
          .whereType<int>()
          .toSet()
          .toList();
      games.add(Game(numbers: numbers));
    }
    return games;
  }

  /// Returns the picked file's text, or null when the user cancels.
  /// Throws when the file can't be read.
  Future<String?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'csv', 'txt'],
    );
    final path = result?.files.single.path;
    if (path == null) return null;

    final bytes = await File(path).readAsBytes();
    try {
      return utf8.decode(bytes);
    } on FormatException {
      // Spreadsheet apps often save CSV as Latin-1.
      return latin1.decode(bytes);
    }
  }

  /// Gera dados JSON formatados para QR code
  String generateQrCodeData(Game game) {
    final data = {
      'type': 'lotofacil_game',
      'numbers': game.sortedNumbers,
      'createdAt': game.createdAt.toIso8601String(),
      'app': 'LotoGenius',
      'version': '1.0',
    };
    return json.encode(data);
  }

  /// Gera PDF profissional com todos os jogos
  Future<Uint8List> exportGamesAsPdf(
    List<Game> games, {
    ExportLabels labels = const ExportLabels(),
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final exportDate = DateTime.now();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 20),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: PdfColors.grey300, width: 1),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'LotoGenius',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green,
                  ),
                ),
                pw.Text(
                  dateFormat.format(exportDate),
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(top: 20),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: PdfColors.grey300, width: 1),
              ),
            ),
            child: pw.Center(
              child: pw.Text(
                '${labels.pdfGeneratedBy} - ${games.length} ${games.length != 1 ? labels.gamePlural : labels.gameSingular}',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          );
        },
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 20),
            pw.Text(
              labels.pdfTitle,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              '${labels.pdfTotalGames} ${games.length}',
              style: const pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              columnWidths: {
                0: const pw.FlexColumnWidth(0.5),
                1: const pw.FlexColumnWidth(2.5),
                2: const pw.FlexColumnWidth(1.2),
                3: const pw.FlexColumnWidth(0.8),
                4: const pw.FlexColumnWidth(0.8),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        '#',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        labels.numbers,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        labels.date,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        labels.points,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        labels.contest,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                ...games.asMap().entries.map((entry) {
                  final index = entry.key;
                  final game = entry.value;
                  final numbers = game.sortedNumbers
                      .map((n) => n.toString().padLeft(2, '0'))
                      .join(' ');
                  final date = DateFormat('dd/MM/yyyy').format(game.createdAt);
                  final points = game.matchesCount?.toString() ?? '-';
                  final contest = game.checkedContestNumber?.toString() ?? '-';

                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          '${index + 1}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          numbers,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          date,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          points,
                          style: pw.TextStyle(
                            fontSize: 9,
                            color: game.matchesCount != null && game.matchesCount! >= 11
                                ? PdfColors.green
                                : PdfColors.black,
                            fontWeight: game.matchesCount != null && game.matchesCount! >= 11
                                ? pw.FontWeight.bold
                                : pw.FontWeight.normal,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          contest,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Salva PDF em arquivo. Throws on failure.
  Future<File> savePdfToFile(Uint8List pdfBytes, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    return file;
  }
}

/// Text used in CSV/PDF exports. Defaults are the original Portuguese
/// strings; the UI passes localized values.
class ExportLabels {
  final String csvHeader;
  final String pdfTitle;
  final String pdfTotalGames;
  final String pdfGeneratedBy;
  final String numbers;
  final String date;
  final String points;
  final String contest;
  final String gameSingular;
  final String gamePlural;

  const ExportLabels({
    this.csvHeader = 'Jogo,Números,Data de Criação,Pontos,Concurso',
    this.pdfTitle = 'Meus Jogos da Lotofácil',
    this.pdfTotalGames = 'Total de jogos:',
    this.pdfGeneratedBy = 'Gerado pelo LotoGenius',
    this.numbers = 'Números',
    this.date = 'Data',
    this.points = 'Pontos',
    this.contest = 'Concurso',
    this.gameSingular = 'jogo',
    this.gamePlural = 'jogos',
  });
}
