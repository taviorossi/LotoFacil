import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import '../widgets/design/strategy_style.dart';
import 'reveal_screen.dart';
import 'wheel_screen.dart';
import '../widgets/design/loto_snack_bar.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  bool _showFilters = false;

  static const _strategies = [
    GenerationStrategy.balanced,
    GenerationStrategy.conservative,
    GenerationStrategy.aggressive,
    GenerationStrategy.coverage,
  ];

  bool _busy = false;

  /// The strategy row opens scrolled to the current strategy (e.g. the one
  /// picked on the home grid), which can be off-screen to the right.
  final _strategyScroll = ScrollController();
  final _strategyKeys = {for (final s in _strategies) s: GlobalKey()};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealStrategy());
  }

  @override
  void dispose() {
    _strategyScroll.dispose();
    super.dispose();
  }

  void _revealStrategy() {
    final card = _strategyKeys[context.read<GameProvider>().strategy]?.currentContext?.findRenderObject();
    if (card == null || !_strategyScroll.hasClients) return;
    // Only the horizontal row moves (ensureVisible would scroll the page too).
    final offset = RenderAbstractViewport.of(card).getOffsetToReveal(card, 0).offset;
    final position = _strategyScroll.position;
    // Keep the row's 20 px leading inset before the card.
    _strategyScroll.jumpTo((offset - 20).clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  /// Games made by "Girar!": a preset pill, the slider or the stepper.
  int _batch = 1;

  void _setBatch(int n) => setState(() => _batch = n.clamp(1, GameProvider.maxBatch));

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(LotoSnackBar(content: Text(message), duration: const Duration(seconds: 4)));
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
        padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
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
            // Not a lazy ListView: every card must be laid out for the row to
            // scroll to the current one on open.
            child: SingleChildScrollView(
              controller: _strategyScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final strategy in _strategies) ...[
                    if (strategy != _strategies.first) const SizedBox(width: 8),
                    _StrategyCard(
                      key: _strategyKeys[strategy],
                      strategy: strategy,
                      active: strategy == activeStrategy,
                      onTap: () {
                        HapticService.lightImpact();
                        games.setStrategy(strategy);
                      },
                    ),
                  ],
                ],
              ),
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

          // How many games "Girar!" makes: presets, or any amount up to the
          // batch limit on the slider / stepper below them.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Eyebrow(l10n.genHowManyGames(GameProvider.maxBatch)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final n in [1, 5, 10, 15]) ...[
                  if (n != 1) const SizedBox(width: 8),
                  Expanded(
                    child: _MultiPill(
                      count: n,
                      selected: _batch == n,
                      onTap: () {
                        HapticService.lightImpact();
                        _setBatch(n);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _CustomBatch(value: _batch, onChanged: _setBatch),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Text(
              l10n.genBatchTotal(formatBrl(BetOdds.cost(games.quantity) * _batch)),
              textAlign: TextAlign.right,
              style: LotoTokens.sans(size: 11, color: s.textMuted),
            ),
          ),
          const SizedBox(height: 16),

          // Big Girar! button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ChunkyButton(
              onTap: () => _generate(context, count: _batch),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text on the lime button stays ink in both themes (--ink-fixed).
                        Eyebrow(l10n.genSpinEyebrow(games.quantity, activeStrategy.label(l10n).toUpperCase()), size: 10, color: LotoTokens.ink),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            DisplayText(l10n.genSpin, size: 34, color: LotoTokens.ink),
                            if (_batch > 1) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: const BoxDecoration(
                                  color: LotoTokens.ink,
                                  borderRadius: BorderRadius.all(Radius.circular(999)),
                                ),
                                child: Text(
                                  l10n.gamesCountLabel(_batch),
                                  style: LotoTokens.mono(size: 11, color: LotoTokens.lime),
                                ),
                              ),
                            ],
                          ],
                        ),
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
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              // The bar has a fixed height: with large system text the titles
              // shrink to fit instead of overflowing it.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Eyebrow(eyebrow, size: 10),
                      const SizedBox(height: 2),
                      Text(title, style: LotoTokens.sans(size: 17, weight: FontWeight.w700, letterSpacing: -0.34, color: LotoSurface.of(context).textPrimary)),
                    ],
                  ),
                ),
              ),
              LotoIconButton(
                icon: Icons.info_outline,
                tooltip: AppLocalizations.of(context).a11yHowItWorks,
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
    final s = LotoSurface.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? s.selBg : s.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          '$n',
          style: LotoTokens.mono(
            size: 22,
            color: selected ? s.selFg : s.textPrimary,
            letterSpacing: -0.44,
          ),
        ),
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final GenerationStrategy strategy;
  final bool active;
  final VoidCallback onTap;
  const _StrategyCard({super.key, required this.strategy, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final accent = strategy.background(s);
    final onLime = strategy.onLime;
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
              child: Icon(strategy.icon, size: 18, color: onLime ? LotoTokens.lime : accent),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(strategy.label(l10n), style: LotoTokens.sans(size: 14, weight: FontWeight.w800, letterSpacing: -0.28, color: fg)),
                Text(strategy.summary(l10n), style: LotoTokens.sans(size: 10, color: fg.withValues(alpha: 0.7))),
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

/// Any batch size from 1 to [GameProvider.maxBatch]: a slider for quick
/// picks next to a − / + stepper whose middle field accepts typing. Both
/// always show [value]; changes go to [onChanged].
class _CustomBatch extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _CustomBatch({required this.value, required this.onChanged});

  @override
  State<_CustomBatch> createState() => _CustomBatchState();
}

class _CustomBatchState extends State<_CustomBatch> {
  static const int _min = 1;
  static const int _max = GameProvider.maxBatch;

  late final TextEditingController _controller = TextEditingController(text: '${widget.value}');
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Leaving the field with it empty (or 0) shows the value in use again.
    _focus.addListener(() {
      if (!_focus.hasFocus) _syncText();
    });
  }

  @override
  void didUpdateWidget(_CustomBatch old) {
    super.didUpdateWidget(old);
    // A preset pill or the slider changed it: show it in the field, unless
    // the field already means this value (e.g. "0" being typed means 1).
    final typed = int.tryParse(_controller.text)?.clamp(_min, _max);
    if (typed != widget.value) _syncText();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _syncText() {
    final text = '${widget.value}';
    if (_controller.text != text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  /// From the slider or the buttons (the field follows in didUpdateWidget).
  void _set(int value) {
    final clamped = value.clamp(_min, _max);
    if (clamped == widget.value) return;
    HapticService.selectionClick();
    widget.onChanged(clamped);
  }

  /// From typing: an empty field keeps the last value until focus leaves;
  /// anything above the limit snaps to it right away.
  void _onTyped(String text) {
    final parsed = int.tryParse(text);
    if (parsed == null) return;
    widget.onChanged(parsed.clamp(_min, _max));
    if (parsed > _max) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncText();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final l10n = AppLocalizations.of(context);
    final count = widget.value;

    return Row(
      children: [
        Expanded(
          flex: 65,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: s.textPrimary,
              inactiveTrackColor: s.softTint,
              thumbColor: LotoTokens.lime,
              overlayColor: LotoTokens.lime.withValues(alpha: 0.25),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11, elevation: 2),
              tickMarkShape: SliderTickMarkShape.noTickMark,
              // Track starts at the page margin, aligned with the pills above.
              padding: const EdgeInsets.symmetric(horizontal: 11),
            ),
            child: Semantics(
              label: l10n.genGamesAmount,
              child: Slider(
                value: count.toDouble(),
                min: _min.toDouble(),
                max: _max.toDouble(),
                divisions: _max - _min,
                semanticFormatterCallback: (v) => l10n.gameCount(v.round()),
                onChanged: (v) {
                  _focus.unfocus();
                  _set(v.round());
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 35,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: s.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: s.cardBorder, width: 1.5),
            ),
            child: Row(
              children: [
                _StepButton(
                  icon: Icons.remove,
                  tooltip: l10n.genDecrease,
                  onTap: count > _min ? () => _set(count - 1) : null,
                ),
                Expanded(
                  child: Semantics(
                    label: l10n.genGamesAmount,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      style: LotoTokens.mono(size: 16, color: s.textPrimary),
                      cursorColor: s.textPrimary,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: _onTyped,
                      onSubmitted: (_) => _syncText(),
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  tooltip: l10n.genIncrease,
                  onTap: count < _max ? () => _set(count + 1) : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;

  /// Null disables the button (at the limit).
  final VoidCallback? onTap;
  const _StepButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      color: s.textPrimary,
      disabledColor: s.textMuted.withValues(alpha: 0.4),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
    );
  }
}

/// Preset amount of games, selected like the number chips.
class _MultiPill extends StatelessWidget {
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _MultiPill({required this.count, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final fg = selected ? s.selFg : s.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? s.selBg : s.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: s.cardBorder, width: 1.5),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppLocalizations.of(context).gameCount(count),
            maxLines: 1,
            style: LotoTokens.sans(size: 13, weight: FontWeight.w700, color: fg),
          ),
        ),
      ),
    );
  }
}
