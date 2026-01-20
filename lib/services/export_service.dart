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
  
  Future<String> exportGamesAsJson(List<Game> games, {bool compress = true}) async {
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

  Future<String> exportGamesAsCsv(List<Game> games) async {
    final buffer = StringBuffer();
    buffer.writeln('Jogo,Números,Data de Criação,Pontos,Concurso');
    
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

  Future<File?> saveToFile(String content, String fileName, {bool compress = false}) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      
      if (compress) {
        // Salva dados comprimidos como bytes
        final compressed = _compressionService.compressString(content);
        final bytes = base64Decode(compressed);
        await file.writeAsBytes(bytes);
      } else {
        await file.writeAsString(content);
      }
      
      return file;
    } catch (e) {
      return null;
    }
  }

  Future<List<Game>> importGamesFromJson(String jsonString) async {
    try {
      String decodedJson;
      
      // Tenta descomprimir primeiro (dados novos comprimidos)
      try {
        decodedJson = _compressionService.decompressString(jsonString);
      } catch (e) {
        // Se falhar, assume que são dados não comprimidos (compatibilidade)
        decodedJson = jsonString;
      }
      
      final jsonData = json.decode(decodedJson);
      if (jsonData is Map && jsonData.containsKey('games')) {
        final gamesList = jsonData['games'] as List;
        return gamesList.map((g) => Game.fromJson(g as Map<String, dynamic>)).toList();
      }
      return <Game>[];
    } catch (e) {
      throw Exception('Erro ao importar arquivo JSON: $e');
    }
  }

  Future<List<Game>> importGamesFromCsv(String csvString) async {
    try {
      final lines = csvString.split('\n');
      final games = <Game>[];
      
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          
          final parts = line.split(',');
          if (parts.length >= 2) {
            final numbersStr = parts[1].replaceAll('"', '').trim();
          final numbers = numbersStr
              .split(' ')
              .map((n) => int.tryParse(n.trim()))
              .where((n) => n != null && n >= 1 && n <= 25)
              .cast<int>()
              .toList();
          
          if (numbers.length >= 15 && numbers.length <= 20) {
            games.add(Game(numbers: numbers));
          }
        }
      }
      
      return games;
    } catch (e) {
      throw Exception('Erro ao importar arquivo CSV');
    }
  }

  Future<String?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
      );
      
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        return await file.readAsString();
      }
      return null;
    } catch (e) {
      return null;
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
  Future<Uint8List> exportGamesAsPdf(List<Game> games) async {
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
                  style: pw.TextStyle(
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
                'Gerado pelo LotoGenius - ${games.length} jogo${games.length != 1 ? 's' : ''}',
                style: pw.TextStyle(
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
              'Meus Jogos da Lotofácil',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Total de jogos: ${games.length}',
              style: pw.TextStyle(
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
                        'Números',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Data',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Pontos',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Concurso',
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

  /// Salva PDF em arquivo
  Future<File?> savePdfToFile(Uint8List pdfBytes, String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(pdfBytes);
      return file;
    } catch (e) {
      return null;
    }
  }
}
