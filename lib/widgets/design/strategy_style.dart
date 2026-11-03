import 'package:flutter/material.dart';
import '../../models/generation_strategy.dart';
import '../../theme/design_tokens.dart';

/// Icon and tile color of each strategy, shared by the home grid and the
/// generator so both screens always match.
extension GenerationStrategyStyle on GenerationStrategy {
  IconData get icon => switch (this) {
        GenerationStrategy.balanced => Icons.auto_awesome,
        GenerationStrategy.conservative => Icons.local_fire_department,
        GenerationStrategy.aggressive => Icons.ac_unit,
        GenerationStrategy.coverage => Icons.gps_fixed,
      };

  /// Per tokens.css: --lime stays bright in both themes; the surface tints
  /// flip to their dark variants.
  Color background(LotoSurface s) => switch (this) {
        GenerationStrategy.balanced => LotoTokens.lime,
        GenerationStrategy.conservative => s.surfaceCoral,
        GenerationStrategy.aggressive => s.surfaceIce,
        GenerationStrategy.coverage => s.softTint,
      };

  /// On the lime tile text stays ink in both themes (--ink-fixed).
  bool get onLime => this == GenerationStrategy.balanced;
}
