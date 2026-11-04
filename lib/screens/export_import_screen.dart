import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../services/export_service.dart';
import '../services/haptic_service.dart';
import '../widgets/qr_code_dialog.dart';
import '../widgets/qr_code_widget.dart';
import '../widgets/design/loto_snack_bar.dart';

/// Localized labels for CSV/PDF exports.
ExportLabels exportLabels(AppLocalizations l10n) => ExportLabels(
      csvHeader: l10n.csvHeader,
      pdfTitle: l10n.pdfTitle,
      pdfTotalGames: l10n.pdfTotalGames,
      pdfGeneratedBy: l10n.pdfGeneratedBy,
      numbers: l10n.pdfNumbers,
      date: l10n.date,
      points: l10n.points,
      contest: l10n.pdfContest,
      gameSingular: l10n.gamesLabel,
      gamePlural: l10n.gamesLabelPlural,
    );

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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exportImportTitle),
      ),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final games = gameProvider.generatedGames;

          return ListView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.exportGames,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.exportAvailableCount(games.length),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (games.isEmpty)
                        Text(
                          l10n.exportNoGames,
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
                          label: Text(l10n.exportAsJson),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _exportAsCsv(context, games),
                          icon: const Icon(Icons.table_chart),
                          label: Text(l10n.exportAsCsv),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _exportAsPdf(context, games),
                          icon: const Icon(Icons.picture_as_pdf),
                          label: Text(l10n.exportAsPdf),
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
                          label: Text(l10n.shareAsText),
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
                        Text(
                          l10n.qrCodes,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.qrCodesDescription,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _showQrCodesDialog(context, games),
                          icon: const Icon(Icons.qr_code),
                          label: Text(l10n.viewQrCodes),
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
                      Text(
                        l10n.importGames,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.importDescription,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _isImporting
                            ? null
                            : () => _importGames(context, gameProvider),
                        icon: const Icon(Icons.file_upload),
                        label: Text(l10n.selectFile),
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

  /// CSV/PDF headers in the current UI language.

  Future<void> _exportAsJson(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();
    final l10n = AppLocalizations.of(context);

    try {
      final jsonString = await _exportService.exportGamesAsJson(games);
      final file = await _exportService.saveToFile(
        jsonString,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.json',
      );

      if (context.mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: l10n.exportShareText);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.exportSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.exportErrorPrefix(e.toString()))),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportAsCsv(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();
    final l10n = AppLocalizations.of(context);

    try {
      final csvString = await _exportService.exportGamesAsCsv(
        games,
        labels: exportLabels(l10n),
      );
      final file = await _exportService.saveToFile(
        csvString,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.csv',
      );

      if (context.mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: '${l10n.exportShareText} (CSV)');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.csvExportedSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.exportErrorPrefix(e.toString()))),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _exportAsPdf(BuildContext context, List<Game> games) async {
    setState(() => _isExporting = true);
    HapticService.mediumImpact();
    final l10n = AppLocalizations.of(context);

    try {
      final pdfBytes = await _exportService.exportGamesAsPdf(
        games,
        labels: exportLabels(l10n),
      );
      final file = await _exportService.savePdfToFile(
        pdfBytes,
        'lotofacil_games_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (context.mounted) {
        await Share.shareXFiles([XFile(file.path)],
            text: '${l10n.exportShareText} (PDF)');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.pdfExportedSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.exportPdfErrorPrefix(e.toString()))),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _shareGames(BuildContext context, List games) async {
    HapticService.lightImpact();
    final l10n = AppLocalizations.of(context);
    try {
      final text = games
          .map((g) => '${l10n.shareGameLinePrefix} ${g.formattedNumbers}')
          .join('\n');
      await Share.share('${l10n.shareGamesHeader}\n\n$text');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.shareErrorPrefix(e.toString()))),
        );
      }
    }
  }

  void _showQrCodesDialog(BuildContext context, List<Game> games) {
    HapticService.lightImpact();
    final l10n = AppLocalizations.of(context);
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
                    l10n.qrCodesScreenTitle,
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
                            l10n.gameNumberLabel(index + 1),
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
                            label: Text(l10n.viewFullscreen),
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
    final l10n = AppLocalizations.of(context);

    try {
      final content = await _exportService.pickFile();
      if (content == null) {
        if (context.mounted) {
          setState(() => _isImporting = false);
        }
        return;
      }

      final games = await _exportService.importGames(content);

      if (games.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            LotoSnackBar(
                content: Text(l10n.noValidGamesInFile)),
          );
        }
        return;
      }

      final fresh = gameProvider.countNew(games);
      if (fresh == 0) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(LotoSnackBar(content: Text(l10n.importNothingNew)));
        }
        return;
      }

      if (context.mounted) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.confirmImport),
            content: Text(l10n.importHowMany(fresh)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.import),
              ),
            ],
          ),
        );

        if (confirmed == true) {
          final added = gameProvider.addGames(games);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            LotoSnackBar(
              content: Text(added == 0
                  ? l10n.importNothingNew
                  : added < games.length
                      ? l10n.importSkippedDuplicates(added, games.length - added)
                      : l10n.importSuccess),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          LotoSnackBar(content: Text(l10n.importErrorPrefix(e.toString()))),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isImporting = false);
      }
    }
  }
}
