import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/strategy_labels.dart';
import '../../models/game.dart';
import '../../models/generation_strategy.dart';
import '../../models/lottery_result.dart';
import '../../providers/game_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../services/draw_schedule.dart';
import '../../services/haptic_service.dart';
import '../../services/money_format.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/design/loto_logo.dart';
import '../../widgets/design/loto_widgets.dart';
import '../../widgets/design/strategy_style.dart';
import '../contest_selector_screen.dart';
import '../game_detail_screen.dart';
import '../generator_screen.dart';
import '../main_navigation_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, StatisticsProvider>(
      builder: (context, games, stats, _) {
        final lastResult = stats.latestResult;
        final saved = games.generatedGames;
        final pendingChecks = saved.where((g) => g.matchesCount == null).length;

        // Ranked over the last 25 draws, as the section label says.
        final counts = drawFrequencies(stats.historicalResults.take(25));
        final ranked = counts.keys.toList()
          ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
        final hot = ranked.take(5).toList();
        final cold = ranked.reversed.take(5).toList();

        final l10n = AppLocalizations.of(context);
        final localeTag = Localizations.localeOf(context).toLanguageTag();
        final nextDraw = nextDrawDateTime(
          apiNextDate: lastResult?.nextDrawDate,
          now: DateTime.now(),
        );

        return RefreshIndicator(
          color: LotoTokens.ink,
          backgroundColor: LotoTokens.lime,
          onRefresh: stats.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Ends above the dock: with extendBody the bottom padding is the dock's
            // real height (system navigation bar included).
            padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 24),
            children: [
              _Header(pendingChecks: pendingChecks),
              const SizedBox(height: 12),
              _NextDrawTicket(
                contestNumber: lastResult?.nextContestNumber ??
                    ((lastResult?.number ?? 0) + 1),
                weekday: weekdayShort(nextDraw, localeTag).toUpperCase(),
                drawDate: formatDayMonth(nextDraw, localeTag),
                prize: formatBrl(lastResult?.nextEstimatedPrize, withDecimals: false),
                nextDraw: nextDraw,
              ),
              const SizedBox(height: 20),
              _StatsRow(jogos: saved.length, vitorias: games.winningGames, melhor: games.bestScore),
              const SizedBox(height: 28),
              _GerarJogoCta(onTap: () {
                HapticService.mediumImpact();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GeneratorScreen()),
                );
              }),
              const SizedBox(height: 28),
              if (lastResult != null) ...[
                SectionHead(
                  eyebrow: l10n.homeLastResultEyebrow(
                    lastResult.number,
                    formatDayMonth(lastResult.date, localeTag),
                  ),
                  title: l10n.lastResult,
                  action: l10n.homeSeeMore,
                  onAction: () => MainNavigationScreen.currentTab.value =
                      MainNavigationScreen.statisticsTab,
                ),
                _LastResultCard(result: lastResult),
                const SizedBox(height: 28),
              ],
              // Only with real draws loaded; before that the frequencies are placeholders.
              if (stats.hasData) ...[
                SectionHead(
                  eyebrow: l10n.homeHotColdEyebrow,
                  title: l10n.homeHotColdTitle,
                  action: l10n.homeSeeEverything,
                  onAction: () => MainNavigationScreen.currentTab.value =
                      MainNavigationScreen.statisticsTab,
                ),
                _HotColdRow(hot: hot, cold: cold),
              ],
              if (saved.isNotEmpty) ...[
                const SizedBox(height: 28),
                SectionHead(
                  eyebrow: l10n.homeYourGamesEyebrow(saved.length),
                  title: l10n.homeYourGamesTitle,
                  action: l10n.homeSeeAll,
                  onAction: () => MainNavigationScreen.currentTab.value =
                      MainNavigationScreen.gamesTab,
                ),
                _RecentCarousel(allGames: saved),
              ],
              const SizedBox(height: 28),
              SectionHead(eyebrow: l10n.homeStrategiesEyebrow, title: l10n.homeStrategiesTitle),
              const _StrategyGrid(),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

// ─── Top header bar ────────────────────────────────────────
class _Header extends StatelessWidget {
  final int pendingChecks;
  const _Header({this.pendingChecks = 0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
      child: Row(
        children: [
          const LotoLogo(size: 32),
          const Spacer(),
          LotoIconButton(
            icon: Icons.notifications_none,
            tooltip: AppLocalizations.of(context).a11yPendingChecks,
            badge: pendingChecks > 0 ? '$pendingChecks' : null,
            onTap: () => MainNavigationScreen.currentTab.value =
                MainNavigationScreen.gamesTab,
          ),
          const SizedBox(width: 8),
          LotoIconButton(
            icon: Icons.history,
            tooltip: AppLocalizations.of(context).a11yPastContests,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ContestSelectorScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Próximo sorteio striped ticket ────────────────────────
class _NextDrawTicket extends StatelessWidget {
  final int contestNumber;
  final String weekday;
  final String drawDate;
  final String prize;
  final DateTime nextDraw;
  const _NextDrawTicket({
    required this.contestNumber,
    required this.weekday,
    required this.drawDate,
    required this.prize,
    required this.nextDraw,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LotoTokens.rLg),
        child: Container(
          decoration: BoxDecoration(
            color: s.invertedSurface,
            borderRadius: BorderRadius.circular(LotoTokens.rLg),
          ),
          child: Column(
            children: [
              const StripedBand(),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const PulseDot(),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Eyebrow(
                              l10n.homeNextDrawEyebrow(weekday, drawDate),
                              color: LotoTokens.lime,
                              opacity: 1,
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    DisplayText(l10n.homeContestTitle, size: 30, color: LotoTokens.cream),
                    DisplayText(l10n.homeContestNumber(contestNumber), size: 30, color: LotoTokens.lime),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: DashedDivider(
                        color: LotoTokens.cream.withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Eyebrow(
                                l10n.homeEstimate,
                                color: LotoTokens.cream,
                                opacity: 0.55,
                                size: 9,
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  prize,
                                  maxLines: 1,
                                  style: LotoTokens.mono(
                                    size: 28,
                                    color: LotoTokens.lime,
                                    letterSpacing: -0.56,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Eyebrow(
                              l10n.homeCountdownIn,
                              color: LotoTokens.cream,
                              opacity: 0.55,
                              size: 9,
                            ),
                            const SizedBox(height: 4),
                            _LiveCountdown(
                              target: nextDraw,
                              style: LotoTokens.mono(
                                size: 22,
                                color: LotoTokens.cream,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const StripedBand(height: 8, stripeWidth: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// Self-contained 1Hz ticker so only the countdown text rebuilds, not the whole tab.
class _LiveCountdown extends StatefulWidget {
  final DateTime target;
  final TextStyle style;
  const _LiveCountdown({required this.target, required this.style});

  @override
  State<_LiveCountdown> createState() => _LiveCountdownState();
}

class _LiveCountdownState extends State<_LiveCountdown> {
  late Timer _ticker;
  late String _text;

  @override
  void initState() {
    super.initState();
    _text = _format(widget.target.difference(DateTime.now()));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = _format(widget.target.difference(DateTime.now()));
      if (next != _text) setState(() => _text = next);
    });
  }

  @override
  void didUpdateWidget(_LiveCountdown old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) {
      _text = _format(widget.target.difference(DateTime.now()));
    }
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  static String _format(Duration d) {
    if (d.isNegative) return '00:00:00';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
  }

  @override
  Widget build(BuildContext context) => Text(_text, style: widget.style);
}

// ─── Stats pill row ─────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int jogos;
  final int vitorias;
  final int melhor;
  const _StatsRow({required this.jogos, required this.vitorias, required this.melhor});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: StatPill(label: l10n.homeStatGames, value: '$jogos', icon: Icons.casino_outlined),
            ),
            Expanded(
              child: StatPill(
                label: l10n.homeStatHits,
                value: '$vitorias',
                icon: Icons.emoji_events_outlined,
                color: LotoTokens.green,
              ),
            ),
            Expanded(
              child: StatPill(
                label: l10n.homeStatBest,
                value: melhor == 0 ? '—' : '$melhor',
                icon: Icons.star_border,
                color: s.goldDeep,
                lastInRow: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Big lime CTA ──────────────────────────────────────────
class _GerarJogoCta extends StatelessWidget {
  final VoidCallback onTap;
  const _GerarJogoCta({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ChunkyButton(
        onTap: onTap,
        radius: 28,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
        child: Row(
          children: [
            // Text on the lime button stays ink in both themes (--ink-fixed).
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(l10n.homeCtaEyebrow, size: 10, color: LotoTokens.ink),
                  const SizedBox(height: 4),
                  DisplayText(l10n.homeCtaLine1, size: 36, color: LotoTokens.ink),
                  DisplayText(l10n.homeCtaLine2, size: 36, color: LotoTokens.ink),
                ],
              ),
            ),
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: LotoTokens.ink,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.arrow_forward, color: LotoTokens.lime, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Last result 5×5 ──────────────────────────────────────
class _LastResultCard extends StatelessWidget {
  final LotteryResult? result;
  const _LastResultCard({this.result});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final drawn = result?.drawnNumbers.toSet() ??
        const {1, 3, 5, 7, 8, 11, 13, 14, 16, 17, 18, 19, 22, 23, 25};

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NumGrid5x5(
              gap: 6,
              builder: (n) => [
                PopIn(
                  delay: Duration(milliseconds: (n - 1) * 15),
                  child: Ball(
                    n: n,
                    variant: drawn.contains(n) ? BallVariant.lime : BallVariant.dim,
                    size: BallSize.sm,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const DashedDivider(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(l10n.home15Hits, size: 9, opacity: 0.65),
                      const SizedBox(height: 2),
                      Text(
                        _winnersLabel(l10n, result),
                        style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Eyebrow(l10n.homePrize15, size: 9, opacity: 0.65),
                    const SizedBox(height: 2),
                    Text(
                      formatBrl(result?.tierForMatches(15)?.prize, withDecimals: true),
                      style: LotoTokens.mono(size: 16, color: LotoTokens.green),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _winnersLabel(AppLocalizations l10n, LotteryResult? r) {
    final tier = r?.tierForMatches(15);
    if (tier == null) return l10n.homeWinnersUnknown;
    if (tier.winners == 0) return l10n.homeAccumulated;
    return l10n.homeWinners(tier.winners);
  }
}

// ─── Hot / Cold split ──────────────────────────────────────
class _HotColdRow extends StatelessWidget {
  final List<int> hot;
  final List<int> cold;
  const _HotColdRow({required this.hot, required this.cold});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _ExtremeCard(
                label: l10n.hotEyebrow,
                icon: Icons.local_fire_department,
                iconColor: LotoTokens.coral,
                bg: s.surfaceCoral,
                edge: s.edgeCoral,
                numbers: hot,
                variant: BallVariant.hot,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ExtremeCard(
                label: l10n.coldEyebrow,
                icon: Icons.ac_unit,
                iconColor: LotoTokens.ice,
                bg: s.surfaceIce,
                edge: s.edgeIce,
                numbers: cold,
                variant: BallVariant.cold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtremeCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final Color edge;
  final List<int> numbers;
  final BallVariant variant;
  const _ExtremeCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bg,
    required this.edge,
    required this.numbers,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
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
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Eyebrow(label, size: 10),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < numbers.length; i++)
                PopIn(
                  delay: Duration(milliseconds: 100 + i * 50),
                  child: Ball(n: numbers[i], variant: variant, size: BallSize.sm),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Recent games carousel ─────────────────────────────────
class _RecentCarousel extends StatelessWidget {
  final List<Game> allGames;
  const _RecentCarousel({required this.allGames});

  /// Card height for [count] small balls: 6 per row in a 240px card.
  static double _cardHeight(int count) {
    final rows = (count + 5) ~/ 6;
    return 28 + 24 + rows * 32.0 + (rows - 1) * 4.0;
  }

  @override
  Widget build(BuildContext context) {
    // Newest first, keeping each game's position in the full list so the
    // card number matches the Games tab and the detail screen.
    final recent = [
      for (var i = allGames.length - 1; i >= 0 && i >= allGames.length - 5; i--) i,
    ];
    final tallest = recent.fold<int>(0, (m, i) => max(m, allGames[i].numbers.length));
    return SizedBox(
      height: max(168.0, _cardHeight(tallest)),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (_, i) => _MiniGameCard(
          game: allGames[recent[i]],
          index: recent[i],
        ),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: recent.length,
      ),
    );
  }
}

class _MiniGameCard extends StatelessWidget {
  final Game game;

  /// Position in the full saved list (0-based).
  final int index;
  const _MiniGameCard({required this.game, required this.index});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final checked = game.matchesCount != null;
    final win = checked && game.matchesCount! >= 11;
    final matched = game.matches?.toSet() ?? const <int>{};

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => GameDetailScreen(game: game, gameIndex: index)),
      ),
      child: Container(
      width: 240,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Eyebrow(l10n.gameNumberEyebrow((index + 1).toString().padLeft(3, '0')), size: 9),
              if (checked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: win ? LotoTokens.green : s.textPrimary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.pointsUpper(game.matchesCount!),
                    style: LotoTokens.mono(
                      size: 10,
                      color: win ? Colors.white : s.pageBg,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final n in game.sortedNumbers)
                  Ball(
                    n: n,
                    variant: checked
                        ? (matched.contains(n) ? BallVariant.match : BallVariant.dim)
                        : BallVariant.defaultGreen,
                    size: BallSize.sm,
                  ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

// ─── 2×2 strategy grid ─────────────────────────────────────
class _StrategyGrid extends StatelessWidget {
  const _StrategyGrid();

  // The four generator strategies, named and styled as in the generator.
  static List<(GenerationStrategy, String)> _tiles(AppLocalizations l10n) => [
        (GenerationStrategy.balanced, l10n.homeTileBalancedSub),
        (GenerationStrategy.conservative, l10n.homeTileConservativeSub),
        (GenerationStrategy.aggressive, l10n.homeTileAggressiveSub),
        (GenerationStrategy.coverage, l10n.homeTileCoverageSub),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // Two tiles per row, each row as tall as its tallest tile (at least
      // 128 px), so large system text grows the tiles instead of overflowing.
      child: Builder(builder: (context) {
        final tiles = _tiles(l10n);
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _StrategyTile(strategy: tiles[i].$1, sub: tiles[i].$2)),
                    const SizedBox(width: 12),
                    Expanded(child: _StrategyTile(strategy: tiles[i + 1].$1, sub: tiles[i + 1].$2)),
                  ],
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _StrategyTile extends StatelessWidget {
  final GenerationStrategy strategy;
  final String sub;
  const _StrategyTile({required this.strategy, required this.sub});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final bg = strategy.background(s);
    final onLime = strategy.onLime;
    final fg = onLime ? LotoTokens.ink : s.textPrimary;
    return GestureDetector(
      onTap: () {
        HapticService.lightImpact();
        context.read<GameProvider>().setStrategy(strategy);
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const GeneratorScreen()),
        );
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 128),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: onLime ? LotoTokens.ink : s.textPrimary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(strategy.icon, size: 16, color: onLime ? LotoTokens.lime : bg),
            ),
            const Spacer(),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                strategy.label(AppLocalizations.of(context)),
                maxLines: 1,
                style: LotoTokens.sans(
                  size: 16,
                  weight: FontWeight.w800,
                  letterSpacing: -0.32,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: LotoTokens.sans(
                size: 11,
                color: fg.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
