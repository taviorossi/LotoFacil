/// Estratégias de geração de jogos da Lotofácil.
///
/// Saved games and preferences store the strategy by **index**: only append
/// new values at the end and never reorder. Indices 4 (ML) and 5 (genetic)
/// were removed — they matched pure chance in backtests on real draws — and
/// games saved with them now load with no strategy.
enum GenerationStrategy {
  /// Conservadora: Prioriza números quentes (mais sorteados)
  conservative,

  /// Inteligente (padrão): pesos proporcionais à frequência, sem viés extra
  balanced,

  /// Agressiva: Foca em números frios (contrarian)
  aggressive,

  /// Cobertura: Maximiza diversidade de números entre múltiplos jogos
  coverage,
}
