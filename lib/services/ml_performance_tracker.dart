import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ml_performance.dart';
import '../models/lottery_result.dart';
import 'ml_predictor.dart';

/// Serviço para rastrear e avaliar performance do ML predictor
class MLPerformanceTracker {
  static const String _performanceKey = 'ml_performance_history';
  static const int _maxHistory = 100;

  /// Registra uma previsão antes de um sorteio
  Future<void> recordPrediction(MLPredictor predictor) async {
    if (!predictor.isTrained) return;

    final prediction = MLPrediction(
      timestamp: DateTime.now(),
      predictedProbabilities: predictor.getAllProbabilities(),
      topPredictedNumbers: predictor.getTopPredictedNumbers(),
      overallConfidence: predictor.getConfidence(),
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final predictionsJson = prefs.getStringList('ml_pending_predictions') ?? [];
      predictionsJson.add(json.encode(prediction.toJson()));
      
      if (predictionsJson.length > 10) {
        predictionsJson.removeAt(0);
      }
      
      await prefs.setStringList('ml_pending_predictions', predictionsJson);
    } catch (e) {
      debugPrint('Erro ao registrar previsão: $e');
    }
  }

  /// Avalia a última previsão contra um resultado real
  Future<MLPerformanceResult?> evaluateLastPrediction(
    LotteryResult actualResult,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final predictionsJson = prefs.getStringList('ml_pending_predictions') ?? [];
      
      if (predictionsJson.isEmpty) return null;

      final lastPredictionJson = predictionsJson.last;
      final prediction = MLPrediction.fromJson(json.decode(lastPredictionJson));

      final top15 = prediction.topPredictedNumbers.take(15).toSet();
      final actualSet = actualResult.drawnNumbers.toSet();
      
      final correctPredictions = top15.intersection(actualSet).length;
      
      final accuracy = top15.isEmpty ? 0.0 : correctPredictions / top15.length;
      final recall = actualSet.isEmpty ? 0.0 : correctPredictions / actualSet.length;
      final f1Score = (accuracy + recall) == 0
          ? 0.0
          : (2 * accuracy * recall) / (accuracy + recall);

      final performanceResult = MLPerformanceResult(
        contestNumber: actualResult.number,
        contestDate: actualResult.date,
        actualNumbers: actualResult.drawnNumbers,
        prediction: prediction,
        correctPredictions: correctPredictions,
        accuracy: accuracy,
        recall: recall,
        f1Score: f1Score,
      );

      await _savePerformanceResult(performanceResult);

      predictionsJson.removeLast();
      await prefs.setStringList('ml_pending_predictions', predictionsJson);

      return performanceResult;
    } catch (e) {
      debugPrint('Erro ao avaliar previsão: $e');
      return null;
    }
  }

  /// Salva resultado de performance
  Future<void> _savePerformanceResult(MLPerformanceResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_performanceKey) ?? [];
      historyJson.add(json.encode(result.toJson()));

      if (historyJson.length > _maxHistory) {
        historyJson.removeAt(0);
      }

      await prefs.setStringList(_performanceKey, historyJson);
    } catch (e) {
      debugPrint('Erro ao salvar resultado de performance: $e');
    }
  }

  /// Retorna histórico de performance
  Future<List<MLPerformanceResult>> getPerformanceHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_performanceKey) ?? [];
      
      return historyJson
          .map((jsonStr) => MLPerformanceResult.fromJson(json.decode(jsonStr)))
          .toList()
        ..sort((a, b) => b.contestNumber.compareTo(a.contestNumber));
    } catch (e) {
      debugPrint('Erro ao carregar histórico: $e');
      return [];
    }
  }

  /// Calcula estatísticas agregadas de performance
  Future<MLPerformanceStats> getPerformanceStats() async {
    final history = await getPerformanceHistory();
    
    if (history.isEmpty) {
      return MLPerformanceStats(
        totalEvaluations: 0,
        averageAccuracy: 0.0,
        averageRecall: 0.0,
        averageF1Score: 0.0,
        bestAccuracy: 0.0,
        worstAccuracy: 0.0,
        numberAccuracy: {},
      );
    }

    final total = history.length;
    final avgAccuracy = history.map((h) => h.accuracy).reduce((a, b) => a + b) / total;
    final avgRecall = history.map((h) => h.recall).reduce((a, b) => a + b) / total;
    final avgF1 = history.map((h) => h.f1Score).reduce((a, b) => a + b) / total;
    
    final accuracies = history.map((h) => h.accuracy).toList()..sort();
    final bestAccuracy = accuracies.last;
    final worstAccuracy = accuracies.first;

    final numberAccuracy = <int, List<double>>{};
    for (int i = 1; i <= 25; i++) {
      numberAccuracy[i] = [];
    }

    for (final result in history) {
      final topPredicted = result.prediction.topPredictedNumbers.take(15).toSet();
      final actual = result.actualNumbers.toSet();
      
      for (int i = 1; i <= 25; i++) {
        final wasPredicted = topPredicted.contains(i);
        final wasActual = actual.contains(i);
        
        if (wasPredicted) {
          numberAccuracy[i]!.add(wasActual ? 1.0 : 0.0);
        }
      }
    }

    final numberAccuracyMap = <int, int>{};
    for (final entry in numberAccuracy.entries) {
      if (entry.value.isNotEmpty) {
        final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
        numberAccuracyMap[entry.key] = (avg * 100).round();
      }
    }

    return MLPerformanceStats(
      totalEvaluations: total,
      averageAccuracy: avgAccuracy,
      averageRecall: avgRecall,
      averageF1Score: avgF1,
      bestAccuracy: bestAccuracy,
      worstAccuracy: worstAccuracy,
      numberAccuracy: numberAccuracyMap,
    );
  }

  /// Limpa histórico de performance
  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_performanceKey);
      await prefs.remove('ml_pending_predictions');
    } catch (e) {
      debugPrint('Erro ao limpar histórico: $e');
    }
  }
}
