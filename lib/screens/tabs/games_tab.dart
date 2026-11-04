import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/game.dart';
import '../../models/lottery_result.dart';
import '../../models/prize_info.dart';
import '../../providers/game_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../services/haptic_service.dart';
import '../../services/money_format.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/design/loto_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/strategy_labels.dart';
import '../game_detail_screen.dart';
import '../generator_screen.dart';
import '../pool_screen.dart';
import '../ticket_import_screen.dart';
import '../../widgets/design/loto_snack_bar.dart';

enum _Filter { all, unchecked, checked, wins }

extension on _Filter {
  String label(AppLocalizations l10n) => switch (this) {
        _Filter.all => l10n.gamesFilterAll,
        _Filter.unchecked => l10n.gamesFilterUnchecked,
        _Filter.checked => l10n.gamesFilterChecked,
        _Filter.wins => l10n.wins,
      };
}

class GamesTab extends StatefulWidget {
  const GamesTab({super.key});

  @override
  State<GamesTab> createState() => _GamesTabState();
}

class _GamesTabState extends State<GamesTab> {
  _Filter _filter = _Filter.all;
  bool _sortByPoints = false;

  void _shareAll(BuildContext context, List<Game> games) {
    final l10n = AppLocalizations.of(context);
    HapticService.lightImpact();
    final lines = games.map((g) => '${l10n.shareGameLinePrefix} ${g.formattedNumbers}').join('\n');
    Share.share('${l10n.shareGamesHeader}\n\n$lines');
  }

  Future<void> _showBulkActions(BuildContext context, GameProvider games) async {
    final l10n = AppLocalizations.of(context);
    HapticService.lightImpact();
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetCtx) {
        final s = LotoSurface.of(sheetCtx);
        TextStyle style([Color? c]) =>
            LotoTokens.sans(size: 15, weight: FontWeight.w700, color: c ?? s.textPrimary);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.receipt_long, color: s.textPrimary),
                title: Text(l10n.moreScanTicket, style: style()),
                onTap: () => Navigator.of(sheetCtx).pop('ticket'),
              ),
              if (games.generatedGames.isNotEmpty) ...[
              ListTile(
                leading: Icon(Icons.groups_outlined, color: s.textPrimary),
                title: Text(l10n.poolMenuEntry, style: style()),
                onTap: () => Navigator.of(sheetCtx).pop('pool'),
              ),
              ListTile(
                leading: Icon(Icons.restart_alt, color: s.textPrimary),
                title: Text(l10n.clearChecks, style: style()),
                onTap: () => Navigator.of(sheetCtx).pop('checks'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep, color: LotoTokens.coral),
                title: Text(l10n.gamesDeleteAll, style: style(LotoTokens.coral)),
                onTap: () => Navigator.of(sheetCtx).pop('delete'),
              ),
              ],
            ],
          ),
        );
      },
    );
    if (!context.mounted) return;
    if (action == 'pool') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PoolScreen()));
    } else if (action == 'ticket') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TicketImportScreen()),
      );
    } else if (action == 'checks') {
      games.clearChecks();
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.gamesDeleteAllTitle),
          content: Text(l10n.gamesDeleteAllMessage(games.generatedGames.length)),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: LotoTokens.coral),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (confirmed == true) games.clearGames();
    }
  }

  List<Game> _apply(List<Game> games) {
    final list = [...games];
    list.sort((a, b) {
      if (_sortByPoints) {
        final byPoints = (b.matchesCount ?? -1).compareTo(a.matchesCount ?? -1);
        if (byPoints != 0) return byPoints;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return list.where((g) {
      switch (_filter) {
        case _Filter.all:
          return true;
        case _Filter.checked:
          return g.matchesCount != null;
        case _Filter.unchecked:
          return g.matchesCount == null;
        case _Filter.wins:
          return g.matchesCount != null && g.matchesCount! >= 11;
      }
    }).toList();
  }

  void _openGenerator(BuildContext context) {
    HapticService.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GeneratorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, StatisticsProvider>(
      builder: (context, games, stats, _) {
        final all = games.generatedGames;
        final totalWins = all.where((g) => (g.matchesCount ?? 0) >= 11).length;
        final pendingCount = all.where((g) => g.matchesCount == null).length;
        final filtered = _apply(all);
        final last = stats.latestResult;
        // Games not yet checked against the latest contest (never checked, or
        // checked against an older one).
        final staleCount = last == null
            ? 0
            : all.where((g) => g.checkedContestNumber != last.number).length;
        final l10n = AppLocalizations.of(context);
        final positions = Map<Game, int>.identity();
        for (var i = 0; i < all.length; i++) {
          positions[all[i]] = i;
        }

        final header = <Widget>[
          // Top bar (design: centered, share on the right). Bulk actions sit
          // in the otherwise empty left slot.
          LotoTopBar(
            eyebrow: l10n.moreStatsLine(all.length, totalWins),
            title: l10n.gamesTabTitle,
            left: LotoIconButton(icon: Icons.more_horiz, tooltip: l10n.a11yMoreActions, onTap: () => _showBulkActions(context, games)),
            right: all.isEmpty
                ? null
                : LotoIconButton(icon: Icons.share_outlined, tooltip: l10n.a11yShareGames, onTap: () => _shareAll(context, all)),
          ),

          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final f in _Filter.values) ...[
                  _FilterChip(
                    label: f.label(l10n),
                    count: switch (f) {
                      _Filter.all => all.length,
                      _Filter.unchecked => pendingCount,
                      _Filter.checked => all.where((g) => g.matchesCount != null).length,
                      _Filter.wins => totalWins,
                    },
                    active: _filter == f,
                    onTap: () {
                      HapticService.lightImpact();
                      setState(() => _filter = f);
                    },
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          // Count + sort toggle (design: "N JOGOS" · Data/Pontos).
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
            child: Row(
              children: [
                Expanded(child: Eyebrow(l10n.gamesCountLabel(filtered.length), size: 10)),
                // With no games the empty state carries the call to action.
                if (all.isNotEmpty) ...[
                  _GenerateButton(label: l10n.gamesGenerate, onTap: () => _openGenerator(context)),
                  const SizedBox(width: 4),
                ],
                TextButton.icon(
                  onPressed: () {
                    HapticService.lightImpact();
                    setState(() => _sortByPoints = !_sortByPoints);
                  },
                  style: TextButton.styleFrom(foregroundColor: LotoSurface.of(context).textPrimary),
                  icon: const Icon(Icons.sort, size: 16),
                  label: Text(
                    _sortByPoints ? l10n.gamesSortPoints : l10n.gamesSortDate,
                    style: LotoTokens.sans(size: 12, weight: FontWeight.w700, color: LotoSurface.of(context).textPrimary),
                  ),
                ),
              ],
            ),
          ),

          // "Conferir tudo" banner
          if (staleCount > 0 && last != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: _ConferirBanner(
                contestNumber: last.number,
                onTap: () {
                  HapticService.mediumImpact();
                  games.checkGames(last);
                  ScaffoldMessenger.of(context).showSnackBar(
                    LotoSnackBar(content: Text(l10n.gamesCheckedCount(staleCount))),
                  );
                },
              ),
            ),
          // Without the latest result there's nothing to check against; say so
          // instead of silently hiding the "Conferir" banner.
          if (last == null && all.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: [
                  Icon(Icons.cloud_off, size: 16, color: LotoSurface.of(context).textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.gamesResultUnavailable,
                      style: LotoTokens.sans(size: 12, color: LotoSurface.of(context).textMuted),
                    ),
                  ),
                  if (stats.isLoading)
                    const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  else
                    TextButton(
                      onPressed: stats.loadStatistics,
                      child: Text(l10n.retry),
                    ),
                ],
              ),
            ),
          if (filtered.isEmpty)
            all.isEmpty ? _Empty(onGenerate: () => _openGenerator(context)) : const _Empty(),
        ];

        // Built lazily: a wheel can add hundreds of games.
        return ListView.builder(
          // Ends above the dock: with extendBody the bottom padding is the dock's
          // real height (system navigation bar included).
          padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 24),
          itemCount: header.length + filtered.length,
          itemBuilder: (context, i) {
            if (i < header.length) return header[i];
            final g = filtered[i - header.length];
            final position = positions[g]!;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _GameRow(
                game: g,
                index: position + 1,
                checkedResult: stats.resultForContest(g.checkedContestNumber),
                quality: games.qualityAnalyzer.calculateQualityScore(g),
                // Per-card check against the latest contest, so one game can
                // be checked without "Conferir tudo" at the top.
                checkContest: last != null && g.checkedContestNumber != last.number
                    ? last.number
                    : null,
                onCheck: () {
                  HapticService.mediumImpact();
                  final checked = games.checkGame(position, last!);
                  if (checked == null) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(LotoSnackBar(
                      content: Text(l10n.gamesCheckedOne(position + 1, checked.matchesCount!, last.number)),
                    ));
                },
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameDetailScreen(
                        game: g,
                        gameIndex: position,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.count, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? s.selBg : s.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: LotoTokens.sans(
                size: 13,
                weight: FontWeight.w700,
                color: active ? s.selFg : s.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: active ? LotoTokens.lime : s.pageBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: LotoTokens.mono(
                  size: 11,
                  color: active ? LotoTokens.ink : s.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConferirBanner extends StatelessWidget {
  final int contestNumber;
  final VoidCallback onTap;
  const _ConferirBanner({required this.contestNumber, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The whole banner checks, not only its "Conferir" pill.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: LotoTokens.lime,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LotoTokens.ink, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: LotoTokens.ink,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.emoji_events, color: LotoTokens.lime, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.gamesCheckAll, style: LotoTokens.sans(size: 14, weight: FontWeight.w800)),
                Text(l10n.contest(contestNumber), style: LotoTokens.sans(size: 11, color: LotoTokens.ink.withValues(alpha: 0.8))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: LotoTokens.ink,
              borderRadius: BorderRadius.all(Radius.circular(999)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.gamesCheck, style: LotoTokens.sans(size: 12, weight: FontWeight.w700, color: LotoTokens.lime)),
                const Icon(Icons.arrow_forward, size: 14, color: LotoTokens.lime),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  final Game game;
  final int index;

  /// The contest this game was checked against, when it is loaded.
  final LotteryResult? checkedResult;
  final int quality;

  /// Latest contest this game can still be checked against; null hides the
  /// card's "Conferir" button (no result loaded, or already checked).
  final int? checkContest;
  final VoidCallback onCheck;
  final VoidCallback onTap;
  const _GameRow({
    required this.game,
    required this.index,
    required this.checkedResult,
    required this.quality,
    required this.checkContest,
    required this.onCheck,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final checked = game.matchesCount != null;
    final win = checked && game.matchesCount! >= 11;
    final matched = game.matches?.toSet() ?? const <int>{};

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: s.cardBorder, width: 1.5),
          boxShadow: win
              ? [BoxShadow(color: LotoTokens.lime.withValues(alpha: 0.5), spreadRadius: 3)]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(l10n.gamesRowEyebrow(index.toString().padLeft(3, '0'), game.generationStrategy?.label(l10n) ?? l10n.strategyOther), size: 9),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.revealNumbersCount(game.numbers.length),
                                maxLines: 1,
                                style: LotoTokens.sans(size: 18, weight: FontWeight.w800, letterSpacing: -0.36, color: s.textPrimary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: quality >= 75
                                  ? LotoTokens.lime
                                  : quality >= 60
                                      ? s.softTint
                                      : s.chipMuted,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.balanceBadge(quality),
                              style: LotoTokens.mono(size: 10, color: quality >= 75 ? LotoTokens.ink : s.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (checked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      // Design: --ink-2 / --cream, which flip in dark mode.
                      color: win ? LotoTokens.green : s.textPrimary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (win) const Icon(Icons.emoji_events, size: 12, color: Colors.white),
                        if (win) const SizedBox(width: 4),
                        Text(
                          l10n.pointsLower(game.matchesCount!),
                          style: LotoTokens.mono(
                            size: 12,
                            color: win ? Colors.white : s.pageBg,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: s.softTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(l10n.gamesUnchecked, style: LotoTokens.mono(size: 11, color: s.textMuted)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final n in game.sortedNumbers)
                  Ball(
                    n: n,
                    variant: checked && matched.contains(n)
                        ? BallVariant.match
                        : checked
                            ? BallVariant.dim
                            : BallVariant.defaultGreen,
                    size: BallSize.sm,
                  ),
              ],
            ),
            if (checkContest != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _CheckButton(contest: checkContest!, onTap: onCheck),
              ),
            ],
            if (win) ...[
              const SizedBox(height: 12),
              const DashedDivider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 14, color: LotoTokens.green),
                  const SizedBox(width: 8),
                  Text(
                    l10n.gamesEstimatedPrize(formatBrl(PrizeInfo.totalPrize(checkedResult, game.numbers.length, game.matchesCount!), withDecimals: true)),
                    style: LotoTokens.sans(size: 12, weight: FontWeight.w700, color: LotoTokens.green),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Card-level "Conferir no N" pill (lime, like the "Conferir tudo" banner).
class _CheckButton extends StatelessWidget {
  final int contest;
  final VoidCallback onTap;
  const _CheckButton({required this.contest, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        // Opaque so a tap on the pill never falls through to the card.
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: LotoTokens.lime,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LotoTokens.ink, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fact_check_outlined, size: 14, color: LotoTokens.ink),
              const SizedBox(width: 6),
              Text(
                l10n.gamesCheckOne(contest),
                style: LotoTokens.sans(size: 12, weight: FontWeight.w700, color: LotoTokens.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lime "+ Gerar" pill opening the generator from the games list.
class _GenerateButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _GenerateButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: LotoTokens.lime,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LotoTokens.ink, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 16, color: LotoTokens.ink),
              const SizedBox(width: 4),
              Text(label, style: LotoTokens.sans(size: 12, weight: FontWeight.w700, color: LotoTokens.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  /// Set when there are no saved games at all; null for a filter with no
  /// results, which gets its own message and no button.
  final VoidCallback? onGenerate;
  const _Empty({this.onGenerate});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: s.softTint,
              shape: BoxShape.circle,
              border: Border.all(color: s.cardBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.casino_outlined, size: 32, color: s.textPrimary),
          ),
          const SizedBox(height: 16),
          Text(
            onGenerate != null ? l10n.gamesEmptyTitle : l10n.gamesFilterEmptyTitle,
            style: LotoTokens.sans(
              size: 22,
              weight: FontWeight.w800,
              letterSpacing: -0.44,
              color: s.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            onGenerate != null ? l10n.gamesEmptySubtitle : l10n.gamesFilterEmptySubtitle,
            textAlign: TextAlign.center,
            style: LotoTokens.sans(size: 13, color: s.textMuted),
          ),
          if (onGenerate != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onGenerate,
              style: FilledButton.styleFrom(
                backgroundColor: LotoTokens.lime,
                foregroundColor: LotoTokens.ink,
                side: const BorderSide(color: LotoTokens.ink, width: 1.5),
              ),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(l10n.gamesGenerateFirst, style: LotoTokens.sans(size: 14, weight: FontWeight.w800, color: LotoTokens.ink)),
            ),
          ],
        ],
      ),
    );
  }
}
