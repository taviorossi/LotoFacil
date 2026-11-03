import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../models/lottery_result.dart';
import '../models/prize_info.dart';
import '../providers/statistics_provider.dart';
import '../services/money_format.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';

enum _SortMode { byHitsDesc, byContestDesc }

class _ContestComparison {
  final LotteryResult result;
  final int gameSize;
  final int hits;
  final List<int> matched;

  const _ContestComparison({
    required this.result,
    required this.gameSize,
    required this.hits,
    required this.matched,
  });

  /// Sums every winning 15-number bet when the game has more than 15 numbers.
  double? get prize => PrizeInfo.totalPrize(result, gameSize, hits);
}

class GameComparisonScreen extends StatefulWidget {
  final Game game;
  final int gameIndex;

  const GameComparisonScreen({
    super.key,
    required this.game,
    required this.gameIndex,
  });

  @override
  State<GameComparisonScreen> createState() => _GameComparisonScreenState();
}

class _GameComparisonScreenState extends State<GameComparisonScreen> {
  _SortMode _sort = _SortMode.byHitsDesc;
  bool _loadAttempted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLoaded());
  }

  Future<void> _ensureLoaded() async {
    final stats = context.read<StatisticsProvider>();
    if (stats.historicalResults.isEmpty && !stats.isLoading && !_loadAttempted) {
      _loadAttempted = true;
      await stats.loadStatistics();
    }
  }

  List<_ContestComparison> _compare(List<LotteryResult> results) {
    final picks = widget.game.numbers.toSet();
    final out = <_ContestComparison>[];
    for (final r in results) {
      if (r.drawnNumbers.length != 15) continue;
      final matched = r.drawnNumbers.where(picks.contains).toList()..sort();
      out.add(_ContestComparison(
        result: r,
        gameSize: widget.game.numbers.length,
        hits: matched.length,
        matched: matched,
      ));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final id = (widget.gameIndex + 1).toString().padLeft(3, '0');
    return Scaffold(
      backgroundColor: LotoSurface.of(context).pageBg,
      body: SafeArea(
        child: Consumer<StatisticsProvider>(
          builder: (context, stats, _) {
            final history = stats.historicalResults;
            final comparisons = _compare(history);
            final sorted = List<_ContestComparison>.from(comparisons)
              ..sort((a, b) {
                switch (_sort) {
                  case _SortMode.byHitsDesc:
                    final cmp = b.hits.compareTo(a.hits);
                    if (cmp != 0) return cmp;
                    return b.result.number.compareTo(a.result.number);
                  case _SortMode.byContestDesc:
                    return b.result.number.compareTo(a.result.number);
                }
              });

            return ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                _buildHeader(id),
                _buildPicksStrip(),
                if (stats.isLoading && history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (history.isEmpty)
                  _buildEmptyState()
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: _SummaryCard(comparisons: comparisons),
                  ),
                  _buildSortBar(),
                  for (final c in sorted)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: _ContestRow(comparison: c),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(String id) {
    final l10n = AppLocalizations.of(context);
    return Padding(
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
                Eyebrow(l10n.cmpHeaderEyebrow(id), size: 10),
                const SizedBox(height: 2),
                Text(
                  l10n.previousDraws,
                  style: LotoTokens.sans(size: 17, weight: FontWeight.w700, letterSpacing: -0.34, color: LotoSurface.of(context).textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildPicksStrip() {
    final picks = widget.game.sortedNumbers;
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(l10n.cmpYourNumbers, size: 10),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final n in picks)
                  Ball(n: n, variant: BallVariant.defaultGreen, size: BallSize.sm),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      child: Column(
        children: [
          Icon(Icons.history, size: 48, color: s.textMuted),
          const SizedBox(height: 12),
          Text(
            l10n.cmpNoDraws,
            style: LotoTokens.sans(size: 16, weight: FontWeight.w700, color: s.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.cmpCheckConnection,
            textAlign: TextAlign.center,
            style: LotoTokens.sans(size: 12, color: s.textMuted),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.read<StatisticsProvider>().loadStatistics(),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildSortBar() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Eyebrow(l10n.cmpDrawsEyebrow, size: 10),
          const Spacer(),
          _SortChip(
            label: l10n.cmpSortMostPoints,
            selected: _sort == _SortMode.byHitsDesc,
            onTap: () => setState(() => _sort = _SortMode.byHitsDesc),
          ),
          const SizedBox(width: 6),
          _SortChip(
            label: l10n.cmpSortRecent,
            selected: _sort == _SortMode.byContestDesc,
            onTap: () => setState(() => _sort = _SortMode.byContestDesc),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SortChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? s.selBg : s.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: s.cardBorder, width: 1.2),
        ),
        child: Text(
          label,
          style: LotoTokens.sans(
            size: 11,
            weight: FontWeight.w700,
            color: selected ? s.selFg : s.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<_ContestComparison> comparisons;
  const _SummaryCard({required this.comparisons});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final n = comparisons.length;
    if (n == 0) {
      return const SizedBox.shrink();
    }
    final hits = comparisons.map((c) => c.hits).toList();
    final best = hits.reduce((a, b) => a > b ? a : b);
    final worst = hits.reduce((a, b) => a < b ? a : b);
    final avg = hits.fold<int>(0, (a, b) => a + b) / n;

    final bestComp = comparisons.firstWhere((c) => c.hits == best);

    final dist = <int, int>{for (var k = 11; k <= 15; k++) k: 0};
    var totalPrize = 0.0;
    var winning = 0;
    for (final c in comparisons) {
      if (c.hits >= 11 && c.hits <= 15) {
        dist[c.hits] = (dist[c.hits] ?? 0) + 1;
        totalPrize += c.prize ?? 0;
        winning++;
      }
    }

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
          Eyebrow(l10n.cmpHistoricalPerformance),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _StatBlock(label: l10n.cmpDrawsEyebrow, value: '$n')),
              Expanded(child: _StatBlock(label: l10n.homeStatBest, value: l10n.pointsLower(best), accent: best >= 11)),
              Expanded(child: _StatBlock(label: l10n.cmpAverage, value: formatDecimal(avg, Localizations.localeOf(context).toString()))),
              Expanded(child: _StatBlock(label: l10n.cmpWorst, value: l10n.pointsLower(worst))),
            ],
          ),
          const SizedBox(height: 14),
          const DashedDivider(),
          const SizedBox(height: 12),
          Text(
            l10n.cmpBestContest(bestComp.result.number, best),
            style: LotoTokens.sans(size: 12, color: s.textMuted),
          ),
          const SizedBox(height: 14),
          Eyebrow(l10n.cmpPrizeTiers, size: 10),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var k = 15; k >= 11; k--)
                Expanded(child: _TierCell(points: k, count: dist[k] ?? 0)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(l10n.cmpWinningContests, size: 9, opacity: 0.6),
                    const SizedBox(height: 2),
                    Text(l10n.cmpCountOf(winning, n), style: LotoTokens.mono(size: 18, color: s.textPrimary)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(l10n.cmpTotalPrize, size: 9, opacity: 0.6),
                    const SizedBox(height: 2),
                    Text(
                      formatBrl(totalPrize, withDecimals: false),
                      style: LotoTokens.mono(
                        size: 18,
                        color: totalPrize > 0 ? LotoTokens.green : s.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String label;
  final String value;
  final bool accent;
  const _StatBlock({required this.label, required this.value, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(label, size: 9, opacity: 0.6),
        const SizedBox(height: 2),
        Text(
          value,
          style: LotoTokens.mono(
            size: 18,
            color: accent ? LotoTokens.green : LotoSurface.of(context).textPrimary,
          ),
        ),
      ],
    );
  }
}

class _TierCell extends StatelessWidget {
  final int points;
  final int count;
  const _TierCell({required this.points, required this.count});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final hit = count > 0;
    // Lime keeps ink text in both themes (--ink-fixed).
    final fg = hit ? LotoTokens.ink : s.textPrimary;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: hit ? LotoTokens.lime : s.softTint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: s.cardBorder, width: 1),
      ),
      child: Column(
        children: [
          Text(AppLocalizations.of(context).pointsLower(points), style: LotoTokens.sans(size: 10, weight: FontWeight.w700, color: fg)),
          const SizedBox(height: 2),
          Text('$count', style: LotoTokens.mono(size: 16, color: fg)),
        ],
      ),
    );
  }
}

class _ContestRow extends StatelessWidget {
  final _ContestComparison comparison;
  const _ContestRow({required this.comparison});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final r = comparison.result;
    final hits = comparison.hits;
    final win = hits >= 11;
    final prize = comparison.prize;
    final dateStr = '${r.date.day.toString().padLeft(2, '0')}/'
        '${r.date.month.toString().padLeft(2, '0')}/'
        '${r.date.year}';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: win ? LotoTokens.lime : s.softTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: s.cardBorder, width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$hits', style: LotoTokens.mono(size: 18, color: win ? LotoTokens.ink : s.textPrimary)),
                Text(l10n.cmpPtsUnit, style: LotoTokens.sans(size: 9, color: win ? LotoTokens.inkSoft : s.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('#${r.number}', style: LotoTokens.sans(size: 13, weight: FontWeight.w700, color: s.textPrimary)),
                    const SizedBox(width: 8),
                    Text(dateStr, style: LotoTokens.sans(size: 11, color: s.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                if (win && prize != null && prize > 0)
                  Text(
                    formatBrl(prize, withDecimals: false),
                    style: LotoTokens.mono(size: 13, color: LotoTokens.green),
                  )
                else
                  Text(
                    l10n.cmpNoPrize,
                    style: LotoTokens.sans(size: 11, color: s.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
