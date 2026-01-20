import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/haptic_service.dart';
import '../services/lotofacil_service.dart';
import '../l10n/app_localizations.dart';
import 'strategy_selector.dart';

class FiltersBottomSheet extends StatelessWidget {
  const FiltersBottomSheet({super.key});

  static void _checkAvailableNumbers(BuildContext context, GameProvider provider) {
    // Verifica se há números suficientes após a mudança
    final available = provider.calculateAvailableNumbers();
    if (available < provider.quantity) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.attentionFilters(available, provider.quantity),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context)!.filters,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Indicador de números disponíveis
          Consumer<GameProvider>(
            builder: (context, provider, child) {
              final details = provider.getExclusionDetails();
              final available = details['available'] as int;
              final needed = provider.quantity;
              final hasEnough = available >= needed;
              final colorScheme = Theme.of(context).colorScheme;
              final excludedByFilters = details['excludedByFilters'] as int;
              final excludedManually = details['excludedManually'] as int;
              final activeFilters = details['activeFilters'] as List<String>;
              
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasEnough 
                      ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                      : Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasEnough 
                        ? colorScheme.primary.withValues(alpha: 0.5)
                        : Colors.red.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          hasEnough ? Icons.check_circle : Icons.error,
                          color: hasEnough ? Colors.green : Colors.red,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasEnough 
                                    ? AppLocalizations.of(context)!.availableNumbers
                                    : AppLocalizations.of(context)!.insufficientNumbersWarning,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: hasEnough ? Colors.green : Colors.red,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${AppLocalizations.of(context)!.available}: $available | ${AppLocalizations.of(context)!.needed}: $needed',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (excludedByFilters > 0 || excludedManually > 0) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      if (excludedByFilters > 0) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.filter_alt,
                              size: 16,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Excluídos por filtros: $excludedByFilters',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (activeFilters.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          ...activeFilters.map((filter) => Padding(
                            padding: const EdgeInsets.only(left: 24, top: 2),
                            child: Text(
                              '• $filter',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.orange,
                                fontSize: 11,
                              ),
                            ),
                          )),
                        ],
                      ],
                      if (excludedManually > 0) ...[
                        if (excludedByFilters > 0) const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.block,
                              size: 16,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Excluídos manualmente: $excludedManually',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    if (!hasEnough) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Ajuste os filtros para ter pelo menos $needed números disponíveis',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<GameProvider>(
              builder: (context, provider, child) {
                return ListView(
                  children: [
                    Builder(
                      builder: (context) {
                        final sumRange = LotofacilService.calculateSumRange(provider.quantity);
                        return SwitchListTile(
                          title: const Text('Equilíbrio Inteligente'),
                          subtitle: Text(
                            'Tentar equilibrar Ímpares/Pares e Soma dos números (Recomendado)\n'
                            'Faixa de soma para ${provider.quantity} números: ${sumRange.$1}-${sumRange.$2}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                          ),
                          value: provider.smartBalance,
                          activeThumbColor: Theme.of(context).primaryColor,
                          onChanged: (value) {
                            HapticService.selectionClick();
                            provider.toggleSmartBalance(value);
                          },
                        );
                      },
                    ),
                    const Divider(),
                    // Strategy Selector
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: StrategySelector(
                        selectedStrategy: provider.strategy,
                        onStrategyChanged: (strategy) {
                          provider.setStrategy(strategy);
                        },
                      ),
                    ),
                    const Divider(),
                    _buildRangeFiltersSection(context, provider),
                    const Divider(),
                    _buildSection(
                      context,
                      title: AppLocalizations.of(context)!.fixedNumbers,
                      description: AppLocalizations.of(context)!.fixedNumbersDescription,
                      color: Colors.green,
                      selectedNumbers: provider.fixedNumbers,
                      onToggle: provider.toggleFixedNumber,
                      max: provider.quantity,
                      currentCount: provider.fixedNumbers.length,
                    ),
                    const Divider(height: 32),
                    _buildSection(
                      context,
                      title: AppLocalizations.of(context)!.excludedNumbers,
                      description: AppLocalizations.of(context)!.excludedNumbersDescription,
                      color: Colors.red,
                      selectedNumbers: provider.excludedNumbers,
                      onToggle: provider.toggleExcludedNumber,
                      max: 25 - provider.quantity,
                      currentCount: provider.excludedNumbers.length,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Provider.of<GameProvider>(context, listen: false).clearFilters();
                  },
                  child: Text(AppLocalizations.of(context)!.clearFilters),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.confirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String description,
    required Color color,
    required Set<int> selectedNumbers,
    required Function(int) onToggle,
    required int max,
    required int currentCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              '$currentCount / $max',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        Text(
          description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(25, (index) => index + 1).map((number) {
            final isSelected = selectedNumbers.contains(number);
            return GestureDetector(
              onTap: () {
                HapticService.selectionClick();
                onToggle(number);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected 
                      ? color 
                      : Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: isSelected 
                        ? color 
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white 
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRangeFiltersSection(BuildContext context, GameProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filtros de Faixa',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Limite quais números podem aparecer nos jogos',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 12),
        
        _buildRangeFilterTile(
          context,
          title: 'Números Baixos (1-12)',
          value: provider.allowLowNumbers,
          onChanged: (value) {
            provider.setAllowLowNumbers(value);
            _checkAvailableNumbers(context, provider);
          },
        ),
        _buildRangeFilterTile(
          context,
          title: 'Números Altos (13-25)',
          value: provider.allowHighNumbers,
          onChanged: (value) {
            provider.setAllowHighNumbers(value);
            _checkAvailableNumbers(context, provider);
          },
        ),
        
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        
        Text(
          'Distribuição por Décadas',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        
        _buildRangeFilterTile(
          context,
          title: 'Década 1 (1-9)',
          value: provider.allowDecade1,
          onChanged: (value) {
            provider.setAllowDecade1(value);
            _checkAvailableNumbers(context, provider);
          },
        ),
        _buildRangeFilterTile(
          context,
          title: 'Década 2 (10-19)',
          value: provider.allowDecade2,
          onChanged: (value) {
            provider.setAllowDecade2(value);
            _checkAvailableNumbers(context, provider);
          },
        ),
        _buildRangeFilterTile(
          context,
          title: 'Década 3 (20-25)',
          value: provider.allowDecade3,
          onChanged: (value) {
            provider.setAllowDecade3(value);
            _checkAvailableNumbers(context, provider);
          },
        ),
        
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        
        Text(
          'Filtro de Gap (Espaçamento)',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Limite o espaçamento máximo entre números consecutivos',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 8),
        ListTile(
          title: const Text('Gap Máximo'),
          subtitle: Text(
            provider.maxGap != null
                ? 'Máximo ${provider.maxGap} números de diferença'
                : 'Sem limite',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: DropdownButton<int?>(
            value: provider.maxGap,
            items: [
              const DropdownMenuItem(value: null, child: Text('Sem limite')),
              const DropdownMenuItem(value: 3, child: Text('3 (Restritivo)')),
              const DropdownMenuItem(value: 4, child: Text('4')),
              const DropdownMenuItem(value: 5, child: Text('5 (Recomendado)')),
              const DropdownMenuItem(value: 6, child: Text('6')),
            ],
            onChanged: (value) {
              HapticService.selectionClick();
              provider.setMaxGap(value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRangeFilterTile(
    BuildContext context, {
    required String title,
    required bool? value,
    required Function(bool?) onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Usar verde explícito para garantir visibilidade no modo escuro
    final selectedColor = isDark 
        ? const Color(0xFF4CAF50) // successHighlight - verde mais visível no modo escuro
        : colorScheme.primary;
    
    final options = [
      {'value': null, 'label': 'Qualquer'},
      {'value': true, 'label': 'Sim'},
      {'value': false, 'label': 'Não'},
    ];
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          ToggleButtons(
            isSelected: options.map((opt) => opt['value'] == value).toList(),
            onPressed: (index) {
              HapticService.selectionClick();
              onChanged(options[index]['value'] as bool?);
            },
            borderRadius: BorderRadius.circular(8),
            selectedBorderColor: selectedColor,
            selectedColor: Colors.white,
            fillColor: selectedColor,
            borderColor: colorScheme.outline.withValues(alpha: 0.5),
            color: colorScheme.onSurface,
            borderWidth: 2,
            constraints: const BoxConstraints(
              minWidth: 80,
              minHeight: 40,
            ),
            renderBorder: true,
            children: options.map((opt) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SizedBox(
                  width: 80,
                  child: Text(
                    opt['label'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
