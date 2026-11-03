import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../l10n/strategy_labels.dart';
import '../models/game.dart';
import '../models/lottery_result.dart';
import '../models/bet_odds.dart';
import '../models/prize_info.dart';
import '../models/spending.dart';
import '../providers/game_provider.dart';
import '../providers/spending_provider.dart';
import '../providers/statistics_provider.dart';
import '../services/game_quality_analyzer.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import '../services/export_service.dart';
import '../widgets/qr_code_dialog.dart';
import 'export_import_screen.dart';
import 'game_comparison_screen.dart';
import '../widgets/design/loto_snack_bar.dart';

class GameDetailScreen extends StatelessWidget {
  final Game game;
  final int gameIndex;
  const GameDetailScreen({
    super.key,
    required this.game,
    required this.gameIndex,
  });

  String _prize(LotteryResult? checkedResult) {
    return formatBrl(
      PrizeInfo.totalPrize(checkedResult, game.numbers.length, game.matchesCount!),
      withDecimals: true,
    );
  }

  void _openComparison(BuildContext context) {
    HapticService.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameComparisonScreen(game: game, gameIndex: gameIndex),
      ),
    );
  }

  void _showQr(BuildContext context) {
    HapticService.lightImpact();
    showDialog<void>(context: context, builder: (_) => QrCodeDialog(game: game));
  }

  Future<void> _exportPdf(BuildContext context, AppLocalizations l10n) async {
    HapticService.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final service = ExportService();
      final bytes = await service.exportGamesAsPdf([game], labels: exportLabels(l10n));
      final file = await service.savePdfToFile(
        bytes,
        'lotofacil_jogo_${gameIndex + 1}_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await Share.shareXFiles([XFile(file.path)]);
    } catch (e) {
      messenger.showSnackBar(LotoSnackBar(content: Text(l10n.exportPdfErrorPrefix(e.toString()))));
    }
  }

  /// The saved game at [gameIndex] (this screen's [game] is a snapshot and
  /// goes stale after changes such as marking it played).
  Game _current(BuildContext context) {
    final games = context.watch<GameProvider>().generatedGames;
    if (gameIndex >= 0 && gameIndex < games.length && games[gameIndex].formattedNumbers == game.formattedNumbers) {
      return games[gameIndex];
    }
    return game;
  }

  void _setPlayed(BuildContext context, bool played) {
    HapticService.selectionClick();
    final l10n = AppLocalizations.of(context);
    final games = context.read<GameProvider>();
    final limit = context.read<SpendingProvider>().monthlyLimit;
    games.setPlayed(gameIndex, played);
    if (!played || limit == null) return;
    final staked = Spending.stakedThisMonth(games.generatedGames, DateTime.now());
    if (staked > limit) {
      ScaffoldMessenger.of(context).showSnackBar(LotoSnackBar(
        content: Text(l10n.spendingOverLimit(formatBrl(limit), formatBrl(staked))),
        duration: const Duration(seconds: 6),
      ));
    }
  }

  void _share(AppLocalizations l10n) {
    HapticService.lightImpact();
    Share.share('${l10n.shareGameLinePrefix} ${game.formattedNumbers}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final checked = game.matchesCount != null;
    final win = checked && game.matchesCount! >= 11;
    // Highlight only numbers matched in the contest this game was checked
    // against — never the latest draw, and nothing for unchecked games.
    final matched = checked ? (game.matches?.toSet() ?? const <int>{}) : const <int>{};
    final checkedResult = context.read<StatisticsProvider>().resultForContest(game.checkedContestNumber);
    final numbers = game.sortedNumbers.toSet();
    final evens = game.numbers.where((n) => n.isEven).length;
    final sum = game.numbers.fold<int>(0, (a, b) => a + b);
    final analyzer = context.read<GameProvider>().qualityAnalyzer;
    final quality = analyzer.calculateQualityScore(game);
    final id = (gameIndex + 1).toString().padLeft(3, '0');
    final s = LotoSurface.of(context);

    return Scaffold(
      backgroundColor: s.pageBg,
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      LotoIconButton(
                        icon: Icons.chevron_left,
                        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Eyebrow(l10n.gameNumberEyebrow(id), size: 10),
                            const SizedBox(height: 2),
                            Text(
                              game.generationStrategy?.label(l10n) ?? l10n.strategyOther,
                              style: LotoTokens.sans(size: 17, weight: FontWeight.w700, letterSpacing: -0.34, color: s.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      LotoIconButton(
                        icon: Icons.compare_arrows,
                        tooltip: l10n.a11yCompareDraws,
                        onTap: () => _openComparison(context),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: TicketCard(
                    header: Container(
                      color: s.invertedSurface,
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Eyebrow(l10n.detailTicketEyebrow, color: LotoTokens.lime, opacity: 1, size: 10),
                                const SizedBox(height: 4),
                                DisplayText(l10n.revealNumbersCount(game.numbers.length), size: 26, color: s.onInverted),
                              ],
                            ),
                          ),
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: LotoTokens.lime,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: LotoTokens.cream, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text('#${(gameIndex + 1).toString().padLeft(2, '0')}',
                                style: LotoTokens.mono(size: 18)),
                          ),
                        ],
                      ),
                    ),
                    body: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NumGrid5x5(
                            builder: (n) {
                              final inGame = numbers.contains(n);
                              final match = inGame && matched.contains(n);
                              if (!inGame) {
                                return [
                                  Opacity(
                                    opacity: 0.18,
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      child: Text(
                                        n.toString().padLeft(2, '0'),
                                        style: LotoTokens.mono(size: 14, color: s.textPrimary),
                                      ),
                                    ),
                                  ),
                                ];
                              }
                              return [
                                Ball(
                                  n: n,
                                  variant: match ? BallVariant.match : BallVariant.defaultGreen,
                                  check: match,
                                ),
                              ];
                            },
                          ),
                          const SizedBox(height: 18),
                          const DashedDivider(),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _MiniStat(l10n.detailOdds, '${game.numbers.length - evens}')),
                              Expanded(child: _MiniStat(l10n.detailEvens, '$evens')),
                              Expanded(child: _MiniStat(l10n.detailSum, '$sum')),
                            ],
                          ),
                        ],
                      ),
                    ),
                    footer: checked
                        ? Container(
                            color: win ? LotoTokens.lime : s.softTint,
                            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Eyebrow(l10n.detailContestEyebrow(game.checkedContestNumber ?? 0), size: 9, color: win ? LotoTokens.ink : null),
                                      const SizedBox(height: 2),
                                      DisplayText(l10n.detailPoints(game.matchesCount!), size: 22, color: win ? LotoTokens.ink : null),
                                    ],
                                  ),
                                ),
                                if (win)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Eyebrow(l10n.detailYouWon, size: 9, color: LotoTokens.green, opacity: 1),
                                      const SizedBox(height: 2),
                                      Text(_prize(checkedResult), style: LotoTokens.mono(size: 18, color: LotoTokens.green)),
                                    ],
                                  )
                                else
                                  Text(
                                    l10n.gameDetailNotPrized,
                                    textAlign: TextAlign.right,
                                    style: LotoTokens.sans(size: 12, color: s.textMuted),
                                  ),
                              ],
                            ),
                          )
                        : null,
                  ),
                ),

                // Actions row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // Design: QR Code · Compartilhar · PDF · Excluir.
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.qr_code_2,
                          label: l10n.detailQrCode,
                          onTap: () => _showQr(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.share_outlined,
                          label: l10n.share,
                          onTap: () => _share(l10n),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.download_outlined,
                          label: 'PDF',
                          onTap: () => _exportPdf(context, l10n),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.close,
                          label: l10n.delete,
                          color: LotoTokens.coral,
                          onTap: () => _confirmDelete(context, l10n),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _PlayedToggle(game: _current(context), onChanged: (v) => _setPlayed(context, v)),
                ),

                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Eyebrow(l10n.detailQualityEyebrow),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _QualityCard(analyzer: analyzer, quality: quality, game: game),
                ),
              ],
            ),
          ),
          if (win) const Positioned.fill(child: IgnorePointer(child: LotoConfetti(count: 30))),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppLocalizations l10n) async {
    HapticService.mediumImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteGameTitle),
        content: Text(l10n.deleteGameMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: LotoTokens.coral),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final provider = context.read<GameProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final removed = game;
    provider.removeGame(gameIndex);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      LotoSnackBar(
        content: Text(l10n.deleteGameRemoved),
        // A snackbar with an action stays until dismissed unless told not to.
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: l10n.deleteGameUndoLabel,
          onPressed: () => provider.addGames([removed]),
        ),
      ),
    );
  }
}

class _PlayedToggle extends StatelessWidget {
  final Game game;
  final ValueChanged<bool> onChanged;
  const _PlayedToggle({required this.game, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.detailPlayed, style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  l10n.detailPlayedHint(formatBrl(BetOdds.cost(game.numbers.length))),
                  style: LotoTokens.sans(size: 11, color: s.textMuted),
                ),
              ],
            ),
          ),
          LimeSwitch(value: game.playedAt != null, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(label, size: 9, opacity: 0.6),
        const SizedBox(height: 2),
        Text(value, style: LotoTokens.mono(size: 22, color: LotoSurface.of(context).textPrimary)),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _ActionButton({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final fg = color ?? s.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 6),
            // One line always: on narrow screens or with large system text
            // the label shrinks to fit instead of wrapping ("Compartilhar").
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: LotoTokens.sans(size: 11, weight: FontWeight.w700, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityCard extends StatelessWidget {
  final GameQualityAnalyzer analyzer;
  final int quality;
  final Game game;
  const _QualityCard({required this.analyzer, required this.quality, required this.game});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = _qualityLabel(l10n, quality);
    final b = analyzer.calculateBreakdown(game);
    final breakdown = [
      (l10n.detailOddEvenDistribution, b.oddEven),
      (l10n.detailSumInRange, b.sumBalance),
      (l10n.detailStatisticalAlignment, b.statistical),
      (l10n.detailPatternConformity, b.pattern),
    ];
    final weakest = breakdown.reduce((a, b) => b.$2 < a.$2 ? b : a);
    final summary = weakest.$2 >= 80
        ? l10n.detailBalancedAll
        : l10n.detailWeakest(weakest.$1.toLowerCase());

    final s = LotoSurface.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              QualityRing(value: quality),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DisplayText(label, size: 22),
                    const SizedBox(height: 4),
                    Text(
                      summary,
                      style: LotoTokens.sans(size: 12, color: s.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final (label, val) in breakdown) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: LotoTokens.sans(size: 12, color: s.textPrimary)),
                Text('$val', style: LotoTokens.mono(size: 12, color: s.textPrimary)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: val / 100,
                minHeight: 6,
                backgroundColor: s.softTint,
                valueColor: AlwaysStoppedAnimation(
                  val >= 80
                      ? LotoTokens.green
                      : val >= 60
                          ? LotoTokens.gold
                          : LotoTokens.coral,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          // What the score is — and isn't.
          Text(
            AppLocalizations.of(context).detailBalanceNote,
            style: LotoTokens.sans(size: 11, color: s.textMuted, height: 1.4),
          ),
        ],
      ),
    );
  }

  /// Localized counterpart of [GameQualityAnalyzer.getQualityDescription]
  /// (same thresholds).
  static String _qualityLabel(AppLocalizations l10n, int score) {
    if (score >= 80) return l10n.qualityExcellent;
    if (score >= 65) return l10n.qualityVeryGood;
    if (score >= 50) return l10n.qualityGood;
    if (score >= 35) return l10n.qualityFair;
    return l10n.qualityLow;
  }
}

