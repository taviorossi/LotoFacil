import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/game_provider.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';
import '../services/wheel_generator.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import 'main_navigation_screen.dart';
import '../widgets/design/loto_snack_bar.dart';

/// Guaranteed wheel ("desdobramento"): pick 16–20 numbers and a guarantee;
/// shows the games needed, their cost, the exact condition of the guarantee
/// and how likely that condition is.
class WheelScreen extends StatefulWidget {
  const WheelScreen({super.key});

  @override
  State<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends State<WheelScreen> {
  final Set<int> _numbers = {};
  int? _guarantee;
  Wheel? _wheel;
  bool _building = false;

  /// Bumped on every change so a slow build for an old selection is ignored.
  int _request = 0;

  bool get _validCount =>
      _numbers.length >= WheelGenerator.minNumbers && _numbers.length <= WheelGenerator.maxNumbers;

  void _toggle(int n) {
    HapticService.selectionClick();
    setState(() {
      if (!_numbers.remove(n) && _numbers.length < WheelGenerator.maxNumbers) {
        _numbers.add(n);
      }
      _wheel = null;
      if (!_validCount) {
        _guarantee = null;
        return;
      }
      // A new count changes the options and their cost; default to the
      // strongest guarantee short of the (much larger) full wheel.
      final options = WheelGenerator.guaranteesFor(_numbers.length);
      _guarantee = options.length > 1 ? options[options.length - 2] : options.first;
    });
    _rebuild();
  }

  void _selectGuarantee(int t) {
    HapticService.selectionClick();
    setState(() {
      _guarantee = t;
      _wheel = null;
    });
    _rebuild();
  }

  Future<void> _rebuild() async {
    final guarantee = _guarantee;
    if (!_validCount || guarantee == null) return;
    final request = ++_request;
    setState(() => _building = true);
    final wheel = await context.read<GameProvider>().buildWheel(_numbers.toList(), guarantee);
    if (!mounted || request != _request) return;
    setState(() {
      _wheel = wheel;
      _building = false;
    });
  }

  void _save() {
    final wheel = _wheel;
    if (wheel == null || wheel.games.length > GameProvider.maxWheelGames) return;
    HapticService.mediumImpact();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = context.read<GameProvider>().saveWheel(wheel);
    messenger.showSnackBar(LotoSnackBar(
      content: Text(added == 0 ? l10n.ticketNothingNew : l10n.ticketSaved(added)),
    ));
    MainNavigationScreen.showTab(context, MainNavigationScreen.gamesTab);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final count = _numbers.length;
    return Scaffold(
      backgroundColor: s.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            LotoTopBar(
              eyebrow: l10n.wheelEyebrow,
              title: l10n.wheelTitle,
              left: LotoIconButton(
                icon: Icons.chevron_left,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              right: LotoIconButton(
                icon: Icons.info_outline,
                tooltip: l10n.a11yHowItWorks,
                onTap: () => showLotoInfoSheet(context, title: l10n.wheelTitle, body: l10n.wheelInfoBody),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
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
                            Expanded(child: Eyebrow(l10n.wheelPickNumbers, size: 10)),
                            Text(
                              '$count/${WheelGenerator.minNumbers}–${WheelGenerator.maxNumbers}',
                              style: LotoTokens.mono(
                                size: 13,
                                color: _validCount ? LotoTokens.green : s.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        NumGrid5x5(
                          builder: (n) => [
                            GestureDetector(
                              onTap: () => _toggle(n),
                              child: Ball(
                                n: n,
                                variant: _numbers.contains(n) ? BallVariant.lime : BallVariant.ghost,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_validCount) ...[
                    Eyebrow(l10n.wheelGuaranteeEyebrow, size: 10),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in WheelGenerator.guaranteesFor(count))
                          ChoiceChip(
                            label: Text(l10n.wheelPoints(t)),
                            selected: _guarantee == t,
                            onSelected: (_) => _selectGuarantee(t),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ResultCard(wheel: _wheel, building: _building),
                  ] else
                    Text(l10n.wheelPickHint, style: LotoTokens.sans(size: 13, color: s.textMuted)),
                ],
              ),
            ),
            if (_wheel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Opacity(
                  opacity: _wheel!.games.length <= GameProvider.maxWheelGames ? 1 : 0.5,
                  child: ChunkyButton(
                    onTap: _wheel!.games.length <= GameProvider.maxWheelGames ? _save : null,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.ticketSave(_wheel!.games.length),
                          maxLines: 1,
                          style: LotoTokens.sans(size: 17, weight: FontWeight.w800, color: LotoTokens.ink),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Wheel? wheel;
  final bool building;
  const _ResultCard({required this.wheel, required this.building});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final w = wheel;
    final decimal = NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: w == null || building
          ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DisplayText(l10n.wheelGames(w.games.length), size: 28),
                const SizedBox(height: 4),
                Text(formatBrl(w.cost), style: LotoTokens.mono(size: 18, color: s.textPrimary)),
                const SizedBox(height: 14),
                Text(
                  l10n.wheelCondition(w.numbers.length, w.guarantee),
                  style: LotoTokens.sans(size: 14, weight: FontWeight.w600, color: s.textPrimary, height: 1.4),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.wheelConditionOdds(decimal.format(w.oneInCondition.round())),
                  style: LotoTokens.sans(size: 13, color: s.textMuted, height: 1.4),
                ),
                if (w.games.length > GameProvider.maxWheelGames) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.wheelTooBig(GameProvider.maxWheelGames),
                    style: LotoTokens.sans(size: 13, weight: FontWeight.w700, color: LotoTokens.coral),
                  ),
                ],
              ],
            ),
    );
  }
}
