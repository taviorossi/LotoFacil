/// Prize tier from the Caixa "listaRateioPremio" payload.
class PrizeTier {
  /// Number of matched balls for this tier (11..15).
  final int matches;

  /// How many tickets nationwide won this tier.
  final int winners;

  /// Prize per winner, in BRL.
  final double prize;

  PrizeTier({
    required this.matches,
    required this.winners,
    required this.prize,
  });

  factory PrizeTier.fromJson(Map<String, dynamic> json) {
    final faixa = (json['faixa'] as num?)?.toInt() ?? 0;
    // faixa 1 = 15 acertos, 2 = 14, 3 = 13, 4 = 12, 5 = 11
    final matches = (16 - faixa).clamp(11, 15);
    return PrizeTier(
      matches: matches,
      winners: (json['numeroDeGanhadores'] as num?)?.toInt() ?? 0,
      prize: (json['valorPremio'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'faixa': 16 - matches,
        'numeroDeGanhadores': winners,
        'valorPremio': prize,
      };
}

/// Modelo para representar um resultado de sorteio da Lotofácil da API
class LotteryResult {
  final int number;
  final DateTime date;
  final List<int> drawnNumbers;

  /// Estimated jackpot for the next draw (BRL). May be null/0 if unknown.
  final double? nextEstimatedPrize;

  /// Date of the next draw, when the API supplies one.
  final DateTime? nextDrawDate;

  /// Next contest number, when the API supplies one.
  final int? nextContestNumber;

  /// Prize tiers for this contest (15/14/13/12/11 acertos).
  final List<PrizeTier> tiers;

  /// Whether the top tier is "acumulado" (no 15-acerto winner).
  final bool accumulated;

  LotteryResult({
    required this.number,
    required this.date,
    required this.drawnNumbers,
    this.nextEstimatedPrize,
    this.nextDrawDate,
    this.nextContestNumber,
    this.tiers = const [],
    this.accumulated = false,
  });

  /// Returns the tier matching the given number of hits, or null.
  PrizeTier? tierForMatches(int matches) {
    for (final t in tiers) {
      if (t.matches == matches) return t;
    }
    return null;
  }

  factory LotteryResult.fromJson(Map<String, dynamic> json) {
    final numbers = _parseNumbers(json);
    final contestNumber = _parseInt(json, ['numero', 'numeroConcurso', 'concurso']) ?? 0;
    final date = _parseDate(
      _firstNonNull(json, ['dataApuracao', 'dataApuracaoFormatada', 'data']),
      fallbackContest: contestNumber,
    );
    final nextDate = _parseDate(
      _firstNonNull(json, ['dataProximoConcurso', 'dataProximoConcursoFormatada']),
      fallbackContest: null,
    );
    final tiers = <PrizeTier>[];
    final rateio = json['listaRateioPremio'];
    if (rateio is List) {
      for (final r in rateio) {
        if (r is Map<String, dynamic>) tiers.add(PrizeTier.fromJson(r));
      }
    }

    return LotteryResult(
      number: contestNumber,
      date: date ?? DateTime.now(),
      drawnNumbers: numbers,
      nextEstimatedPrize: (json['valorEstimadoProximoConcurso'] as num?)?.toDouble(),
      nextDrawDate: nextDate,
      nextContestNumber: _parseInt(json, ['numeroConcursoProximo']),
      tiers: tiers,
      accumulated: json['acumulado'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numero': number,
      'dataApuracao': date.toIso8601String(),
      'listaDeDezenas': drawnNumbers,
      if (nextEstimatedPrize != null) 'valorEstimadoProximoConcurso': nextEstimatedPrize,
      if (nextDrawDate != null) 'dataProximoConcurso': nextDrawDate!.toIso8601String(),
      if (nextContestNumber != null) 'numeroConcursoProximo': nextContestNumber,
      if (tiers.isNotEmpty) 'listaRateioPremio': tiers.map((t) => t.toJson()).toList(),
      'acumulado': accumulated,
    };
  }

  // ── parsing helpers ────────────────────────────────────────

  static List<int> _parseNumbers(Map<String, dynamic> json) {
    final field = json['listaDeDezenas'] ??
        json['dezenas'] ??
        json['listaDezenas'] ??
        json['numeros'];
    if (field == null) return [];
    if (field is List) {
      return field
          .map((e) => int.tryParse(e.toString()) ?? 0)
          .where((n) => n > 0 && n <= 25)
          .toList();
    }
    if (field is String) {
      return field
          .replaceAll(',', ' ')
          .split(' ')
          .map((e) => int.tryParse(e.trim()) ?? 0)
          .where((n) => n > 0 && n <= 25)
          .toList();
    }
    return [];
  }

  static int? _parseInt(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v == null) continue;
      final parsed = int.tryParse(v.toString());
      if (parsed != null) return parsed;
    }
    return null;
  }

  static dynamic _firstNonNull(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v != null) return v;
    }
    return null;
  }

  static DateTime? _parseDate(
    dynamic raw, {
    int? fallbackContest,
  }) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    // ISO first: that's what toJson writes, so cached results come back this way.
    final iso = DateTime.tryParse(str);
    if (iso != null) return iso;
    // Caixa API format: dd/MM/yyyy.
    final parts = str.split(RegExp(r'[/-]'));
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    if (fallbackContest != null && fallbackContest > 0) {
      // Rough estimate: draws run Mon–Sat, i.e. ~7/6 days apart.
      final base = DateTime(2024, 1, 1);
      final daysDiff = ((fallbackContest - 3000) * 7 / 6).round();
      return base.add(Duration(days: daysDiff));
    }
    return null;
  }
}

/// How many times each number 1–25 was drawn in [draws] (every number is
/// present, 0 when never drawn).
Map<int, int> drawFrequencies(Iterable<LotteryResult> draws) {
  final counts = {for (var n = 1; n <= 25; n++) n: 0};
  for (final draw in draws) {
    for (final n in draw.drawnNumbers) {
      if (n >= 1 && n <= 25) counts[n] = counts[n]! + 1;
    }
  }
  return counts;
}
