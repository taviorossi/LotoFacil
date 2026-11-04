import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/lottery_result.dart';
import '../../models/number_statistics.dart';
import '../../providers/statistics_provider.dart';
import '../../services/haptic_service.dart';
import '../../services/lotofacil_service.dart';
import '../../services/money_format.dart';
import '../../services/trend_analyzer.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/design/loto_widgets.dart';
import '../../l10n/app_localizations.dart';

enum _StatsView { heatmap, trend, frequency }

class StatisticsTab extends StatefulWidget {
  const StatisticsTab({super.key});

  @override
  State<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends State<StatisticsTab> {
  String _period = '25';
  _StatsView _view = _StatsView.heatmap;

  /// Slice historical results to the active period window.
  List<LotteryResult> _slice(List<LotteryResult> all) {
    if (_period == 'all') return all;
    final n = int.tryParse(_period) ?? all.length;
    return all.take(n).toList();
  }

  /// Recompute frequency map across an arbitrary slice.
  List<NumberStatistics> _frequencies(List<LotteryResult> slice) {
    final list = drawFrequencies(slice).entries
        .map((e) => NumberStatistics(number: e.key, frequency: e.value))
        .toList();
    list.sort((a, b) => b.frequency.compareTo(a.frequency));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StatisticsProvider>(
      builder: (context, stats, _) {
        final allResults = stats.historicalResults;
        final slice = _slice(allResults);
        final sorted = slice.isNotEmpty
            ? _frequencies(slice)
            : stats.getStatisticsSortedByFrequency();
        final hot = sorted.take(5).toList();
        final cold = sorted.reversed.take(5).toList();
        final mostFreq = sorted.isNotEmpty ? sorted.first : null;
        final historic = allResults.length;
        final lastContest = stats.latestResult?.number ?? 0;

        // Real trend direction for the most frequent number — uses the
        // full-history TrendAnalyzer so the comparison is meaningful even
        // when the period selector is short.
        final trends = allResults.length >= 20
            ? stats.trendAnalyzer.analyzeTrends(allResults)
            : <NumberTrend>[];
        final heroTrend = mostFreq == null
            ? null
            : trends.where((t) => t.number == mostFreq.number).firstOrNull;

        final l10n = AppLocalizations.of(context);
        return ListView(
          // Ends above the dock: with extendBody the bottom padding is the dock's
          // real height (system navigation bar included).
          padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 24),
          children: [
            LotoTopBar(
              eyebrow: l10n.statsAnalysisEyebrow,
              title: l10n.statsTabTitle,
              right: LotoIconButton(
                icon: Icons.info_outline,
                tooltip: l10n.a11yHowItWorks,
                onTap: () => showLotoInfoSheet(
                  context,
                  title: l10n.statsInfoTitle,
                  body: l10n.statsInfoBody,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Period
            // No real draws yet (first launch / offline): don't show the
            // placeholder frequencies as if they were statistics.
            if (!stats.hasData)
              _NoDataState(loading: stats.isLoading, onRetry: stats.loadStatistics)
            else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: PillRowSelector(
                activeId: _period,
                onSelect: (v) {
                  HapticService.lightImpact();
                  setState(() => _period = v);
                },
                items: [
                  (id: '10', label: '10'),
                  (id: '25', label: '25'),
                  (id: '50', label: '50'),
                  (id: '100', label: '100'),
                  (id: 'all', label: l10n.statsPeriodAll),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
              child: Text(
                lastContest > 0
                    ? l10n.statsPeriodCaption(
                        _period == 'all' ? historic : int.parse(_period),
                        lastContest,
                      )
                    : l10n.statsNoDataLoaded,
                textAlign: TextAlign.center,
                style: LotoTokens.sans(size: 11, color: LotoSurface.of(context).textMuted),
              ),
            ),

            if (mostFreq != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: _MostHotHero(
                  stat: mostFreq,
                  totalContests: slice.length,
                  trend: heroTrend,
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                children: [
                  _ViewTab(
                    label: l10n.statsViewHeatmap,
                    icon: Icons.auto_awesome,
                    active: _view == _StatsView.heatmap,
                    onTap: () => setState(() => _view = _StatsView.heatmap),
                  ),
                  const SizedBox(width: 6),
                  _ViewTab(
                    label: l10n.statsViewTrend,
                    icon: Icons.show_chart,
                    active: _view == _StatsView.trend,
                    onTap: () => setState(() => _view = _StatsView.trend),
                  ),
                  const SizedBox(width: 6),
                  _ViewTab(
                    label: l10n.statsViewFrequency,
                    icon: Icons.local_fire_department,
                    active: _view == _StatsView.frequency,
                    onTap: () => setState(() => _view = _StatsView.frequency),
                  ),
                ],
              ),
            ),

            switch (_view) {
              _StatsView.heatmap => _HeatmapView(stats: sorted, draws: slice.length),
              _StatsView.trend => _TrendView(stats: sorted, allResults: allResults),
              _StatsView.frequency => _FrequencyView(stats: sorted),
            },

            SectionHead(eyebrow: l10n.statsExtremesEyebrow, title: l10n.statsTop5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _ExtremeList(draws: slice.length, stats: hot, color: LotoTokens.coral, bg: LotoSurface.of(context).surfaceCoral, edge: LotoSurface.of(context).edgeCoral, label: l10n.hotEyebrow, icon: Icons.local_fire_department, variant: BallVariant.hot)),
                    const SizedBox(width: 12),
                    Expanded(child: _ExtremeList(draws: slice.length, stats: cold, color: LotoTokens.ice, bg: LotoSurface.of(context).surfaceIce, edge: LotoSurface.of(context).edgeIce, label: l10n.coldEyebrow, icon: Icons.ac_unit, variant: BallVariant.cold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            SectionHead(eyebrow: l10n.statsPatternsEyebrow, title: l10n.statsDistributionTitle),
            _DistributionCards(draws: slice),
            ],
          ],
        );
      },
    );
  }
}

/// "Distribuição" cards from the design: odd/even split, sum range and
/// numbers per decade, averaged over the selected draws.
class _DistributionCards extends StatelessWidget {
  final List<LotteryResult> draws;
  const _DistributionCards({required this.draws});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = draws.where((r) => r.drawnNumbers.isNotEmpty).toList();
    if (valid.isEmpty) return const SizedBox.shrink();

    final n = valid.length;
    final sums = valid.map((r) => r.drawnNumbers.fold<int>(0, (a, b) => a + b)).toList();
    double avgWhere(bool Function(int) test) =>
        valid.map((r) => r.drawnNumbers.where(test).length).fold<int>(0, (a, b) => a + b) / n;
    final locale = Localizations.localeOf(context).toString();
    String one(double v) => formatDecimal(v, locale);
    final (idealMin, idealMax) = LotofacilService.calculateSumRange(15);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        children: [
          _PatternCard(
            title: l10n.statsOddEvenTitle,
            values: [
              (l10n.statsOdds, one(avgWhere((x) => x.isOdd)), null),
              (l10n.statsEvens, one(avgWhere((x) => x.isEven)), LotoTokens.green),
            ],
            note: l10n.statsPerDrawAverage,
          ),
          const SizedBox(height: 12),
          _PatternCard(
            title: l10n.statsSumTitle,
            values: [
              (l10n.statsMin, '${sums.reduce((a, b) => a < b ? a : b)}', null),
              (l10n.statsAverage, '${(sums.fold<int>(0, (a, b) => a + b) / n).round()}', null),
              (l10n.statsMax, '${sums.reduce((a, b) => a > b ? a : b)}', null),
            ],
            note: l10n.statsIdealRange(idealMin, idealMax),
          ),
          const SizedBox(height: 12),
          _PatternCard(
            title: l10n.statsDecadesTitle,
            values: [
              ('1-9', one(avgWhere((x) => x <= 9)), null),
              ('10-19', one(avgWhere((x) => x >= 10 && x <= 19)), null),
              ('20-25', one(avgWhere((x) => x >= 20)), null),
            ],
            note: l10n.statsPerRangeAverage,
          ),
        ],
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  final String title;
  final List<(String, String, Color?)> values;
  final String note;
  const _PatternCard({required this.title, required this.values, required this.note});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (label, value, color) in values)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(label.toUpperCase(), size: 9, opacity: 0.6),
                      const SizedBox(height: 2),
                      Text(value, style: LotoTokens.mono(size: 22, color: color ?? s.textPrimary)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(note, style: LotoTokens.sans(size: 11, color: s.textMuted)),
        ],
      ),
    );
  }
}

class _NoDataState extends StatelessWidget {
  final bool loading;
  final Future<void> Function() onRetry;
  const _NoDataState({required this.loading, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 60, 32, 20),
      child: Column(
        children: [
          if (loading)
            const CircularProgressIndicator()
          else
            Icon(Icons.cloud_off, size: 48, color: s.textMuted),
          const SizedBox(height: 16),
          Text(
            loading ? l10n.statsLoading : l10n.statsNoData,
            textAlign: TextAlign.center,
            style: LotoTokens.sans(size: 15, weight: FontWeight.w700, color: s.textPrimary),
          ),
          if (!loading) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ],
      ),
    );
  }
}

class _ViewTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ViewTab({required this.label, required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? s.selBg : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: s.cardBorder, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: active ? s.selFg : s.textPrimary),
              const SizedBox(width: 6),
              // Shrinks rather than cutting the label ("Frequên…").
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: LotoTokens.sans(
                      size: 12,
                      weight: FontWeight.w700,
                      color: active ? s.selFg : s.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MostHotHero extends StatelessWidget {
  final NumberStatistics stat;
  final int totalContests;
  final NumberTrend? trend;
  const _MostHotHero({
    required this.stat,
    required this.totalContests,
    this.trend,
  });

  String _trendText(AppLocalizations l10n) {
    if (trend == null) return '';
    final pct = (trend!.changeRate * 100).round();
    switch (trend!.direction) {
      case TrendDirection.rising:
        return ' · ↑ $pct%';
      case TrendDirection.falling:
        return ' · ↓ $pct%';
      case TrendDirection.stable:
        return ' · ${l10n.statsTrendStable}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final pct = totalContests == 0 ? 0 : (stat.frequency * 100 / totalContests).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: s.invertedSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(l10n.statsHottest, color: LotoTokens.lime, opacity: 1, size: 10),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: LotoTokens.display(size: 24, color: LotoTokens.cream),
                    children: [
                      TextSpan(text: l10n.statsHeroPrefix),
                      TextSpan(
                        text: l10n.statsHeroCount(stat.frequency, totalContests == 0 ? '?' : '$totalContests'),
                        style: LotoTokens.display(size: 24, color: LotoTokens.lime),
                      ),
                      TextSpan(text: l10n.statsHeroSuffix),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$pct%${_trendText(l10n)}',
                  style: LotoTokens.sans(size: 12, color: LotoTokens.cream.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: LotoTokens.cream, width: 3),
            ),
            child: Ball(n: stat.number, variant: BallVariant.lime, size: BallSize.xl),
          ),
        ],
      ),
    );
  }
}

class _ExtremeList extends StatelessWidget {
  /// Draws in the selected period; frequencies are shown as % of these.
  final int draws;
  final List<NumberStatistics> stats;
  final Color color;
  final Color bg;
  final Color edge;
  final String label;
  final IconData icon;
  final BallVariant variant;
  const _ExtremeList({
    required this.draws,
    required this.stats,
    required this.color,
    required this.bg,
    required this.edge,
    required this.label,
    required this.icon,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final maxFreq = stats.fold<int>(0, (a, b) => b.frequency > a ? b.frequency : a);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: edge, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Eyebrow(label, size: 10, color: s.textPrimary),
            ],
          ),
          const SizedBox(height: 12),
          for (final s in stats) ...[
            Row(
              children: [
                Ball(n: s.number, variant: variant, size: BallSize.sm),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_percentOf(s.frequency, draws), style: LotoTokens.mono(size: 13, color: LotoSurface.of(context).textPrimary)),
                      const SizedBox(height: 2),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: maxFreq == 0 ? 0 : s.frequency / maxFreq,
                          minHeight: 4,
                          backgroundColor: LotoSurface.of(context).track,
                          valueColor: AlwaysStoppedAnimation(color),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Frequency as a whole-number percentage of [draws] (design shows "64%").
String _percentOf(int frequency, int draws) =>
    draws == 0 ? '$frequency' : '${(frequency * 100 / draws).round()}%';

class _HeatmapView extends StatelessWidget {
  final List<NumberStatistics> stats;
  final int draws;
  const _HeatmapView({required this.stats, required this.draws});

  Color _heatColor(double t) {
    if (t > 0.66) return LotoTokens.coral;
    if (t > 0.33) return LotoTokens.gold;
    return LotoTokens.ice;
  }

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final max = stats.map((s) => s.frequency).reduce((a, b) => a > b ? a : b);
    final surf = LotoSurface.of(context);
    final min = stats.map((s) => s.frequency).reduce((a, b) => a < b ? a : b);
    final byNumber = [...stats]..sort((a, b) => a.number.compareTo(b.number));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surf.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: surf.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(l10n.statsFrequencyEyebrow, size: 9, opacity: 0.6),
                      const SizedBox(height: 2),
                      Text(l10n.statsAll25, style: LotoTokens.sans(size: 15, weight: FontWeight.w700, color: surf.textPrimary)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: LotoTokens.ice, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 4),
                    Text(_percentOf(min, draws), style: LotoTokens.mono(size: 10, color: surf.textPrimary)),
                    const SizedBox(width: 6),
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: LotoTokens.gold, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 6),
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: LotoTokens.coral, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 4),
                    Text(_percentOf(max, draws), style: LotoTokens.mono(size: 10, color: surf.textPrimary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            NumGrid5x5(
              gap: 6,
              builder: (n) {
                final s = byNumber.firstWhere(
                  (e) => e.number == n,
                  orElse: () => NumberStatistics(number: n, frequency: 0),
                );
                final t = max == min ? 0.5 : (s.frequency - min) / (max - min);
                final color = _heatColor(t.toDouble());
                final fg = t > 0.33 && t <= 0.66 ? LotoTokens.ink : Colors.white;
                return [
                  PopIn(
                    key: ValueKey('heat-$n'),
                    delay: Duration(milliseconds: (n - 1) * 15),
                    duration: const Duration(milliseconds: 400),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: surf.cardBorder, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(n.toString().padLeft(2, '0'),
                              style: LotoTokens.mono(size: 16, color: fg, letterSpacing: -0.32)),
                          const SizedBox(height: 2),
                          Text(_percentOf(s.frequency, draws),
                              style: LotoTokens.mono(size: 9, color: fg.withValues(alpha: 0.8))),
                        ],
                      ),
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendView extends StatelessWidget {
  final List<NumberStatistics> stats;
  final List<LotteryResult> allResults;
  const _TrendView({required this.stats, required this.allResults});

  /// For each of the given numbers, compute its hit rate (% of contests in
  /// the window where it appeared) across a series of expanding windows:
  /// last 10, 15, 20, 25, 30, 50, 100, all.
  Map<int, List<double>> _buildSeries(List<int> nums) {
    if (allResults.isEmpty) return {for (final n in nums) n: const []};
    const windows = [10, 15, 20, 25, 30, 50, 100];
    final series = <int, List<double>>{};
    for (final n in nums) {
      final out = <double>[];
      for (final w in windows) {
        final slice = allResults.take(w).toList();
        if (slice.length < 3) continue;
        final hits = slice.where((r) => r.drawnNumbers.contains(n)).length;
        out.add(hits * 100 / slice.length);
      }
      // Plus the full-history datapoint.
      final allHits = allResults.where((r) => r.drawnNumbers.contains(n)).length;
      out.add(allHits * 100 / allResults.length);
      series[n] = out;
    }
    return series;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final surf = LotoSurface.of(context);
    final top = stats.take(3).toList();
    final series = _buildSeries(top.map((s) => s.number).toList());
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surf.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: surf.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(l10n.statsEvolutionEyebrow, size: 9, opacity: 0.6),
                    Text(l10n.statsTop3, style: LotoTokens.sans(size: 15, weight: FontWeight.w700, color: surf.textPrimary)),
                  ],
                ),
                Row(
                  children: [
                    for (int i = 0; i < top.length; i++) ...[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: [LotoTokens.coral, LotoTokens.goldDeep, LotoTokens.ice][i],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        top[i].number.toString().padLeft(2, '0'),
                        style: LotoTokens.mono(size: 11, color: surf.textPrimary),
                      ),
                      if (i < top.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: CustomPaint(
                size: const Size(double.infinity, 180),
                painter: _TrendPainter(numbers: top.map((s) => s.number).toList(), series: series),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final w in ['10', '15', '20', '25', '30', '50', '100', AppLocalizations.of(context).statsPeriodAll])
                  Text(w, style: LotoTokens.mono(size: 9, color: surf.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<int> numbers;
  final Map<int, List<double>> series;
  _TrendPainter({required this.numbers, required this.series});
  static const _colors = [LotoTokens.coral, LotoTokens.goldDeep, LotoTokens.ice];

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = LotoTokens.hairline
      ..strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (numbers.isEmpty) return;

    // Compute a global y-range across all series for stable scaling.
    final allValues = series.values.expand((l) => l).toList();
    if (allValues.isEmpty) return;
    final maxV = allValues.reduce((a, b) => a > b ? a : b);
    final minV = allValues.reduce((a, b) => a < b ? a : b);
    final pad = ((maxV - minV) * 0.15).clamp(2, 999).toDouble();
    final lo = (minV - pad).clamp(0, 100).toDouble();
    final hi = (maxV + pad).clamp(0, 100).toDouble();
    final span = (hi - lo) <= 0 ? 1.0 : (hi - lo);

    for (int i = 0; i < numbers.length; i++) {
      final color = _colors[i % _colors.length];
      final data = series[numbers[i]] ?? const <double>[];
      if (data.length < 2) continue;
      final paint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final points = List<Offset>.generate(data.length, (j) {
        final t = j / (data.length - 1);
        final x = size.width * t;
        final y = size.height - ((data[j] - lo) / span) * size.height;
        return Offset(x, y.clamp(8, size.height - 8));
      });

      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);

      final dot = Paint()..color = color;
      for (final p in points) {
        canvas.drawCircle(p, 3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.numbers != numbers || old.series != series;
}

class _FrequencyView extends StatelessWidget {
  final List<NumberStatistics> stats;
  const _FrequencyView({required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final surf = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final max = stats.first.frequency;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surf.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: surf.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(l10n.statsRankingEyebrow, size: 9, opacity: 0.6),
            const SizedBox(height: 12),
            for (int i = 0; i < stats.length; i++) ...[
              SlideUp(
                key: ValueKey('freq-${stats[i].number}'),
                delay: Duration(milliseconds: i * 30),
                duration: const Duration(milliseconds: 450),
                child: _FreqRow(rank: i + 1, stat: stats[i], max: max),
              ),
              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
    );
  }
}

class _FreqRow extends StatefulWidget {
  final int rank;
  final NumberStatistics stat;
  final int max;
  const _FreqRow({required this.rank, required this.stat, required this.max});

  @override
  State<_FreqRow> createState() => _FreqRowState();
}

class _FreqRowState extends State<_FreqRow> {
  /// False until the first frame, so bars grow in from zero once.
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    // Recomputed on every build so the bar follows period changes and newly
    // loaded data (the row's state is kept across rebuilds by its key).
    final target = !_shown || widget.max == 0 ? 0.0 : widget.stat.frequency / widget.max;
    final isHot = widget.rank <= 8;
    final isCold = widget.rank > 17;
    final variant = isHot ? BallVariant.hot : isCold ? BallVariant.cold : BallVariant.cream;
    final color = isHot ? LotoTokens.coral : isCold ? LotoTokens.ice : s.textPrimary;

    return Row(
      children: [
        SizedBox(width: 18, child: Text('${widget.rank}', style: LotoTokens.mono(size: 10, color: s.textMuted))),
        const SizedBox(width: 8),
        Ball(n: widget.stat.number, variant: variant, size: BallSize.sm),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 16,
              color: s.softTint,
              child: Align(
                alignment: Alignment.centerLeft,
                child: LayoutBuilder(
                  builder: (context, c) => TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: target),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Container(
                      width: c.maxWidth * value,
                      color: color,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '${widget.stat.frequency}',
            textAlign: TextAlign.right,
            style: LotoTokens.mono(size: 12, color: s.textPrimary),
          ),
        ),
      ],
    );
  }
}
