import 'dart:convert';

/// Data from the QR code printed on a CAIXA lottery receipt.
///
/// The QR is `APOSTA` followed by JSON, e.g.
/// `APOSTA{"pro":"8","ci":"2615","cf":"","tm":"708","ul":"007204","nsb":"…"}`.
/// The format isn't documented by CAIXA; field meanings were inferred from a
/// sample Lotofácil receipt. It identifies the bet (product, contest,
/// terminal, serial) but does NOT contain the chosen numbers — those are
/// read from the printed text instead (see [TicketParser.parseBets]).
class TicketQrData {
  /// Product code; "8" matched a Lotofácil receipt.
  static const lotofacilProductCode = '8';

  final String? product;

  /// First contest the bet is valid for ("ci").
  final int? firstContest;

  /// Last contest for multi-contest bets ("cf"); null for a single contest.
  final int? lastContest;

  /// Ticket serial ("nsb"). Identifies the receipt for prize claims, so it's
  /// never stored or shown.
  final String? serial;

  const TicketQrData({this.product, this.firstContest, this.lastContest, this.serial});

  bool get isLotofacil => product == lotofacilProductCode;

  /// Returns null when [raw] isn't a CAIXA bet receipt QR.
  static TicketQrData? tryParse(String raw) {
    final text = raw.trim();
    if (!text.toUpperCase().startsWith('APOSTA')) return null;
    final start = text.indexOf('{');
    if (start < 0) return null;
    try {
      final data = json.decode(text.substring(start));
      if (data is! Map) return null;
      String? str(String key) {
        final v = data[key]?.toString().trim();
        return v == null || v.isEmpty ? null : v;
      }

      return TicketQrData(
        product: str('pro'),
        firstContest: int.tryParse(str('ci') ?? ''),
        lastContest: int.tryParse(str('cf') ?? ''),
        serial: str('nsb'),
      );
    } catch (_) {
      return null;
    }
  }
}

/// A line of recognized text with its vertical extent and horizontal start,
/// as produced by OCR (kept free of ML Kit types so parsing is testable).
class OcrLine {
  final String text;
  final double top;
  final double bottom;
  final double left;
  const OcrLine(this.text, {required this.top, required this.bottom, required this.left});

  double get center => (top + bottom) / 2;
  double get height => bottom - top;
}

class TicketParser {
  /// Joins OCR lines that sit on the same printed row (OCR often splits a
  /// row such as `A  01 02 03…` into the label and the numbers), ordered top
  /// to bottom and left to right.
  static List<String> rowsFromLines(List<OcrLine> lines) {
    final sorted = [...lines]..sort((a, b) => a.center.compareTo(b.center));
    final rows = <List<OcrLine>>[];
    for (final line in sorted) {
      final row = rows.isEmpty ? null : rows.last;
      if (row != null) {
        final ref = row.first;
        final tolerance = (ref.height < line.height ? ref.height : line.height) / 2;
        if ((line.center - ref.center).abs() <= tolerance) {
          row.add(line);
          continue;
        }
      }
      rows.add([line]);
    }
    return [
      for (final row in rows)
        (row..sort((a, b) => a.left.compareTo(b.left))).map((l) => l.text.trim()).join(' '),
    ];
  }

  /// Bet label at the start of a row: a single letter A–J, optionally
  /// followed by punctuation (`A`, `A-`, `A:`, `A)`).
  static final _label = RegExp(r'^([A-J])(?:\s*[-:.)])?(?:\s+(.*))?$');

  /// A label OCR read as a single digit ("B" → "8"). Printed numbers always
  /// have two digits, so a lone leading digit before numbers is a label.
  static final _digitLabel = RegExp(r'^(\d)\s+(.+)$');

  /// Bets with a printed label are returned from this size on, even if
  /// incomplete, so the user fixes a misread number instead of re-entering
  /// the whole bet.
  static const _minPartialBet = 10;

  /// Common OCR confusions inside two-digit number tokens.
  static const _ocrDigits = {
    'O': '0', 'o': '0', 'Q': '0', 'D': '0',
    'I': '1', 'l': '1', '|': '1', 'i': '1',
    'Z': '2', 'z': '2',
    'S': '5', 's': '5',
    'B': '8',
  };

  /// The numbers 1–25 in a row made only of two-digit tokens; null when the
  /// row contains anything else (dates, times, values, words).
  static List<int>? _numbersRow(String text) {
    // Tokens with no letter or digit are pen marks, dashes or dust picked up
    // by OCR (people tick numbers on the receipt); skip them rather than
    // rejecting the whole row.
    final tokens = text
        .split(RegExp(r'[\s,;-]+'))
        .map((t) => t.replaceAll(RegExp(r'[^A-Za-z0-9|]'), ''))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return null;
    final numbers = <int>[];
    for (final token in tokens) {
      final digits = token.split('').map((c) => _ocrDigits[c] ?? c).join();
      // OCR sometimes drops the space between numbers ("0102" → 01, 02).
      if (!RegExp(r'^(\d{2})+$').hasMatch(digits)) return null;
      for (var i = 0; i < digits.length; i += 2) {
        final n = int.parse(digits.substring(i, i + 2));
        if (n < 1 || n > 25) return null;
        numbers.add(n);
      }
    }
    return numbers;
  }

  /// Extracts the bets printed on a receipt. Each bet starts at a label row
  /// (A, B, C…) and wraps over several rows (on Lotofácil receipts, 8 + 7
  /// numbers); rows that are only numbers continue the current bet.
  ///
  /// Receipts print each bet in ascending order, which filters out what
  /// people write on them: a number that doesn't follow the previous one
  /// (e.g. a hand-written hit count at the end of the row) is skipped. When
  /// any labelled bet is found, unlabelled number rows (notes on the paper
  /// around the receipt) are ignored.
  ///
  /// Returns sorted bets: labelled ones from [_minPartialBet] numbers (the
  /// user completes them), unlabelled ones only with 15–20 numbers.
  static List<List<int>> parseBets(List<String> rows) {
    final labelled = <List<int>>[];
    final unlabelled = <List<int>>[];
    List<int>? current;
    var currentLabelled = false;

    void close() {
      final numbers = current;
      current = null;
      if (numbers == null) return;
      if (currentLabelled && numbers.length >= _minPartialBet) {
        labelled.add(numbers);
      } else if (!currentLabelled && numbers.length >= 15 && numbers.length <= 20) {
        unlabelled.add(numbers);
      }
    }

    void start(bool isLabelled) {
      close();
      current = <int>[];
      currentLabelled = isLabelled;
    }

    // Appends numbers that keep the bet ascending; others are noise.
    void append(List<int> numbers) {
      final bet = current!;
      for (final n in numbers) {
        if (bet.isEmpty || n > bet.last) bet.add(n);
      }
    }

    for (final row in rows) {
      final text = row.trim();
      final label = _label.firstMatch(text) ?? _digitLabel.firstMatch(text);
      if (label != null) {
        final rest = label.group(2) ?? '';
        final numbers = rest.isEmpty ? <int>[] : _numbersRow(rest);
        // "A" followed by words is text, not a bet label.
        if (numbers != null) {
          start(true);
          append(numbers);
          continue;
        }
      }

      final numbers = _numbersRow(text);
      if (numbers == null || numbers.isEmpty) {
        close();
        continue;
      }
      final open = current;
      // Without a readable label, a full bet followed by a row that starts
      // lower is the next bet, not a continuation.
      if (open == null ||
          (!currentLabelled && open.length >= 15 && numbers.first <= open.last)) {
        start(false);
      }
      append(numbers);
    }
    close();
    return labelled.isNotEmpty ? labelled : unlabelled;
  }
}
