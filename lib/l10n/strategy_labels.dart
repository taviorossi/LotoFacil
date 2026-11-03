import '../models/generation_strategy.dart';
import 'app_localizations.dart';

/// Localized labels for [GenerationStrategy]. UI code should use these
/// instead of the pt-only `displayName` / `description` getters.
extension GenerationStrategyL10n on GenerationStrategy {
  String label(AppLocalizations l) {
    switch (this) {
      case GenerationStrategy.conservative:
        return l.conservative;
      case GenerationStrategy.balanced:
        return l.intelligent;
      case GenerationStrategy.aggressive:
        return l.aggressive;
      case GenerationStrategy.coverage:
        return l.coverage;
    }
  }

  String summary(AppLocalizations l) {
    switch (this) {
      case GenerationStrategy.conservative:
        return l.strategyConservativeDesc;
      case GenerationStrategy.balanced:
        return l.strategyBalancedDesc;
      case GenerationStrategy.aggressive:
        return l.strategyAggressiveDesc;
      case GenerationStrategy.coverage:
        return l.strategyCoverageDesc;
    }
  }
}
