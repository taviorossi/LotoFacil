import 'package:flutter/material.dart';
import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../l10n/app_localizations.dart';

/// Widget para selecionar a quantidade de números do jogo (15-20)
/// Improved design with larger slider and better visual feedback
class NumberSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const NumberSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero, // No margin - spacing handled by parent padding
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Consistent border radius
      child: Padding(
        padding: const EdgeInsets.all(16), // Reduced padding for better spacing
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Builder(
                      builder: (context) {
                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        final iconColor = isDark 
                            ? Theme.of(context).colorScheme.secondary 
                            : Theme.of(context).primaryColor;
                        return Icon(
                          Icons.numbers,
                          color: iconColor,
                          size: 24,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.quantityOfNumbers,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        AppColors.secondaryGreen,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      fontFeatures: [
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16), // Reduced spacing
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                final sliderColor = isDark 
                    ? Theme.of(context).colorScheme.secondary 
                    : Theme.of(context).primaryColor;
                
                return SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: sliderColor,
                    inactiveTrackColor: sliderColor.withValues(alpha: 0.3),
                    thumbColor: sliderColor,
                    overlayColor: sliderColor.withValues(alpha: 0.2),
                    trackHeight: 8,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 14,
                      pressedElevation: 8,
                    ),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                    valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                    valueIndicatorColor: sliderColor,
                    showValueIndicator: ShowValueIndicator.always,
                  ),
                  child: Slider(
                    value: value.toDouble(),
                    min: 15,
                    max: 20,
                    divisions: 5,
                    label: value.toString(),
                    onChanged: (newValue) {
                      HapticService.selectionClick();
                      onChanged(newValue.toInt());
                    },
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNumberLabel(context, 15),
                  _buildNumberLabel(context, 16),
                  _buildNumberLabel(context, 17),
                  _buildNumberLabel(context, 18),
                  _buildNumberLabel(context, 19),
                  _buildNumberLabel(context, 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberLabel(BuildContext context, int number) {
    final isSelected = number == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark 
        ? Theme.of(context).colorScheme.secondary 
        : Theme.of(context).primaryColor;
    
    return GestureDetector(
      onTap: () {
        HapticService.selectionClick();
        onChanged(number);
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? selectedColor
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? selectedColor
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            width: isSelected ? 2.5 : 2,
          ),
        ),
        child: Center(
          child: Text(
            number.toString(),
            style: TextStyle(
              color: isSelected 
                  ? Colors.white 
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
