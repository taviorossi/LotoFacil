import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../exceptions/game_exception.dart';
import '../l10n/app_localizations.dart';
import '../l10n/strategy_labels.dart';
import '../models/bet_odds.dart';
import '../models/generation_strategy.dart';
import '../providers/game_provider.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import 'reveal_screen.dart';
import 'wheel_screen.dart';

enum _Accent { lime, coral, ice, soft, paper }

class _StrategyOption {
  final GenerationStrategy strategy;
  final IconData icon;
  final _Accent accent;
  const _StrategyOption(this.strategy, this.icon, this.accent);

  /// Active background, per tokens.css: --lime stays bright in both themes;
  /// the surface tints flip to their dark variants.
  Color color(LotoSurface s) => switch (accent) {
        _Accent.lime => LotoTokens.lime,
        _Accent.coral => s.surfaceCoral,
        _Accent.ice => s.surfaceIce,
        _Accent.soft => s.softTint,
        _Accent.paper => s.surface,
      };

  String label(AppLocalizations l10n) => strategy.label(l10n);
  String sub(AppLocalizations l10n) => strategy.summary(l10n);
}

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  bool _showFilters = false;

  static const _options = [
    _StrategyOption(GenerationStrategy.balanced, Icons.auto_awesome, _Accent.lime),
    _StrategyOption(GenerationStrategy.conservative, Icons.local_fire_department, _Accent.coral),
    _StrategyOption(GenerationStrategy.aggressive, Icons.ac_unit, _Accent.ice),
    _StrategyOption(GenerationStrategy.coverage, Icons.gps_fixed, _Accent.paper),
  ];

  bool _busy = false;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 4)));
  }

  void _generate(BuildContext context, {int count = 1}) {
    if (_busy) return;
    final games = context.read<GameProvider>();
    final l10n = AppLocalizations.of(context);
    HapticService.mediumImpact();

    setState(() => _busy = true);
    try {
      final added = count == 1
          ? [games.generateGame()]
          : games.generateMultipleGames(count);
      if (added.length < count) {
        _showMessage(context, l10n.genPartialBatch(added.length, count));
      } else if (games.lastGenerationWasBestEffort) {
        _showMessage(context, l10n.genFiltersTooRestrictive);
      }
      // Pushed (not replaced) so "De novo" and the close button come back here.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RevealScreen(games: added)),
      );
    } on GameGenerationException catch (e) {
      _showMessage(
        context,
        e.code == GameGenerationError.tooSimilar
            ? l10n.genErrorTooSimilar
            : l10n.genErrorFilters,
      );
    } on ArgumentError catch (e) {
      debugPrint('Geração rejeitada pelos filtros: ${e.message}');
      _showMessage(context, l10n.genErrorFilters);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setQuantity(BuildContext context, GameProvider games, int n) {
    HapticService.lightImpact();
    if (!games.setQuantity(n)) {
      _showMessage(
        context,
        AppLocalizations.of(context).genQuantityBelowFixed(games.fixedNumbers.length, n),
      );
    }
  }

  void _toggleFixed(BuildContext context, GameProvider games, int n) {
    if (!games.toggleFixedNumber(n)) {
      _showMessage(context, AppLocalizations.of(context).genFixedLimit(games.quantity));
    }
  }

  void _toggleExcluded(BuildContext context, GameProvider games, int n) {
    if (!games.toggleExcludedNumber(n)) {
      _showMessage(context, AppLocalizations.of(context).genExcludedLimit(games.maxExcluded));
    }
  }

  @override
  Widget build(BuildContext context) {
    final games = context.watch<GameProvider>();
    final activeStrategy = games.strategy;
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);

    return Scaffold(
      backgroundColor: s.pageBg,
      appBar: _topBar(context, l10n.genEyebrow, l10n.genTitle),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Quantity chips
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Eyebrow(l10n.genHowManyNumbers),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
            child: Row(
              children: [
                for (final n in [15, 16, 17, 18, 19, 20]) ...[
                  if (n != 15) const SizedBox(width: 6),
                  Expanded(
                    child: _QuantityChip(
                      n: n,
                      selected: games.quantity == n,
                      onTap: () => _setQuantity(context, games, n),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Real cost and odds of the selected size (C(n,15) bets).
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: _CostAndOdds(numbers: games.quantity),
          ),

          // Strategy
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Eyebrow(l10n.genStrategyEyebrow),
          ),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (_, i) {
                final o = _options[i];
                final isActive = o.strategy == activeStrategy;
                return _StrategyCard(
                  option: o,
                  active: isActive,
                  onTap: () {
                    HapticService.lightImpact();
                    games.setStrategy(o.strategy);
                  },
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _options.length,
            ),
          ),
          const SizedBox(height: 16),

          // Filters toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _FiltersToggle(
              fixed: games.fixedNumbers.length,
              excluded: games.excludedNumbers.length,
              open: _showFilters,
              onTap: () => setState(() => _showFilters = !_showFilters),
            ),
          ),
          if (_showFilters) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _FilterGrid(
                title: l10n.genFixedTitle,
                titleColor: LotoTokens.green,
                subtitle: l10n.genFixedSubtitle,
                count: games.fixedNumbers.length,
                total: games.quantity,
                selected: games.fixedNumbers,
                disabled: games.excludedNumbers,
                onTap: (n) => _toggleFixed(context, games, n),
                selectedVariant: BallVariant.lime,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _FilterGrid(
                title: l10n.genExcludedTitle,
                titleColor: LotoTokens.coral,
                subtitle: l10n.genExcludedSubtitleMax(games.maxExcluded),
                count: games.excludedNumbers.length,
                total: games.maxExcluded,
                selected: games.excludedNumbers,
                disabled: games.fixedNumbers,
                onTap: (n) => _toggleExcluded(context, games, n),
                selectedVariant: BallVariant.hot,
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Big Girar! button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ChunkyButton(
              onTap: () => _generate(context),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text on the lime button stays ink in both themes (--ink-fixed).
                        Eyebrow(l10n.genSpinEyebrow(games.quantity, _strategyLabel(l10n, activeStrategy).toUpperCase()), size: 10, color: LotoTokens.ink),
                        const SizedBox(height: 4),
                        DisplayText(l10n.genSpin, size: 34, color: LotoTokens.ink),
                      ],
                    ),
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: LotoTokens.ink,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.play_arrow, color: LotoTokens.lime, size: 28),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final n in [5, 10, 15]) ...[
                  if (n != 5) const SizedBox(width: 10),
                  Expanded(child: _MultiPill(count: n, onTap: () => _generate(context, count: n))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _WheelEntry(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WheelScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _strategyLabel(AppLocalizations l10n, GenerationStrategy s) {
    return _options.firstWhere(
      (o) => o.strategy == s,
      orElse: () => _options.first,
    ).label(l10n);
  }

  PreferredSizeWidget _topBar(BuildContext context, String eyebrow, String title) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              LotoIconButton(
                icon: Icons.chevron_left,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Column(
                  children: [
                    Eyebrow(eyebrow, size: 10),
                    const SizedBox(height: 2),
                    Text(title, style: LotoTokens.sans(size: 17, weight: FontWeight.w700, letterSpacing: -0.34, color: LotoSurface.of(context).textPrimary)),
                  ],
                ),
              ),
              LotoIconButton(
                icon: Icons.info_outline,
                onTap: () => showLotoInfoSheet(
                  context,
                  title: AppLocalizations.of(context).genInfoTitle,
                  body: AppLocalizations.of(context).genInfoBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WheelEntry extends StatelessWidget {
  final VoidCallback onTap;
  const _WheelEntry({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.grid_view, size: 20, color: s.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.wheelEntryTitle,
                      style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary)),
                  const SizedBox(height: 2),
                  Text(l10n.wheelEntrySubtitle, style: LotoTokens.sans(size: 11, color: s.textMuted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: s.textPrimary),
          ],
        ),
      ),
    );
  }
}

class _CostAndOdds extends StatelessWidget {
  final int numbers;
  const _CostAndOdds({required this.numbers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final count = NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag());
    String oneIn(double x) => count.format(x < 100 ? double.parse(x.toStringAsFixed(1)) : x.round());
    final style = LotoTokens.sans(size: 11, color: s.textMuted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            l10n.genCost(formatBrl(BetOdds.cost(numbers)), BetOdds.bets(numbers)),
            style: LotoTokens.sans(size: 11, weight: FontWeight.w700, color: s.textPrimary),
          ),
        ),
        Flexible(
          child: Text(
            l10n.genOdds(oneIn(BetOdds.oneInAnyPrize(numbers)), oneIn(BetOdds.oneInFifteen(numbers))),
            textAlign: TextAlign.right,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _QuantityChip extends StatelessWidget {
  final int n;
  final bool selected;
  final VoidCallback onTap;
  const _QuantityChip({required this.n, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Selected = --ink background with --cream text; both flip in dark.
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? s.textPrimary : s.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          '$n',
          style: LotoTokens.mono(
            size: 22,
            color: selected ? s.pageBg : s.textPrimary,
            letterSpacing: -0.44,
          ),
        ),
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final _StrategyOption option;
  final bool active;
  final VoidCallback onTap;
  const _StrategyCard({required this.option, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final accent = option.color(s);
    final onLime = option.accent == _Accent.lime;
    // On the bright lime card text stays ink in both themes (--ink-fixed).
    final fg = onLime && active ? LotoTokens.ink : s.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, active ? -2 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? accent : s.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: s.cardBorder, width: 1.5),
          boxShadow: active
              ? [BoxShadow(color: s.textPrimary, offset: const Offset(0, 3), blurRadius: 0)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: onLime ? LotoTokens.ink : s.textPrimary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(option.icon, size: 18, color: onLime ? LotoTokens.lime : accent),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(option.label(l10n), style: LotoTokens.sans(size: 14, weight: FontWeight.w800, letterSpacing: -0.28, color: fg)),
                Text(option.sub(l10n), style: LotoTokens.sans(size: 10, color: fg.withValues(alpha: 0.7))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltersToggle extends StatelessWidget {
  final int fixed;
  final int excluded;
  final bool open;
  final VoidCallback onTap;
  const _FiltersToggle({required this.fixed, required this.excluded, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.tune, size: 18, color: s.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(AppLocalizations.of(context).genFiltersEyebrow, size: 9),
                  const SizedBox(height: 2),
                  Text(
                    AppLocalizations.of(context).genFiltersSummary(fixed, excluded),
                    style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary),
                  ),
                ],
              ),
            ),
            Icon(open ? Icons.expand_less : Icons.expand_more, size: 20, color: s.textPrimary),
          ],
        ),
      ),
    );
  }
}

class _FilterGrid extends StatelessWidget {
  final String title;
  final Color titleColor;
  final String subtitle;
  final int count;
  final int total;
  final Set<int> selected;
  final Set<int> disabled;
  final void Function(int) onTap;
  final BallVariant selectedVariant;

  const _FilterGrid({
    required this.title,
    required this.titleColor,
    required this.subtitle,
    required this.count,
    required this.total,
    required this.selected,
    required this.disabled,
    required this.onTap,
    required this.selectedVariant,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: LotoTokens.sans(size: 14, weight: FontWeight.w800, color: titleColor)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: LotoTokens.sans(size: 11, color: s.textMuted)),
                  ],
                ),
              ),
              Text('$count/$total', style: LotoTokens.mono(size: 14, color: s.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          NumGrid5x5(
            builder: (n) {
              final isSelected = selected.contains(n);
              final isDisabled = disabled.contains(n);
              return [
                Opacity(
                  opacity: isDisabled ? 0.4 : 1,
                  child: GestureDetector(
                    onTap: isDisabled ? null : () => onTap(n),
                    child: Ball(
                      n: n,
                      variant: isSelected
                          ? selectedVariant
                          : isDisabled
                              ? BallVariant.dim
                              : BallVariant.ghost,
                    ),
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}

class _MultiPill extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _MultiPill({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.casino_outlined, size: 16, color: s.textPrimary),
            const SizedBox(width: 6),
            Text(AppLocalizations.of(context).gameCount(count), style: LotoTokens.sans(size: 13, weight: FontWeight.w700, color: s.textPrimary)),
          ],
        ),
      ),
    );
  }
}
