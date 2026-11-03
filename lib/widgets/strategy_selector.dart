import 'package:flutter/material.dart';
import '../models/generation_strategy.dart';
import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../l10n/app_localizations.dart';

/// Widget para selecionar estratégia de geração
class StrategySelector extends StatelessWidget {
  final GenerationStrategy selectedStrategy;
  final Function(GenerationStrategy) onStrategyChanged;

  const StrategySelector({
    super.key,
    required this.selectedStrategy,
    required this.onStrategyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).generationStrategy,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).chooseStrategy,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 12),
        ...GenerationStrategy.values.map((strategy) {
          final isSelected = strategy == selectedStrategy;
          final colorScheme = Theme.of(context).colorScheme;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          // Usar verde explícito para garantir visibilidade no modo escuro
          final selectedColor = isDark 
              ? AppColors.successHighlight // Verde mais visível no modo escuro
              : AppColors.primaryGreen;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                HapticService.selectionClick();
                onStrategyChanged(strategy);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? selectedColor
                        : colorScheme.onSurface.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: isSelected
                      ? selectedColor.withValues(alpha: 0.1)
                      : Colors.transparent,
                ),
                child: Row(
                  children: [
                    Radio<GenerationStrategy>(
                      value: strategy,
                      // ignore: deprecated_member_use
                      groupValue: selectedStrategy,
                      // ignore: deprecated_member_use
                      onChanged: (value) {
                        if (value != null) {
                          HapticService.selectionClick();
                          onStrategyChanged(value);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strategy.displayName,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? selectedColor
                                      : colorScheme.onSurface,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strategy.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
