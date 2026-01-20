import 'dart:math';
import '../models/game.dart';

enum WheelType {
  abbreviated,
  full,
}

class WheelGenerator {
  final Random _random;

  WheelGenerator({Random? random}) : _random = random ?? Random();

  List<Game> generateAbbreviatedWheel({
    required Set<int> selectedNumbers,
    required int quantity,
    int guarantee = 11,
    int? maxGames,
  }) {
    if (selectedNumbers.length < quantity) {
      throw ArgumentError('Selecione mais números');
    }

    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('Quantidade deve estar entre 15 e 20');
    }

    final games = <Game>[];
    final numbersList = selectedNumbers.toList()..sort();
    final maxIterations = maxGames ?? 100;
    final usedCombinations = <Set<int>>{};

    for (int i = 0; i < maxIterations; i++) {
      final gameNumbers = _selectDiverseNumbers(numbersList, quantity, usedCombinations);
      
      if (gameNumbers.length == quantity) {
        final combination = gameNumbers.toSet();
        if (!usedCombinations.contains(combination)) {
          usedCombinations.add(combination);
          final sorted = gameNumbers.toList()..sort();
          games.add(Game(numbers: sorted));
        }
      }
    }

    return games;
  }

  List<Game> generateFullWheel({
    required Set<int> selectedNumbers,
    required int quantity,
  }) {
    if (selectedNumbers.length < quantity) {
      throw ArgumentError('Selecione mais números');
    }

    if (quantity < 15 || quantity > 20) {
      throw ArgumentError('Quantidade deve estar entre 15 e 20');
    }

    final numbersList = selectedNumbers.toList()..sort();
    final games = <Game>[];
    _generateCombinations(numbersList, quantity, [], games);

    return games;
  }

  void _generateCombinations(
    List<int> numbers,
    int k,
    List<int> current,
    List<Game> games,
  ) {
    if (current.length == k) {
      final sorted = List<int>.from(current)..sort();
      games.add(Game(numbers: sorted));
      return;
    }

    if (numbers.isEmpty) return;

    final remaining = numbers.length;
    final needed = k - current.length;

    if (remaining < needed) return;

    final first = numbers.first;
    final rest = numbers.sublist(1);
    _generateCombinations(rest, k, [...current, first], games);
    _generateCombinations(rest, k, current, games);
  }

  Set<int> _selectDiverseNumbers(
    List<int> availableNumbers,
    int quantity,
    Set<Set<int>> usedCombinations,
  ) {
    final selected = <int>{};
    final usageCount = <int, int>{};
    for (final combo in usedCombinations) {
      for (final num in combo) {
        usageCount[num] = (usageCount[num] ?? 0) + 1;
      }
    }

    final sortedByUsage = List<int>.from(availableNumbers)
      ..sort((a, b) {
        final aCount = usageCount[a] ?? 0;
        final bCount = usageCount[b] ?? 0;
        return aCount.compareTo(bCount);
      });

    while (selected.length < quantity && sortedByUsage.isNotEmpty) {
      if (_random.nextDouble() < 0.7 && sortedByUsage.isNotEmpty) {
        selected.add(sortedByUsage.removeAt(0));
      } else {
        final index = _random.nextInt(sortedByUsage.length);
        selected.add(sortedByUsage.removeAt(index));
      }
    }

    return selected;
  }

  int calculateFullWheelSize(int totalNumbers, int quantity) {
    if (totalNumbers < quantity) return 0;
    int result = 1;
    for (int i = 0; i < quantity; i++) {
      result = result * (totalNumbers - i) ~/ (i + 1);
    }
    
    return result;
  }

  bool isValidForWheel(Set<int> numbers, int quantity) {
    return numbers.length >= quantity && 
           numbers.every((n) => n >= 1 && n <= 25);
  }
}
