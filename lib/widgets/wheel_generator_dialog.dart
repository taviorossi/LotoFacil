import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/haptic_service.dart';
import '../services/wheel_generator.dart';

class WheelGeneratorDialog extends StatefulWidget {
  const WheelGeneratorDialog({super.key});

  @override
  State<WheelGeneratorDialog> createState() => _WheelGeneratorDialogState();
}

class _WheelGeneratorDialogState extends State<WheelGeneratorDialog> {
  final Set<int> _selectedNumbers = {};
  WheelType _wheelType = WheelType.abbreviated;
  int _maxGames = 20;
  final WheelGenerator _wheelGenerator = WheelGenerator();

  String _simplifyError(String error) {
    if (error.contains('ArgumentError')) {
      final message = error.split(':').last.trim();
      return message;
    }
    if (error.contains('NetworkException') || error.contains('ApiException')) {
      if (error.contains('conexão') || error.contains('internet')) {
        return 'Sem conexão com a internet';
      }
      if (error.contains('Timeout') || error.contains('tempo')) {
        return 'Tempo de conexão esgotado';
      }
      return 'Erro ao buscar dados';
    }
    if (error.contains('Exception')) {
      final message = error.split(':').last.trim();
      return message.isEmpty ? 'Ocorreu um erro' : message;
    }
    return error.replaceAll('Exception:', '').replaceAll('Error:', '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final quantity = gameProvider.quantity;
    final wheelSize = _selectedNumbers.length >= quantity
        ? _wheelGenerator.calculateFullWheelSize(_selectedNumbers.length, quantity)
        : 0;

    return AlertDialog(
      title: const Text('Gerar Sistema de Rodízio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecione os números para o rodízio (mínimo $quantity)',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(25, (index) {
                final number = index + 1;
                final isSelected = _selectedNumbers.contains(number);
                return GestureDetector(
                  onTap: () {
                    HapticService.selectionClick();
                    setState(() {
                      if (isSelected) {
                        _selectedNumbers.remove(number);
                      } else {
                        _selectedNumbers.add(number);
                      }
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).colorScheme.surface,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                        width: 2,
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
            
            const SizedBox(height: 16),
            Text(
              '${_selectedNumbers.length} números selecionados',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            
            if (_selectedNumbers.length >= quantity) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              Text(
                'Tipo de Rodízio',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<WheelType>(
                segments: const [
                  ButtonSegment(
                    value: WheelType.abbreviated,
                    label: Text('Abreviado'),
                    tooltip: 'Menos jogos, boa cobertura',
                  ),
                  ButtonSegment(
                    value: WheelType.full,
                    label: Text('Completo'),
                    tooltip: 'Todas as combinações',
                  ),
                ],
                selected: {_wheelType},
                onSelectionChanged: (Set<WheelType> newSelection) {
                  HapticService.selectionClick();
                  setState(() {
                    _wheelType = newSelection.first;
                  });
                },
              ),
              
              if (_wheelType == WheelType.abbreviated) ...[
                const SizedBox(height: 16),
                Text(
                  'Máximo de jogos',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Slider(
                  value: _maxGames.toDouble(),
                  min: 5,
                  max: 100,
                  divisions: 19,
                  label: '$_maxGames jogos',
                  onChanged: (value) {
                    setState(() {
                      _maxGames = value.round();
                    });
                  },
                ),
              ] else ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange[800], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Atenção!',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[800],
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rodízio completo gerará $wheelSize jogos.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange[800],
                            ),
                      ),
                      if (wheelSize > 1000)
                        Text(
                          'Isso pode ser muito! Considere usar rodízio abreviado.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Selecione pelo menos $quantity números para gerar o rodízio',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _selectedNumbers.length >= quantity
              ? () {
                  HapticService.mediumImpact();
                  try {
                    if (_wheelType == WheelType.abbreviated) {
                      gameProvider.generateAbbreviatedWheel(
                        selectedNumbers: _selectedNumbers,
                        maxGames: _maxGames,
                      );
                    } else {
                      gameProvider.generateFullWheel(
                        selectedNumbers: _selectedNumbers,
                      );
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _wheelType == WheelType.abbreviated
                              ? 'Rodízio abreviado gerado com sucesso!'
                              : 'Rodízio completo gerado com sucesso!',
                        ),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_simplifyError(e.toString())),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              : null,
          child: const Text('Gerar'),
        ),
      ],
    );
  }
}
