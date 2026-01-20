import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../services/export_service.dart';
import '../services/haptic_service.dart';
import '../widgets/qr_code_dialog.dart';
import '../widgets/qr_code_widget.dart';

class ExportImportScreen extends StatefulWidget {
  const ExportImportScreen({super.key});

  @override
  State<ExportImportScreen> createState() => _ExportImportScreenState();
}

class _ExportImportScreenState extends State<ExportImportScreen> {
  final ExportService _exportService = ExportService();
  bool _isExporting = false;
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exportar/Importar Jogos'),
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final games = gameProvider.generatedGames;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Exportar Jogos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${games.length} jogos disponíveis para exportação',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (games.isEmpty)
                        Text(
                          'Nenhum jogo para exportar',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        )
                      else ...[
                        FilledButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _exportAsJson(context, games),
                          icon: const Icon(Icons.file_download),
                          label: const Text('Exportar como JSON'),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _exportAsCsv(context, games),
                          icon: const Icon(Icons.table_chart),
                          label: const Text('Exportar como CSV'),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _exportAsPdf(context, games),
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Exportar como PDF'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _shareGames(context, games),
                          icon: const Icon(Icons.share),
                          label: const Text('Compartilhar como Texto'),
                        ),
                      ],
                      if (_isExporting)
                        const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: LinearProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (games.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'QR Codes',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Visualize ou compartilhe QR codes dos seus jogos',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _showQrCodesDialog(context, games),
                          icon: const Icon(Icons.qr_code),
                          label: const Text('Ver QR Codes'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Importar Jogos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Importe jogos de um arquivo JSON ou CSV',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _isImporting
                            ? null
                            : () => _importGames(context, gameProvider),
                        icon: const Icon(Icons.file_upload),
                        label: const Text('Selecionar Arquivo'),
                      ),
                      if (_isImporting)
                        const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: LinearProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportAsJson(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();

    try {
      final jsonString = await _exportService.exportGamesAsJson(games);
      final file = await _exportService.saveToFile(
        jsonString,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.json',
      );

      if (file != null && mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: 'Meus jogos da Lotofácil');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogos exportados com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportAsCsv(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();

    try {
      final csvString = await _exportService.exportGamesAsCsv(games);
      final file = await _exportService.saveToFile(
        csvString,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.csv',
      );

      if (file != null && mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: 'Meus jogos da Lotofácil (CSV)');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogos exportados como CSV!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportAsPdf(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();

    try {
      final pdfBytes = await _exportService.exportGamesAsPdf(games);
      final file = await _exportService.savePdfToFile(
        pdfBytes,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (file != null && mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: 'Meus jogos da Lotofácil (PDF)');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF exportado com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao exportar PDF: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _shareGames(BuildContext context, List games) async {
    HapticService.lightImpact();
    try {
      final text = games.map((g) => 'Jogo: ${g.formattedNumbers}').join('\n');
      await Share.share('Meus Jogos da Lotofácil:\n\n$text');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao compartilhar: $e')),
        );
      }
    }
  }

  void _showQrCodesDialog(BuildContext context, List<Game> games) {
    HapticService.lightImpact();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'QR Codes dos Jogos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          Text(
                            'Jogo ${index + 1}',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          QrCodeWidget(
                            game: game,
                            size: 150,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              showDialog(
                                context: context,
                                builder: (context) => QrCodeDialog(game: game),
                              );
                            },
                            icon: const Icon(Icons.open_in_full),
                            label: const Text('Ver em tela cheia'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _importGames(
      BuildContext context, GameProvider gameProvider) async {
    setState(() => _isImporting = true);
    HapticService.mediumImpact();

    try {
      final content = await _exportService.pickFile();
      if (content == null) {
        if (mounted) {
          setState(() => _isImporting = false);
        }
        return;
      }

      List<Game> games;
      if (content.trim().startsWith('{')) {
        games = await _exportService.importGamesFromJson(content);
      } else {
        games = await _exportService.importGamesFromCsv(content);
      }

      if (games.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Nenhum jogo válido encontrado no arquivo')),
          );
        }
        return;
      }

      if (mounted) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirmar Importação'),
            content: Text('Importar ${games.length} jogos?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Importar'),
              ),
            ],
          ),
        );

        if (confirmed == true) {
          gameProvider.addGames(games);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('${games.length} jogos importados com sucesso!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao importar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }
}
