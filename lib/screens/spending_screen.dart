import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/spending.dart';
import '../providers/game_provider.dart';
import '../providers/spending_provider.dart';
import '../providers/statistics_provider.dart';
import '../services/haptic_service.dart';
import '../services/money_format.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';

/// Spending control: what was bet and won per month (games marked as
/// played, receipts included) against an optional monthly limit.
class SpendingScreen extends StatelessWidget {
  const SpendingScreen({super.key});

  Future<void> _editLimit(BuildContext context, double? current) async {
    HapticService.lightImpact();
    final spending = context.read<SpendingProvider>();
    final value = await showDialog<double?>(
      context: context,
      builder: (_) => _LimitDialog(current: current),
    );
    if (value != null) await spending.setMonthlyLimit(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final games = context.watch<GameProvider>().generatedGames;
    final stats = context.watch<StatisticsProvider>();
    final limit = context.watch<SpendingProvider>().monthlyLimit;
    final months = Spending.byMonth(games, stats.resultForContest);
    final now = DateTime.now();
    final current = months.where((m) => m.month == DateTime(now.year, now.month)).firstOrNull;
    final staked = current?.staked ?? 0;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final monthName = DateFormat.yMMMM(locale);

    return Scaffold(
      backgroundColor: s.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            LotoTopBar(
              eyebrow: l10n.spendingEyebrow,
              title: l10n.spendingTitle,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(monthName.format(now).toUpperCase(), size: 10),
                        const SizedBox(height: 4),
                        DisplayText(formatBrl(staked), size: 32),
                        Text(l10n.spendingStakedThisMonth, style: LotoTokens.sans(size: 12, color: s.textMuted)),
                        const SizedBox(height: 14),
                        if (limit != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (staked / limit).clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: s.softTint,
                              color: staked > limit ? LotoTokens.coral : LotoTokens.green,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            staked > limit
                                ? l10n.spendingOverLimitShort(formatBrl(staked - limit))
                                : l10n.spendingLeft(formatBrl(limit - staked), formatBrl(limit)),
                            style: LotoTokens.sans(
                              size: 12,
                              weight: FontWeight.w700,
                              color: staked > limit ? LotoTokens.coral : s.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        TextButton.icon(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => _editLimit(context, limit),
                          icon: const Icon(Icons.tune, size: 16),
                          label: Text(limit == null ? l10n.spendingSetLimit : l10n.spendingEditLimit),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (months.isEmpty)
                    Text(l10n.spendingEmpty, style: LotoTokens.sans(size: 13, color: s.textMuted, height: 1.45))
                  else ...[
                    Eyebrow(l10n.spendingHistoryEyebrow, size: 10),
                    const SizedBox(height: 10),
                    for (final m in months) ...[
                      _MonthRow(label: monthName.format(m.month), month: m),
                      const SizedBox(height: 8),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Text(l10n.spendingResponsible, style: LotoTokens.sans(size: 11, color: s.textMuted, height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  final String label;
  final MonthSpending month;
  const _MonthRow({required this.label, required this.month});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = LotoSurface.of(context);
    final positive = month.balance >= 0;
    return LotoCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: s.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  l10n.spendingMonthLine(month.games, formatBrl(month.staked), formatBrl(month.won)),
                  style: LotoTokens.sans(size: 11, color: s.textMuted),
                ),
              ],
            ),
          ),
          Text(
            '${positive ? '+' : '−'}${formatBrl(month.balance.abs())}',
            style: LotoTokens.mono(size: 14, color: positive ? LotoTokens.green : LotoTokens.coral),
          ),
        ],
      ),
    );
  }
}

/// Monthly limit editor. Owns its controller so it is disposed only when the
/// dialog leaves the tree: disposing it right after showDialog returns broke
/// the closing animation, which still rebuilds the field.
class _LimitDialog extends StatefulWidget {
  final double? current;
  const _LimitDialog({required this.current});

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.current == null ? '' : widget.current!.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.spendingLimitTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(prefixText: 'R\$ ', hintText: l10n.spendingLimitHint),
      ),
      actions: [
        if (widget.current != null)
          TextButton(onPressed: () => Navigator.of(context).pop(0.0), child: Text(l10n.spendingLimitRemove)),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(double.tryParse(_controller.text) ?? 0),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
