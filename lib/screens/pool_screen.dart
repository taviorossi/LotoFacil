import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../models/pool.dart';
import '../providers/game_provider.dart';
import '../providers/statistics_provider.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';

/// Bolão calculator: pick saved games and the number of participants to
/// see each person's share of the cost (and of prizes already won), then
/// share a summary with the group.
class PoolScreen extends StatefulWidget {
  const PoolScreen({super.key});

  @override
  State<PoolScreen> createState() => _PoolScreenState();
}

class _PoolScreenState extends State<PoolScreen> {
  static const _minParticipants = 2;
  static const _maxParticipants = 100;

  int _participants = _minParticipants;

  /// Selected games, by identity (games have no id).
  final Set<Game> _selected = Set.identity();

  void _setParticipants(int value) {
    HapticService.selectionClick();
    setState(() => _participants = value.clamp(_minParticipants, _maxParticipants));
  }

  void _share(AppLocalizations l10n, Pool pool, List<Game> all) {
    HapticService.lightImpact();
    final lines = [
      l10n.poolShareHeader(pool.games.length, _participants),
      '',
      for (final g in pool.games) '#${(all.indexOf(g) + 1).toString().padLeft(3, '0')}  ${g.formattedNumbers}',
      '',
      l10n.poolShareTotal(formatBrl(pool.totalCost)),
      l10n.poolSharePerPerson(formatBrl(pool.costPerPerson)),
    ];
    Share.share(lines.join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final all = context.watch<GameProvider>().generatedGames;
    final stats = context.watch<StatisticsProvider>();
    final pool = Pool(games: [for (final g in all) if (_selected.contains(g)) g], participants: _participants);
    final allSelected = all.isNotEmpty && pool.games.length == all.length;
    final prize = pool.totalPrize(stats.resultForContest);

    return Scaffold(
      backgroundColor: s.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            LotoTopBar(
              eyebrow: l10n.poolEyebrow,
              title: l10n.poolTitle,
              left: LotoIconButton(
                icon: Icons.chevron_left,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  LotoCard(
                    child: Row(
                      children: [
                        Expanded(child: Eyebrow(l10n.poolParticipants, size: 10)),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          tooltip: l10n.a11yRemoveParticipant,
                          color: s.textPrimary,
                          onPressed: _participants > _minParticipants
                              ? () => _setParticipants(_participants - 1)
                              : null,
                        ),
                        Text('$_participants', style: LotoTokens.mono(size: 22, color: s.textPrimary)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: l10n.a11yAddParticipant,
                          color: s.textPrimary,
                          onPressed: _participants < _maxParticipants
                              ? () => _setParticipants(_participants + 1)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LotoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(l10n.poolPerPerson, size: 10),
                        const SizedBox(height: 4),
                        DisplayText(formatBrl(pool.costPerPerson), size: 30),
                        const SizedBox(height: 6),
                        Text(
                          l10n.poolTotalLine(pool.games.length, formatBrl(pool.totalCost)),
                          style: LotoTokens.sans(size: 13, color: s.textMuted),
                        ),
                        if (prize > 0) ...[
                          const SizedBox(height: 10),
                          Text(
                            l10n.poolPrizeLine(formatBrl(prize), formatBrl(pool.prizePerPerson(stats.resultForContest))),
                            style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: LotoTokens.green),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: Eyebrow(l10n.poolGamesEyebrow, size: 10)),
                      TextButton(
                        onPressed: all.isEmpty
                            ? null
                            : () => setState(() {
                                  _selected.clear();
                                  if (!allSelected) _selected.addAll(all);
                                }),
                        child: Text(allSelected ? l10n.poolSelectNone : l10n.poolSelectAll),
                      ),
                    ],
                  ),
                  if (all.isEmpty)
                    Text(l10n.poolNoGames, style: LotoTokens.sans(size: 13, color: s.textMuted)),
                  for (var i = all.length - 1; i >= 0; i--)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _selected.contains(all[i]),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(all[i]);
                        } else {
                          _selected.remove(all[i]);
                        }
                      }),
                      title: Text(
                        '#${(i + 1).toString().padLeft(3, '0')} · ${l10n.revealNumbersCount(all[i].numbers.length)}',
                        style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary),
                      ),
                      subtitle: Text(
                        all[i].formattedNumbers,
                        style: LotoTokens.mono(size: 11, weight: FontWeight.w400, color: s.textMuted),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Opacity(
                opacity: pool.games.isEmpty ? 0.5 : 1,
                child: ChunkyButton(
                  onTap: pool.games.isEmpty ? null : () => _share(l10n, pool, all),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  // One line: shrinks on narrow screens / large system text.
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.share_outlined, color: LotoTokens.ink),
                          const SizedBox(width: 10),
                          Text(
                            l10n.poolShare,
                            maxLines: 1,
                            style: LotoTokens.sans(size: 17, weight: FontWeight.w800, color: LotoTokens.ink),
                          ),
                        ],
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
