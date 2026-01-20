import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game.dart';
import '../models/lottery_result.dart';
import '../models/generation_strategy.dart';
import '../services/lotofacil_service.dart';
import '../services/wheel_generator.dart';
import '../services/diversity_analyzer.dart';
import '../services/compression_service.dart';
import '../services/notification_service.dart';

class GameProvider with ChangeNotifier {
  final LotofacilService _lotofacilService;
  final WheelGenerator _wheelGenerator = WheelGenerator();
  final DiversityAnalyzer _diversityAnalyzer = DiversityAnalyzer();
  final CompressionService _compressionService = CompressionService();
  List<Game> _generatedGames = [];
  
  static const String _gamesKeyCompressed = 'saved_games_compressed';
  static const String _gamesKeyLegacy = 'saved_games'; // Para compatibilidade com versões antigas
  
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
  
  int? _maxGap;

  static const String _fixedKey = 'fixed_numbers';
  static const String _excludedKey = 'excluded_numbers';
  static const String _smartBalanceKey = 'smart_balance';
  static const String _strategyKey = 'generation_strategy';
  static const String _allowLowNumbersKey = 'allow_low_numbers';
  static const String _allowHighNumbersKey = 'allow_high_numbers';
  static const String _allowDecade1Key = 'allow_decade1';
  static const String _allowDecade2Key = 'allow_decade2';
  static const String _allowDecade3Key = 'allow_decade3';
  static const String _maxGapKey = 'max_gap';

  GameProvider({LotofacilService? service}) 
      : _lotofacilService = service ?? LotofacilService() {
    _loadState();
  }

  List<Game> get generatedGames => List.unmodifiable(_generatedGames);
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
  int? get maxGap => _maxGap;

  void setQuantity(int value) {
    if (value >= 15 && value <= 20) {
      _quantity = value;
      notifyListeners();
    }
  }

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
  
  int calculateAvailableNumbers() {
    final rangeExcluded = <int>{};
    if (_allowLowNumbers == false) {
      rangeExcluded.addAll({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12});
    }
    if (_allowHighNumbers == false) {
      rangeExcluded.addAll({13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25});
    }
    if (_allowDecade1 == false) {
      rangeExcluded.addAll({1, 2, 3, 4, 5, 6, 7, 8, 9});
    }
    if (_allowDecade2 == false) {
      rangeExcluded.addAll({10, 11, 12, 13, 14, 15, 16, 17, 18, 19});
    }
    if (_allowDecade3 == false) {
      rangeExcluded.addAll({20, 21, 22, 23, 24, 25});
    }
    
    final allExcluded = _excludedNumbers.union(rangeExcluded);
    return 25 - allExcluded.length;
  }
  
  Map<String, dynamic> getExclusionDetails() {
    final rangeExcluded = <int>{};
    final activeFilters = <String>[];
    
    if (_allowLowNumbers == false) {
      rangeExcluded.addAll({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12});
      activeFilters.add('Números Baixos (1-12)');
    }
    if (_allowHighNumbers == false) {
      rangeExcluded.addAll({13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25});
      activeFilters.add('Números Altos (13-25)');
    }
    if (_allowDecade1 == false) {
      rangeExcluded.addAll({1, 2, 3, 4, 5, 6, 7, 8, 9});
      activeFilters.add('Década 1 (1-9)');
    }
    if (_allowDecade2 == false) {
      rangeExcluded.addAll({10, 11, 12, 13, 14, 15, 16, 17, 18, 19});
      activeFilters.add('Década 2 (10-19)');
    }
    if (_allowDecade3 == false) {
      rangeExcluded.addAll({20, 21, 22, 23, 24, 25});
      activeFilters.add('Década 3 (20-25)');
    }
    
    final allExcluded = _excludedNumbers.union(rangeExcluded);
    final available = 25 - allExcluded.length;
    
    return {
      'available': available,
      'excludedByFilters': rangeExcluded.length,
      'excludedManually': _excludedNumbers.length,
      'totalExcluded': allExcluded.length,
      'activeFilters': activeFilters,
    };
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

  void setMaxGap(int? value) {
    _maxGap = value;
    _saveFilters();
    notifyListeners();
  }

  void toggleFixedNumber(int number) {
    if (_fixedNumbers.contains(number)) {
      _fixedNumbers.remove(number);
    } else {
      if (_excludedNumbers.contains(number)) {
        _excludedNumbers.remove(number);
      }
      if (_fixedNumbers.length < _quantity) {
         _fixedNumbers.add(number);
      }
    }
    _saveFilters();
    notifyListeners();
  }

  void toggleExcludedNumber(int number) {
    if (_excludedNumbers.contains(number)) {
      _excludedNumbers.remove(number);
    } else {
      if (_fixedNumbers.contains(number)) {
        _fixedNumbers.remove(number);
      }
      _excludedNumbers.add(number);
    }
    _saveFilters();
    notifyListeners();
  }
  
  void clearFilters() {
      _fixedNumbers.clear();
      _excludedNumbers.clear();
      _allowLowNumbers = null;
      _allowHighNumbers = null;
      _allowDecade1 = null;
      _allowDecade2 = null;
      _allowDecade3 = null;
      _maxGap = null;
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

  bool _isTooSimilar(Game newGame, {double threshold = 0.7}) {
    return _generatedGames.any((existingGame) {
      return _diversityAnalyzer.areTooSimilar(newGame, existingGame,
          threshold: threshold);
    });
  }

  void generateGame() {
    try {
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
        maxGap: _maxGap,
      );
      
      if (_isDuplicate(game)) {
        throw Exception('Jogo duplicado. Tente novamente.');
      }
      
      if (_isTooSimilar(game, threshold: 0.7)) {
        throw Exception('Jogo muito similar. Tente novamente.');
      }
      
      final gameWithStrategy = game.copyWith(generationStrategy: _strategy);
      _generatedGames.add(gameWithStrategy);
      _saveGames();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void generateMultipleGames(int count) {
    try {
      final games = _lotofacilService.generateMultipleGames(
        _quantity, 
        count,
        fixedNumbers: _fixedNumbers,
        excludedNumbers: _excludedNumbers,
        smartBalance: _smartBalance,
        strategy: _strategy,
        allowLowNumbers: _allowLowNumbers,
        allowHighNumbers: _allowHighNumbers,
        allowDecade1: _allowDecade1,
        allowDecade2: _allowDecade2,
        allowDecade3: _allowDecade3,
        maxGap: _maxGap,
      );
      
      final uniqueGames = <Game>[];
      for (final game in games) {
        if (!_isDuplicate(game) && !_isTooSimilar(game, threshold: 0.7)) {
          uniqueGames.add(game.copyWith(generationStrategy: _strategy));
        }
      }
      
      _generatedGames.addAll(uniqueGames);
      _saveGames();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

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
    
    _generatedGames = _generatedGames.map((game) {
      final matches = game.numbers
          .where((n) => result.drawnNumbers.contains(n))
          .toList();
      matches.sort();
      
      return game.copyWith(
        matches: matches,
        matchesCount: matches.length,
        checkedContestNumber: result.number,
      );
    }).toList();
    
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

  void checkGame(int index, LotteryResult result) {
    if (index < 0 || index >= _generatedGames.length) return;

    final game = _generatedGames[index];
    final matches = game.numbers
        .where((n) => result.drawnNumbers.contains(n))
        .toList();
    matches.sort();

    _generatedGames[index] = game.copyWith(
      matches: matches,
      matchesCount: matches.length,
      checkedContestNumber: result.number,
    );
    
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

  Future<void> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Tenta carregar dados comprimidos primeiro
      final compressedData = prefs.getString(_gamesKeyCompressed);
      if (compressedData != null) {
        try {
          final gamesJson = _compressionService.decompressStringList(compressedData);
          _generatedGames = gamesJson
              .map((str) => Game.fromJson(json.decode(str)))
              .toList();
        } catch (e) {
          debugPrint('Erro ao descomprimir jogos: $e');
          // Tenta carregar formato legado
          final gamesJson = prefs.getStringList(_gamesKeyLegacy);
          if (gamesJson != null) {
            _generatedGames = gamesJson
                .map((str) => Game.fromJson(json.decode(str)))
                .toList();
          }
        }
      } else {
        // Tenta carregar formato legado (compatibilidade)
        final gamesJson = prefs.getStringList(_gamesKeyLegacy);
        if (gamesJson != null) {
          _generatedGames = gamesJson
              .map((str) => Game.fromJson(json.decode(str)))
              .toList();
        }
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
      
      if (prefs.containsKey(_maxGapKey)) {
        _maxGap = prefs.getInt(_maxGapKey);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar estado: $e');
    }
  }

  Future<void> _saveGames() async {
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

  Future<void> saveGames() => _saveGames();

  void addGames(List<Game> games) {
    _generatedGames.addAll(games);
    _saveGames();
    notifyListeners();
  }

  void generateAbbreviatedWheel({
    required Set<int> selectedNumbers,
    int? maxGames,
    int guarantee = 11,
  }) {
    try {
      final games = _wheelGenerator.generateAbbreviatedWheel(
        selectedNumbers: selectedNumbers,
        quantity: _quantity,
        guarantee: guarantee,
        maxGames: maxGames,
      );
      
      final uniqueGames = games.where((game) => !_isDuplicate(game)).toList();
      _generatedGames.addAll(uniqueGames);
      _saveGames();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void generateFullWheel({required Set<int> selectedNumbers}) {
    try {
      final wheelSize = _wheelGenerator.calculateFullWheelSize(
        selectedNumbers.length,
        _quantity,
      );
      
      if (wheelSize > 1000) {
        throw Exception(
            'Rodízio completo geraria muitos jogos. Use rodízio abreviado ou selecione menos números.');
      }
      
      final games = _wheelGenerator.generateFullWheel(
        selectedNumbers: selectedNumbers,
        quantity: _quantity,
      );
      
      _generatedGames.addAll(games);
      _saveGames();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  int calculateFullWheelSize(Set<int> selectedNumbers) {
    return _wheelGenerator.calculateFullWheelSize(
      selectedNumbers.length,
      _quantity,
    );
  }
  
  Future<void> _saveFilters() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_fixedKey, _fixedNumbers.map((e) => e.toString()).toList());
        await prefs.setStringList(_excludedKey, _excludedNumbers.map((e) => e.toString()).toList());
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
        if (_maxGap != null) {
          await prefs.setInt(_maxGapKey, _maxGap!);
        } else {
          await prefs.remove(_maxGapKey);
        }
      } catch (e) {
        debugPrint('Erro ao salvar filtros: $e');
      }
  }
}
