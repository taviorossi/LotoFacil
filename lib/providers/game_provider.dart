import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../exceptions/game_exception.dart';
import '../models/game.dart';
import '../models/lottery_result.dart';
import '../models/generation_strategy.dart';
import '../services/game_quality_analyzer.dart';
import '../services/lotofacil_service.dart';
import '../services/wheel_generator.dart';
import '../services/compression_service.dart';
import '../services/notification_service.dart';

class GameProvider with ChangeNotifier {
  final LotofacilService _lotofacilService;
  final CompressionService _compressionService = CompressionService();
  List<Game> _generatedGames = [];
  late final Future<void> _loaded;

  static const String _gamesKeyCompressed = 'saved_games_compressed';
  static const String _gamesKeyLegacy = 'saved_games'; // Para compatibilidade com versões antigas
  static const String _gamesKeyCorruptBackup = 'saved_games_corrupt_backup';

  /// Candidates tried per requested game before giving up on finding one
  /// that is distinct enough from the existing games.
  static const int _attemptsPerGame = 12;

  Set<int> _fixedNumbers = {};
  Set<int> _excludedNumbers = {};
  int _quantity = 15;
  bool _smartBalance = true;
  GenerationStrategy _strategy = GenerationStrategy.balanced;
  
  bool? _allowLowNumbers;
  bool? _allowHighNumbers;
  bool? _allowDecade1;
  bool? _allowDecade2;
  bool? _allowDecade3;


  bool _lastGenerationWasBestEffort = false;

  static const String _fixedKey = 'fixed_numbers';
  static const String _excludedKey = 'excluded_numbers';
  static const String _smartBalanceKey = 'smart_balance';
  static const String _strategyKey = 'generation_strategy';
  static const String _allowLowNumbersKey = 'allow_low_numbers';
  static const String _allowHighNumbersKey = 'allow_high_numbers';
  static const String _allowDecade1Key = 'allow_decade1';
  static const String _allowDecade2Key = 'allow_decade2';
  static const String _allowDecade3Key = 'allow_decade3';
  /// Filter older versions stored; nothing sets it any more.
  static const String _legacyMaxGapKey = 'max_gap';
  static const String _quantityKey = 'game_quantity';

  GameProvider({LotofacilService? service})
      : _lotofacilService = service ?? LotofacilService() {
    _loaded = _loadState();
  }

  List<Game> get generatedGames => List.unmodifiable(_generatedGames);

  /// Saved games that won a prize (11+ hits) in their checked contest.
  int get winningGames =>
      _generatedGames.where((g) => (g.matchesCount ?? 0) >= 11).length;

  /// Most hits among checked games; 0 when none was checked.
  int get bestScore => _generatedGames.fold(
      0, (best, g) => (g.matchesCount ?? 0) > best ? g.matchesCount! : best);

  /// Quality analyzer backed by the same (loaded) statistics the generator
  /// uses, so scores shown in the UI match the ones used during generation.
  GameQualityAnalyzer get qualityAnalyzer => _lotofacilService.qualityAnalyzer;
  Set<int> get fixedNumbers => Set.unmodifiable(_fixedNumbers);
  Set<int> get excludedNumbers => Set.unmodifiable(_excludedNumbers);
  int get quantity => _quantity;
  bool get smartBalance => _smartBalance;
  GenerationStrategy get strategy => _strategy;
  bool? get allowLowNumbers => _allowLowNumbers;
  bool? get allowHighNumbers => _allowHighNumbers;
  bool? get allowDecade1 => _allowDecade1;
  bool? get allowDecade2 => _allowDecade2;
  bool? get allowDecade3 => _allowDecade3;

  /// True when the most recent call to generateGame / generateMultipleGames
  /// produced at least one game that did not satisfy smart-balance criteria
  /// (the service exhausted attempts and returned a best-effort fallback).
  /// UI can read this to warn the user that filters were too tight.
  bool get lastGenerationWasBestEffort => _lastGenerationWasBestEffort;

  /// Returns false (and changes nothing) when [value] is out of range or
  /// smaller than the number of fixed numbers currently selected.
  bool setQuantity(int value) {
    if (value < 15 || value > 20) return false;
    if (_fixedNumbers.length > value) return false;
    _quantity = value;
    _saveFilters();
    notifyListeners();
    return true;
  }

  /// Maximum numbers that can be excluded while still leaving enough to
  /// fill a game of the current size.
  int get maxExcluded => 25 - _quantity;

  void toggleSmartBalance(bool value) {
    _smartBalance = value;
    _saveFilters();
    notifyListeners();
  }

  void setStrategy(GenerationStrategy strategy) {
    _strategy = strategy;
    _saveFilters();
    notifyListeners();
  }

  void setAllowLowNumbers(bool? value) {
    _allowLowNumbers = value;
    _saveFilters();
    notifyListeners();
  }

  void setAllowHighNumbers(bool? value) {
    _allowHighNumbers = value;
    _saveFilters();
    notifyListeners();
  }
  
  void setAllowDecade1(bool? value) {
    _allowDecade1 = value;
    _saveFilters();
    notifyListeners();
  }

  void setAllowDecade2(bool? value) {
    _allowDecade2 = value;
    _saveFilters();
    notifyListeners();
  }

  void setAllowDecade3(bool? value) {
    _allowDecade3 = value;
    _saveFilters();
    notifyListeners();
  }

  /// Returns false when the number could not be added because the fixed set
  /// is already as large as the game.
  bool toggleFixedNumber(int number) {
    if (_fixedNumbers.contains(number)) {
      _fixedNumbers.remove(number);
    } else {
      if (_fixedNumbers.length >= _quantity) return false;
      _excludedNumbers.remove(number);
      _fixedNumbers.add(number);
    }
    _saveFilters();
    notifyListeners();
    return true;
  }

  /// Returns false when the number could not be excluded because the cap
  /// ([maxExcluded]) has been reached.
  bool toggleExcludedNumber(int number) {
    if (_excludedNumbers.contains(number)) {
      _excludedNumbers.remove(number);
    } else {
      if (_excludedNumbers.length >= maxExcluded) return false;
      if (_fixedNumbers.contains(number)) {
        _fixedNumbers.remove(number);
      }
      _excludedNumbers.add(number);
    }
    _saveFilters();
    notifyListeners();
    return true;
  }
  
  void clearFilters() {
      _fixedNumbers.clear();
      _excludedNumbers.clear();
      _allowLowNumbers = null;
      _allowHighNumbers = null;
      _allowDecade1 = null;
      _allowDecade2 = null;
      _allowDecade3 = null;
      _saveFilters();
      notifyListeners();
  }

  bool _isDuplicate(Game newGame) {
    final newNumbers = newGame.sortedNumbers;
    return _generatedGames.any((existingGame) {
      final existingNumbers = existingGame.sortedNumbers;
      if (newNumbers.length != existingNumbers.length) return false;
      for (int i = 0; i < newNumbers.length; i++) {
        if (newNumbers[i] != existingNumbers[i]) return false;
      }
      return true;
    });
  }

  /// How many numbers a new game must differ by from every existing game of
  /// the same size. Scales with how much room the game actually has: two
  /// 20-number games can differ by at most 5, and fixed numbers shrink the
  /// free part further. Never below 1, so exact duplicates are always caught.
  int _minDifferingNumbers() {
    final freePicks = _quantity - _fixedNumbers.length;
    final freePool = 25 - _fixedNumbers.length - _excludedNumbers.length;
    final maxPossibleDiff = min(freePicks, freePool - freePicks);
    final target = (3 * (25 - _quantity) + 9) ~/ 10; // ceil(30% of 25-q)
    return target.clamp(1, max(1, maxPossibleDiff ~/ 2));
  }

  bool _isTooSimilar(Game candidate, Iterable<Game> others) {
    final minDiff = _minDifferingNumbers();
    final numbers = candidate.numbers.toSet();
    return others.any((other) {
      if (other.numbers.length != numbers.length) return false;
      final shared = other.numbers.where(numbers.contains).length;
      return numbers.length - shared < minDiff;
    });
  }

  /// Generates [count] games that differ enough from the saved games and
  /// from each other, saves them and returns exactly the games added (fewer
  /// than [count] only if the filters leave too little room). Throws
  /// [GameGenerationException] when not even one game could be produced.
  List<Game> _generateDistinct(int count) {
    final batch = <Game>[];
    var attemptsLeft = count * _attemptsPerGame;
    while (batch.length < count && attemptsLeft-- > 0) {
      final game = _lotofacilService.generateGame(
        _quantity,
        fixedNumbers: _fixedNumbers,
        excludedNumbers: _excludedNumbers,
        smartBalance: _smartBalance,
        strategy: _strategy,
        allowLowNumbers: _allowLowNumbers,
        allowHighNumbers: _allowHighNumbers,
        allowDecade1: _allowDecade1,
        allowDecade2: _allowDecade2,
        allowDecade3: _allowDecade3,
        previousGames: [..._generatedGames, ...batch],
      );
      if (_isTooSimilar(game, _generatedGames) || _isTooSimilar(game, batch)) {
        continue;
      }
      batch.add(game.copyWith(generationStrategy: _strategy));
    }

    if (batch.isEmpty) {
      throw GameGenerationException(
        'Não foi possível gerar um jogo diferente dos já salvos.',
        code: GameGenerationError.tooSimilar,
      );
    }

    _generatedGames.addAll(batch);
    _lastGenerationWasBestEffort = batch.any((g) => !g.meetsBalanceCriteria);
    _saveGames();
    notifyListeners();
    return batch;
  }

  Game generateGame() => _generateDistinct(1).single;

  /// Returns the games actually added; may be fewer than [count].
  /// Most games the generator screen offers in one batch.
  static const int maxBatch = 20;

  List<Game> generateMultipleGames(int count) => _generateDistinct(count);

  void clearGames() {
    _generatedGames.clear();
    _saveGames();
    notifyListeners();
  }

  void removeGame(int index) {
      if (index >= 0 && index < _generatedGames.length) {
          _generatedGames.removeAt(index);
          _saveGames();
          notifyListeners();
      }
  }

  void checkGames(LotteryResult result) {
    final previousPrizeGames = _generatedGames
        .where((g) => g.checkedContestNumber == result.number && (g.matchesCount ?? 0) >= 11)
        .toList();
    
    _generatedGames =
        _generatedGames.map((game) => _checkedAgainst(game, result)).toList();
    
    // Verifica se há jogos premiados (11+ acertos)
    final prizeGames = _generatedGames
        .where((g) => g.checkedContestNumber == result.number && (g.matchesCount ?? 0) >= 11)
        .toList();
    
    // Notifica apenas se descobriu novos prêmios (não havia prêmios antes)
    if (prizeGames.isNotEmpty && previousPrizeGames.isEmpty) {
      NotificationService().notifyPrize(prizeGames, result);
    }
    
    _saveGames();
    notifyListeners();
  }

  /// Checks only the game at [index] against [result] (the per-card
  /// "Conferir" button). Returns the checked game, or null for a bad index.
  Game? checkGame(int index, LotteryResult result) {
    if (index < 0 || index >= _generatedGames.length) return null;
    final checked = _checkedAgainst(_generatedGames[index], result);
    _generatedGames[index] = checked;
    _saveGames();
    notifyListeners();
    return checked;
  }

  Game _checkedAgainst(Game game, LotteryResult result) {
    final matches = game.numbers
        .where((n) => result.drawnNumbers.contains(n))
        .toList()
      ..sort();
    return game.copyWith(
      matches: matches,
      matchesCount: matches.length,
      checkedContestNumber: result.number,
    );
  }

  /// Adds games read from a lottery receipt. When the result of the
  /// receipt's contest is already known, they are saved checked against it.
  /// Returns how many were added (repeats of saved games are skipped).
  int addTicketGames(List<Game> games, {LotteryResult? result}) {
    // A receipt is a bet that was actually made.
    final now = DateTime.now();
    return addGames([
      for (final game in games)
        (result == null ? game : _checkedAgainst(game, result)).copyWith(playedAt: now),
    ]);
  }

  /// Marks the game at [index] as actually bet on (or not), for spending
  /// control.
  void setPlayed(int index, bool played) {
    if (index < 0 || index >= _generatedGames.length) return;
    _generatedGames[index] =
        _generatedGames[index].copyWith(playedAt: played ? DateTime.now() : null);
    _saveGames();
    notifyListeners();
  }

  void clearChecks() {
    bool changed = false;
    _generatedGames = _generatedGames.map((game) {
      if (game.matches != null || game.checkedContestNumber != null) {
        changed = true;
        return game.copyWith(
          matches: null,
          matchesCount: null,
          checkedContestNumber: null,
        );
      }
      return game;
    }).toList();
    
    if (changed) {
      _saveGames();
      notifyListeners();
    }
  }

  /// Parses each stored record on its own so one bad record doesn't discard
  /// the rest. Invalid games (wrong size, out-of-range or repeated numbers)
  /// are skipped.
  List<Game> _parseGames(List<String> records) {
    final games = <Game>[];
    for (final record in records) {
      try {
        final game = Game.fromJson(json.decode(record));
        if (game.isValid) games.add(game);
      } catch (e) {
        debugPrint('Jogo salvo ignorado (registro inválido): $e');
      }
    }
    return games;
  }

  Future<void> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Tenta carregar dados comprimidos primeiro
      List<Game> loaded = const [];
      final compressedData = prefs.getString(_gamesKeyCompressed);
      if (compressedData != null) {
        try {
          loaded = _parseGames(
              _compressionService.decompressStringList(compressedData));
        } catch (e) {
          debugPrint('Erro ao descomprimir jogos: $e');
          // Keep the unreadable blob so the next save can't destroy it.
          await prefs.setString(_gamesKeyCorruptBackup, compressedData);
          final legacy = prefs.getStringList(_gamesKeyLegacy);
          if (legacy != null) loaded = _parseGames(legacy);
        }
      } else {
        // Tenta carregar formato legado (compatibilidade)
        final legacy = prefs.getStringList(_gamesKeyLegacy);
        if (legacy != null) loaded = _parseGames(legacy);
      }
      // Games generated before loading finished are kept after the saved ones.
      _generatedGames = [...loaded, ..._generatedGames];

      final savedQuantity = prefs.getInt(_quantityKey);
      if (savedQuantity != null && savedQuantity >= 15 && savedQuantity <= 20) {
        _quantity = savedQuantity;
      }

      final fixedList = prefs.getStringList(_fixedKey);
      if (fixedList != null) {
          _fixedNumbers = fixedList.map((e) => int.parse(e)).toSet();
      }
      
      final excludedList = prefs.getStringList(_excludedKey);
      if (excludedList != null) {
          _excludedNumbers = excludedList.map((e) => int.parse(e)).toSet();
      }
      
      _smartBalance = prefs.getBool(_smartBalanceKey) ?? true;
      
      final strategyIndex = prefs.getInt(_strategyKey);
      if (strategyIndex != null && strategyIndex >= 0 && strategyIndex < GenerationStrategy.values.length) {
        _strategy = GenerationStrategy.values[strategyIndex];
      }
      
      if (prefs.containsKey(_allowLowNumbersKey)) {
        _allowLowNumbers = prefs.getBool(_allowLowNumbersKey);
      }
      if (prefs.containsKey(_allowHighNumbersKey)) {
        _allowHighNumbers = prefs.getBool(_allowHighNumbersKey);
      }
      if (prefs.containsKey(_allowDecade1Key)) {
        _allowDecade1 = prefs.getBool(_allowDecade1Key);
      }
      if (prefs.containsKey(_allowDecade2Key)) {
        _allowDecade2 = prefs.getBool(_allowDecade2Key);
      }
      if (prefs.containsKey(_allowDecade3Key)) {
        _allowDecade3 = prefs.getBool(_allowDecade3Key);
      }
      
      await prefs.remove(_legacyMaxGapKey);

      // Older versions didn't persist the quantity, so the fixed set can be
      // larger than the restored game size; grow the game to fit it.
      if (_fixedNumbers.length > _quantity) {
        _quantity = min(20, _fixedNumbers.length);
        if (_fixedNumbers.length > 20) {
          _fixedNumbers = (_fixedNumbers.toList()..sort()).take(20).toSet();
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar estado: $e');
    }
  }

  Future<void> _saveGames() async {
    // Saving before the initial load completes would overwrite stored games.
    await _loaded;
    try {
      final prefs = await SharedPreferences.getInstance();
      final gamesJson = _generatedGames
          .map((game) => json.encode(game.toJson()))
          .toList();
      
      // Comprime os dados para economizar espaço
      try {
        final compressedData = _compressionService.compressStringList(gamesJson);
        await prefs.setString(_gamesKeyCompressed, compressedData);
        
        // Remove dados legados para economizar espaço
        await prefs.remove(_gamesKeyLegacy);
      } catch (e) {
        debugPrint('Erro ao comprimir jogos, salvando sem compressão: $e');
        // Fallback: salva sem compressão em caso de erro
        await prefs.setStringList(_gamesKeyLegacy, gamesJson);
      }
    } catch (e) {
      debugPrint('Erro ao salvar jogos: $e');
    }
  }

  /// Adds valid games that aren't already saved; returns how many were added.
  /// How many of [games] [addGames] would actually add (valid, not saved yet).
  int countNew(List<Game> games) => games.where((g) => g.isValid && !_isDuplicate(g)).length;

  int addGames(List<Game> games) {
    var added = 0;
    for (final game in games) {
      if (!game.isValid || _isDuplicate(game)) continue;
      _generatedGames.add(game);
      added++;
    }
    if (added > 0) {
      _saveGames();
      notifyListeners();
    }
    return added;
  }

  /// Largest wheel the app will save; bigger ones are shown with their cost
  /// but can't be generated.
  static const int maxWheelGames = 1000;

  /// Builds a guaranteed wheel off the UI thread (the covering search can
  /// take a moment on slow phones).
  Future<Wheel> buildWheel(List<int> numbers, int guarantee) =>
      Isolate.run(() => WheelGenerator.build(numbers, guarantee));

  /// Saves a wheel's games; returns how many were new.
  int saveWheel(Wheel wheel) =>
      addGames([for (final numbers in wheel.games) Game(numbers: numbers)]);

  Future<void> _saveFilters() async {
      await _loaded;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_fixedKey, _fixedNumbers.map((e) => e.toString()).toList());
        await prefs.setStringList(_excludedKey, _excludedNumbers.map((e) => e.toString()).toList());
        await prefs.setInt(_quantityKey, _quantity);
        await prefs.setBool(_smartBalanceKey, _smartBalance);
        await prefs.setInt(_strategyKey, _strategy.index);
        
        if (_allowLowNumbers != null) {
          await prefs.setBool(_allowLowNumbersKey, _allowLowNumbers!);
        } else {
          await prefs.remove(_allowLowNumbersKey);
        }
        if (_allowHighNumbers != null) {
          await prefs.setBool(_allowHighNumbersKey, _allowHighNumbers!);
        } else {
          await prefs.remove(_allowHighNumbersKey);
        }
        if (_allowDecade1 != null) {
          await prefs.setBool(_allowDecade1Key, _allowDecade1!);
        } else {
          await prefs.remove(_allowDecade1Key);
        }
        if (_allowDecade2 != null) {
          await prefs.setBool(_allowDecade2Key, _allowDecade2!);
        } else {
          await prefs.remove(_allowDecade2Key);
        }
        if (_allowDecade3 != null) {
          await prefs.setBool(_allowDecade3Key, _allowDecade3!);
        } else {
          await prefs.remove(_allowDecade3Key);
        }
      } catch (e) {
        debugPrint('Erro ao salvar filtros: $e');
      }
  }
}
