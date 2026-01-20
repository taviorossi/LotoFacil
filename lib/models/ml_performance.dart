/// Representa uma previsão do ML
class MLPrediction {
  final DateTime timestamp;
  final Map<int, double> predictedProbabilities;
  final List<int> topPredictedNumbers;
  final double overallConfidence;

  MLPrediction({
    required this.timestamp,
    required this.predictedProbabilities,
    required this.topPredictedNumbers,
    required this.overallConfidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'predictedProbabilities': predictedProbabilities.map(
        (k, v) => MapEntry(k.toString(), v),
      ),
      'topPredictedNumbers': topPredictedNumbers,
      'overallConfidence': overallConfidence,
    };
  }

  factory MLPrediction.fromJson(Map<String, dynamic> json) {
    return MLPrediction(
      timestamp: DateTime.parse(json['timestamp']),
      predictedProbabilities: (json['predictedProbabilities'] as Map)
          .map((k, v) => MapEntry(int.parse(k.toString()), (v as num).toDouble())),
      topPredictedNumbers: List<int>.from(json['topPredictedNumbers']),
      overallConfidence: (json['overallConfidence'] as num).toDouble(),
    );
  }
}

/// Representa o resultado de uma avaliação de performance
class MLPerformanceResult {
  final int contestNumber;
  final DateTime contestDate;
  final List<int> actualNumbers;
  final MLPrediction prediction;
  final int correctPredictions;
  final double accuracy;
  final double recall;
  final double f1Score;

  MLPerformanceResult({
    required this.contestNumber,
    required this.contestDate,
    required this.actualNumbers,
    required this.prediction,
    required this.correctPredictions,
    required this.accuracy,
    required this.recall,
    required this.f1Score,
  });

  Map<String, dynamic> toJson() {
    return {
      'contestNumber': contestNumber,
      'contestDate': contestDate.toIso8601String(),
      'actualNumbers': actualNumbers,
      'prediction': prediction.toJson(),
      'correctPredictions': correctPredictions,
      'accuracy': accuracy,
      'recall': recall,
      'f1Score': f1Score,
    };
  }

  factory MLPerformanceResult.fromJson(Map<String, dynamic> json) {
    return MLPerformanceResult(
      contestNumber: json['contestNumber'],
      contestDate: DateTime.parse(json['contestDate']),
      actualNumbers: List<int>.from(json['actualNumbers']),
      prediction: MLPrediction.fromJson(json['prediction']),
      correctPredictions: json['correctPredictions'],
      accuracy: (json['accuracy'] as num).toDouble(),
      recall: (json['recall'] as num).toDouble(),
      f1Score: (json['f1Score'] as num).toDouble(),
    );
  }
}

/// Estatísticas agregadas de performance
class MLPerformanceStats {
  final int totalEvaluations;
  final double averageAccuracy;
  final double averageRecall;
  final double averageF1Score;
  final double bestAccuracy;
  final double worstAccuracy;
  final Map<int, int> numberAccuracy;

  MLPerformanceStats({
    required this.totalEvaluations,
    required this.averageAccuracy,
    required this.averageRecall,
    required this.averageF1Score,
    required this.bestAccuracy,
    required this.worstAccuracy,
    required this.numberAccuracy,
  });
}
