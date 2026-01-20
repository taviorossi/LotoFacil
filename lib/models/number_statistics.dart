/// Modelo para representar estatísticas de um número da Lotofácil
class NumberStatistics {
  final int number;
  final int frequency;

  NumberStatistics({
    required this.number,
    required this.frequency,
  });

  @override
  String toString() => 'NumberStatistics(number: $number, frequency: $frequency)';
}
