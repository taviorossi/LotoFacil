import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/game.dart';
import '../services/export_service.dart';

/// Widget para exibir QR code de um jogo
class QrCodeWidget extends StatelessWidget {
  final Game game;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const QrCodeWidget({
    super.key,
    required this.game,
    this.size = 200,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final exportService = ExportService();
    final qrData = exportService.generateQrCodeData(game);
    final bgColor = backgroundColor ?? Theme.of(context).colorScheme.surface;
    final fgColor = foregroundColor ?? Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrImageView(
            data: qrData,
            version: QrVersions.auto,
            size: size,
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            errorCorrectionLevel: QrErrorCorrectLevel.M,
            padding: const EdgeInsets.all(8),
          ),
          const SizedBox(height: 12),
          Text(
            'Jogo com ${game.numbers.length} números',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
