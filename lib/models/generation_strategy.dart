/// Estratégias de geração de jogos da Lotofácil.
///
/// Saved games and preferences store the strategy by **index**: only append
/// new values at the end and never reorder. Indices 4 (ML) and 5 (genetic)
/// were removed — they matched pure chance in backtests on real draws — and
/// games saved with them now load with no strategy.
enum GenerationStrategy {
  /// Conservadora: Prioriza números quentes (mais sorteados)
  conservative,

  /// Inteligente: Mistura números quentes e frios (padrão)
  balanced,

  /// Agressiva: Foca em números frios (contrarian)
  aggressive,

  /// Cobertura: Maximiza diversidade de números entre múltiplos jogos
  coverage,
}

extension GenerationStrategyExtension on GenerationStrategy {
  String get displayName {
    switch (this) {
      case GenerationStrategy.conservative:
        return 'Conservadora';
      case GenerationStrategy.balanced:
        return 'Inteligente';
      case GenerationStrategy.aggressive:
        return 'Agressiva';
      case GenerationStrategy.coverage:
        return 'Cobertura';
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
    }
  }
}
