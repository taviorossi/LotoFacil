import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
import '../services/haptic_service.dart';
import '../services/game_quality_analyzer.dart';
import '../theme/app_colors.dart';
import '../screens/contest_selector_screen.dart';
import 'prize_display.dart';
import 'confetti_widget.dart';
import 'quality_indicator.dart';
import 'qr_code_dialog.dart';
import 'package:share_plus/share_plus.dart';

/// Widget para exibir um jogo gerado em formato de card
class GameCard extends StatelessWidget {
  final Game game;
  final int index;
  final bool compact;

  const GameCard({
    super.key,
    required this.game,
    required this.index,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final showConfetti = game.matchesCount != null && game.matchesCount! >= 11;
    final qualityAnalyzer = GameQualityAnalyzer();
    final qualityScore = qualityAnalyzer.calculateQualityScore(game);
    
    return ConfettiWidget(
      show: showConfetti,
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 4 : 8),
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Jogo ${index + 1}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                    fontSize: compact ? 18 : null,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            QualityIndicator(
                              qualityScore: qualityScore,
                              showLabel: false,
                            ),
                          ],
                        ),
                        if (game.matchesCount != null) ...[
                          SizedBox(height: compact ? 2 : 4),
                          Text(
                            '${game.matchesCount} pontos (Conc. ${game.checkedContestNumber})',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: game.matchesCount! >= 11
                                      ? AppColors.matchedGreen
                                      : Colors.orange[800],
                                  fontWeight: FontWeight.bold,
                                  fontSize: compact ? 10 : null,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!compact) ...[
                            const SizedBox(height: 4),
                            PrizeDisplay(points: game.matchesCount!),
                          ],
                        ],
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        tooltip: 'Mais opções',
                        onSelected: (value) async {
                          HapticService.lightImpact();
                          if (value == 'qr_code') {
                            showDialog(
                              context: context,
                              builder: (context) => QrCodeDialog(game: game),
                            );
                          } else if (value == 'share_qr') {
                            showDialog(
                              context: context,
                              builder: (context) => QrCodeDialog(game: game),
                            );
                          } else if (value == 'share_game') {
                            try {
                              await Share.share(
                                'Meu jogo da Lotofácil:\n${game.formattedNumbers}',
                              );
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao compartilhar: $e')),
                                );
                              }
                            }
                          }
                        },
                        itemBuilder: (context) {
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          final iconColor = isDark
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).primaryColor;
                          
                          return [
                            PopupMenuItem(
                              value: 'qr_code',
                              child: Row(
                                children: [
                                  Icon(Icons.qr_code, size: 20, color: iconColor),
                                  const SizedBox(width: 8),
                                  const Text('Ver QR Code'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'share_qr',
                              child: Row(
                                children: [
                                  Icon(Icons.share, size: 20, color: iconColor),
                                  const SizedBox(width: 8),
                                  const Text('Compartilhar QR Code'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'share_game',
                              child: Row(
                                children: [
                                  Icon(Icons.text_fields, size: 20, color: iconColor),
                                  const SizedBox(width: 8),
                                  const Text('Compartilhar Jogo'),
                                ],
                              ),
                            ),
                          ];
                        },
                      ),
                      if (game.checkedContestNumber == null)
                        IconButton(
                          icon: const Icon(Icons.check_circle_outline),
                          tooltip: 'Conferir este jogo',
                          color: AppColors.primaryGreen,
                          onPressed: () async {
                            HapticService.mediumImpact();
                            final stats = Provider.of<StatisticsProvider>(context, listen: false);
                            
                            if (stats.latestResult == null) {
                              await stats.loadStatistics();
                            }
                            
                            if (!context.mounted) return;
                            if (stats.latestResult != null) {
                              Provider.of<GameProvider>(context, listen: false)
                                  .checkGame(index, stats.latestResult!);
                              if (game.matchesCount != null && game.matchesCount! >= 11) {
                                HapticService.heavyImpact();
                              }
                            } else {
                              if (context.mounted) {
                                final shouldSelect = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Resultado não disponível'),
                                    content: const Text(
                                      'Não foi possível carregar o último resultado automaticamente. '
                                      'Deseja selecionar um concurso manualmente?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancelar'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Selecionar'),
                                      ),
                                    ],
                                  ),
                                );
                                
                                if (shouldSelect == true && context.mounted) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ContestSelectorScreen(),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                        ),
                    ],
                  ),
                  if (game.checkedContestNumber != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.matchedGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppColors.matchedGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${game.numbers.length} números',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.matchedGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: compact ? 8 : 12),
              Wrap(
                spacing: compact ? 8 : 12,
                runSpacing: compact ? 8 : 12,
                children: game.sortedNumbers.asMap().entries.map((entry) {
                  final number = entry.value;
                  final ballIndex = entry.key;
                  final isChecked = game.matches != null;
                  final isMatch = isChecked && game.matches!.contains(number);
                  
                  Color backgroundColor;
                  Gradient? gradient;
                  
                  if (isChecked) {
                    if (isMatch) {
                      backgroundColor = AppColors.matchedGreen;
                      gradient = const LinearGradient(
                        colors: [
                          AppColors.matchedGreen,
                          AppColors.secondaryGreen,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      );
                    } else {
                      backgroundColor = AppColors.unmatchedGray;
                    }
                  } else {
                    backgroundColor = AppColors.primaryGreen;
                    gradient = const LinearGradient(
                      colors: [
                        AppColors.primaryGreen,
                        AppColors.secondaryGreen,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    );
                  }
                  
                  final textColor = isChecked && !isMatch 
                      ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
                      : Colors.white;

                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: compact ? 200 + (ballIndex * 30) : 300 + (ballIndex * 50)),
                    curve: compact ? Curves.easeOut : Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: compact ? 40 : 44,
                          height: compact ? 40 : 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: gradient == null ? backgroundColor : null,
                            gradient: gradient,
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.black.withValues(alpha: 0.5)
                                    : Colors.black.withValues(alpha: 0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Text(
                                  number.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                    fontSize: compact ? 14 : 16,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              if (isChecked && isMatch)
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 12,
                                      color: AppColors.matchedGreen,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
