import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/statistics_provider.dart';
import '../providers/game_provider.dart';
import '../services/haptic_service.dart';
import '../l10n/app_localizations.dart';

class StatisticsDisplay extends StatefulWidget {
  final StatisticsProvider provider;
  final int topCount;

  const StatisticsDisplay({
    super.key,
    required this.provider,
    this.topCount = 5,
  });

  @override
  State<StatisticsDisplay> createState() => _StatisticsDisplayState();
}

class _StatisticsDisplayState extends State<StatisticsDisplay> {
  bool _isExpanded = false;

  Color _getTemperatureColor(double ratio) {
    if (ratio > 0.7) {
      return const Color(0xFFFF5722);
    } else if (ratio > 0.5) {
      return const Color(0xFFFF9800);
    } else if (ratio > 0.3) {
      return const Color(0xFFFFC107);
    } else if (ratio > 0.1) {
      return const Color(0xFF03A9F4);
    } else {
      return const Color(0xFF2196F3);
    }
  }

  LinearGradient _getTemperatureGradient(double ratio) {
    if (ratio > 0.7) {
      return const LinearGradient(
        colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (ratio < 0.3) {
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      final color = _getTemperatureColor(ratio);
      return LinearGradient(
        colors: [color, color.withValues(alpha: 0.7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allStats = widget.provider.getStatisticsSortedByFrequency();
    if (allStats.isEmpty) return const SizedBox.shrink();

    final topHot = allStats.take(widget.topCount).toList();
    final topCold = allStats.reversed.take(widget.topCount).toList();
    final maxFreq = allStats.first.frequency;
    final minFreq = allStats.last.frequency;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          HapticService.selectionClick();
          setState(() => _isExpanded = !_isExpanded);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.thermostat, color: _getTemperatureColor(0.9)),
                      const SizedBox(width: 8),
                      Text(
                        l10n?.numberThermometer ?? 'Termômetro de Números',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ],
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!_isExpanded) ...[
                _buildCompactView(context, topHot, topCold, maxFreq, minFreq),
              ] else ...[
                _buildExpandedView(allStats, maxFreq, minFreq),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactView(BuildContext context, List<dynamic> hot,
      List<dynamic> cold, int max, int min) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _buildMiniRow(context, l10n?.hot ?? 'Quentes', hot, max, min,
            Icons.whatshot, const Color(0xFFFF5722)),
        const SizedBox(height: 16),
        _buildMiniRow(context, l10n?.cold ?? 'Frios', cold, max, min,
            Icons.ac_unit, const Color(0xFF2196F3)),
      ],
    );
  }

  Widget _buildMiniRow(BuildContext context, String label,
      List<dynamic> numbers, int max, int min, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: numbers.map((stat) {
            final ratio =
                max == min ? 0.5 : (stat.frequency - min) / (max - min);
            final tempColor = _getTemperatureColor(ratio.toDouble());
            final gradient = _getTemperatureGradient(ratio.toDouble());
            return _buildCircleWithGradient(stat.number, tempColor, gradient,
                size: 36);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildExpandedView(List<dynamic> stats, int max, int min) {
    const crossAxisCount = 5;
    const mainAxisSpacing = 12.0;
    const crossAxisSpacing = 12.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final itemWidth =
            (availableWidth - (crossAxisSpacing * (crossAxisCount - 1))) /
                crossAxisCount;

        const itemHeight = 44.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: mainAxisSpacing,
            crossAxisSpacing: crossAxisSpacing,
            childAspectRatio: itemWidth / itemHeight,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            final ratio =
                max == min ? 0.5 : (stat.frequency - min) / (max - min);
            final tempColor = _getTemperatureColor(ratio.toDouble());
            final gradient = _getTemperatureGradient(ratio.toDouble());
            return Tooltip(
              message: '${stat.frequency} sorteios',
              child: _buildCircleWithGradient(stat.number, tempColor, gradient),
            );
          },
        );
      },
    );
  }

  Widget _buildCircleWithGradient(
      int number, Color color, LinearGradient gradient,
      {double size = 44}) {
    return GestureDetector(
      onTap: () {
        HapticService.lightImpact();
        Provider.of<GameProvider>(context, listen: false)
            .toggleFixedNumber(number);
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 4,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                number.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: size * 0.35,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
