/// Estratégias de geração de jogos da Lotofácil
enum GenerationStrategy {
  /// Conservadora: Prioriza números quentes (mais sorteados)
  conservative,
  
  /// Balanceada: Mistura números quentes e frios (padrão atual)
  balanced,
  
  /// Agressiva: Foca em números frios (contrarian)
  aggressive,
  
  /// Cobertura: Maximiza diversidade de números entre múltiplos jogos
  coverage,
  
  /// ML: Usa Machine Learning para prever números mais prováveis
  mlBased,

  /// Genético: Evolui uma população de jogos via algoritmo genético
  genetic,
}

extension GenerationStrategyExtension on GenerationStrategy {
  String get displayName {
    switch (this) {
      case GenerationStrategy.conservative:
        return 'Conservadora';
      case GenerationStrategy.balanced:
        return 'Balanceada';
      case GenerationStrategy.aggressive:
        return 'Agressiva';
      case GenerationStrategy.coverage:
        return 'Cobertura';
      case GenerationStrategy.mlBased:
        return 'ML (IA)';
      case GenerationStrategy.genetic:
        return 'Genético';
    }
  }

  String get description {
    switch (this) {
      case GenerationStrategy.conservative:
        return 'Prioriza números mais sorteados (quentes)';
      case GenerationStrategy.balanced:
        return 'Mistura números quentes e frios';
      case GenerationStrategy.aggressive:
        return 'Foca em números menos sorteados (frios)';
      case GenerationStrategy.coverage:
        return 'Maximiza diversidade entre jogos';
      case GenerationStrategy.mlBased:
        return 'Usa Machine Learning para prever números';
      case GenerationStrategy.genetic:
        return 'Evolui uma população de jogos para maximizar qualidade';
    }
  }
}
