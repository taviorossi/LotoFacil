import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'ticket_parser.dart';

/// What could be read from a photo of a lottery receipt.
class TicketScanResult {
  /// Data from the receipt's QR code, or null if no receipt QR was found.
  final TicketQrData? qr;

  /// Bets read from the printed text (15–20 sorted numbers each).
  final List<List<int>> bets;

  const TicketScanResult({this.qr, this.bets = const []});
}

/// Reads a receipt photo on the device (ML Kit, no network): the QR code for
/// product and contest, and the printed text for the bet numbers.
class TicketScanService {
  Future<TicketScanResult> scan(String imagePath) async {
    final input = InputImage.fromFilePath(imagePath);
    final barcodeScanner = BarcodeScanner(formats: const [BarcodeFormat.qrCode]);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      TicketQrData? qr;
      for (final code in await barcodeScanner.processImage(input)) {
        qr = TicketQrData.tryParse(code.rawValue ?? '');
        if (qr != null) break;
      }

      final recognized = await textRecognizer.processImage(input);
      final lines = [
        for (final block in recognized.blocks)
          for (final line in block.lines)
            OcrLine(
              line.text,
              top: line.boundingBox.top,
              bottom: line.boundingBox.bottom,
              left: line.boundingBox.left,
            ),
      ];
      final bets = TicketParser.parseBets(TicketParser.rowsFromLines(lines));
      return TicketScanResult(qr: qr, bets: bets);
    } finally {
      await barcodeScanner.close();
      await textRecognizer.close();
    }
  }
}
