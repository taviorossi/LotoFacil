/// Modelo para representar um resultado de sorteio da Lotofácil da API
class LotteryResult {
  final int number;
  final DateTime date;
  final List<int> drawnNumbers;

  LotteryResult({
    required this.number,
    required this.date,
    required this.drawnNumbers,
  });

  factory LotteryResult.fromJson(Map<String, dynamic> json) {
    List<int> numbers = [];
    
    final dezenasField = json['listaDeDezenas'] ?? 
                         json['dezenas'] ?? 
                         json['listaDezenas'] ??
                         json['numeros'];
    
    if (dezenasField != null) {
      if (dezenasField is List) {
        numbers = dezenasField
            .map((e) {
              final str = e.toString();
              return int.tryParse(str) ?? 0;
            })
            .where((n) => n > 0 && n <= 25)
            .toList();
      } else if (dezenasField is String) {
        numbers = dezenasField
            .replaceAll(',', ' ')
            .split(' ')
            .map((e) => int.tryParse(e.trim()) ?? 0)
            .where((n) => n > 0 && n <= 25)
            .toList();
      }
    }

    // Primeiro obtém o número do concurso para possível uso no fallback da data
    final numberField = json['numero'] ?? 
                        json['numeroConcurso'] ?? 
                        json['concurso'];
    
    final contestNumber = numberField != null 
        ? (int.tryParse(numberField.toString()) ?? 0)
        : 0;

    DateTime dateTime = DateTime.now();
    final dateField = json['dataApuracao'] ?? 
                      json['dataApuracaoFormatada'] ?? 
                      json['data'];
    
    if (dateField != null) {
      try {
        final dateStr = dateField.toString().trim();
        
        // Tenta diferentes formatos de data
        // Formato: "DD/MM/YYYY" ou "DD-MM-YYYY"
        if (dateStr.contains('/') || dateStr.contains('-')) {
          final parts = dateStr.replaceAll('-', '/').split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            dateTime = DateTime(year, month, day);
          } else {
            // Tenta parse ISO
            dateTime = DateTime.parse(dateStr.replaceAll('/', '-'));
          }
        } else {
          // Tenta parse ISO direto
          dateTime = DateTime.parse(dateStr);
        }
      } catch (e) {
        // Se falhar, tenta parse ISO padrão
        try {
          dateTime = DateTime.parse(dateField.toString());
        } catch (e2) {
          // Se ainda falhar, tenta calcular baseado no número do concurso
          if (contestNumber > 0) {
            // Aproximação: cada concurso é aproximadamente 2-3 dias após o anterior
            // Começando de uma data base conhecida (ex: concurso 3000 em 2024)
            final baseContest = 3000;
            final baseDate = DateTime(2024, 1, 1);
            final daysDiff = (contestNumber - baseContest) * 2.33; // média de dias entre concursos
            dateTime = baseDate.add(Duration(days: daysDiff.round()));
          } else {
            dateTime = DateTime.now();
          }
        }
      }
    }

    return LotteryResult(
      number: contestNumber,
      date: dateTime,
      drawnNumbers: numbers,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'numero': number,
      'dataApuracao': date.toIso8601String(),
      'listaDeDezenas': drawnNumbers,
    };
  }
}
