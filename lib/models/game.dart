import 'package:flutter/foundation.dart';
import 'generation_strategy.dart';

/// Sentinel value to represent explicit null in copyWith
class _Sentinel {
  const _Sentinel();
}

const _sentinel = _Sentinel();

/// Modelo para representar um jogo gerado da Lotofácil
class Game {
  final List<int> numbers;
  final DateTime createdAt;
  final GenerationStrategy? generationStrategy;

  final List<int>? matches;
  final int? matchesCount;
  final int? checkedContestNumber;

  /// When the user marked the game as actually bet on (or when it was read
  /// from a receipt). Null for games only generated. Drives spending control.
  final DateTime? playedAt;

  /// True when the game passed all smart-balance checks. False indicates a
  /// best-effort fallback returned after exhausting balanced attempts. Not
  /// persisted — only meaningful for freshly generated games.
  final bool meetsBalanceCriteria;

  Game({
    required this.numbers,
    DateTime? createdAt,
    this.generationStrategy,
    this.matches,
    this.matchesCount,
    this.checkedContestNumber,
    this.playedAt,
    this.meetsBalanceCriteria = true,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Retorna os números ordenados
  List<int> get sortedNumbers {
    final sorted = List<int>.from(numbers);
    sorted.sort();
    return sorted;
  }

  /// True for a playable Lotofácil game: 15–20 distinct numbers in 1..25.
  bool get isValid =>
      numbers.length >= 15 &&
      numbers.length <= 20 &&
      numbers.toSet().length == numbers.length &&
      numbers.every((n) => n >= 1 && n <= 25);

  /// Formata os números como string (ex: "01 02 05 10")
  String get formattedNumbers {
    return sortedNumbers.map((n) => n.toString().padLeft(2, '0')).join(' ');
  }
  
  /// Creates a copy with optional field updates.
  /// Pass explicit null to clear nullable fields.
  Game copyWith({
    List<int>? numbers,
    DateTime? createdAt,
    GenerationStrategy? generationStrategy,
    Object? matches = _sentinel,
    Object? matchesCount = _sentinel,
    Object? checkedContestNumber = _sentinel,
    Object? playedAt = _sentinel,
    bool? meetsBalanceCriteria,
  }) {
    return Game(
      numbers: numbers ?? this.numbers,
      createdAt: createdAt ?? this.createdAt,
      generationStrategy: generationStrategy ?? this.generationStrategy,
      matches: matches == _sentinel ? this.matches : matches as List<int>?,
      matchesCount: matchesCount == _sentinel ? this.matchesCount : matchesCount as int?,
      checkedContestNumber: checkedContestNumber == _sentinel ? this.checkedContestNumber : checkedContestNumber as int?,
      playedAt: playedAt == _sentinel ? this.playedAt : playedAt as DateTime?,
      meetsBalanceCriteria: meetsBalanceCriteria ?? this.meetsBalanceCriteria,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Game &&
        listEquals(other.numbers, numbers) &&
        other.createdAt == createdAt &&
        listEquals(other.matches, matches) &&
        other.checkedContestNumber == checkedContestNumber;
  }

  @override
  int get hashCode => Object.hash(numbers, createdAt, matches, checkedContestNumber);

  @override
  String toString() => 'Game(numbers: $numbers, matches: $matchesCount)';

  Map<String, dynamic> toJson() {
    return {
      'numbers': numbers,
      'createdAt': createdAt.toIso8601String(),
      if (generationStrategy != null) 'generationStrategy': generationStrategy!.index,
      if (matches != null) 'matches': matches,
      if (matchesCount != null) 'matchesCount': matchesCount,
      if (checkedContestNumber != null) 'checkedContestNumber': checkedContestNumber,
      if (playedAt != null) 'playedAt': playedAt!.toIso8601String(),
    };
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    final strategyIndex = json['generationStrategy'];
    return Game(
      numbers: List<int>.from(json['numbers']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      generationStrategy: strategyIndex is int &&
              strategyIndex >= 0 &&
              strategyIndex < GenerationStrategy.values.length
          ? GenerationStrategy.values[strategyIndex]
          : null,
      matches: json['matches'] != null ? List<int>.from(json['matches']) : null,
      matchesCount: json['matchesCount'],
      checkedContestNumber: json['checkedContestNumber'],
      playedAt: DateTime.tryParse(json['playedAt']?.toString() ?? ''),
    );
  }
}
