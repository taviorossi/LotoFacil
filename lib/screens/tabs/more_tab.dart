import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/strategy_labels.dart';
import '../../models/generation_strategy.dart';
import '../../providers/game_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/haptic_service.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/design/loto_widgets.dart';
import '../contest_selector_screen.dart';
import '../correlation_analysis_screen.dart';
import '../export_import_screen.dart';
import '../ticket_import_screen.dart';
import '../ml_performance_screen.dart';
import '../pattern_predictions_screen.dart';
import '../settings_screen.dart';
import '../strategy_comparison_screen.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Consumer<GameProvider>(
      builder: (context, games, _) {
        final saved = games.generatedGames;
        final wins = saved.where((g) => (g.matchesCount ?? 0) >= 11).length;
        final best =
            saved.where((g) => g.matchesCount != null).map((g) => g.matchesCount!).fold<int>(0, (a, b) => b > a ? b : a);

        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 140),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Eyebrow('LOTOGENIUS'),
                  const SizedBox(height: 2),
                  Text(l.more, style: LotoTokens.sans(size: 22, weight: FontWeight.w800, letterSpacing: -0.44, color: LotoSurface.of(context).textPrimary)),
                ],
              ),
            ),

            // Profile card — generic greeting, no avatar/level.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Builder(builder: (ctx) {
                final s = LotoSurface.of(ctx);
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
                          DisplayText(l.moreHello, size: 26, color: LotoTokens.cream),
                          const SizedBox(height: 4),
                          Eyebrow(
                            saved.isEmpty ? l.moreStartFirstGame : l.moreStatsLine(saved.length, wins),
                            color: LotoTokens.lime,
                            opacity: 1,
                            size: 10,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.casino_outlined, size: 36, color: LotoTokens.lime),
                  ],
                ),
                );
              }),
            ),

            // Stats pills
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(child: _Pill(icon: Icons.emoji_events, value: '$wins', label: l.morePillWins)),
                  const SizedBox(width: 8),
                  Expanded(child: _Pill(icon: Icons.casino_outlined, value: '${saved.length}', label: l.morePillGames)),
                  const SizedBox(width: 8),
                  Expanded(child: _Pill(icon: Icons.star_border, value: best > 0 ? '$best' : '—', label: l.morePillBest)),
                ],
              ),
            ),

            _SettingsGroup(
              title: l.morePreferences,
              rows: [
                _SettingsRow(
                  icon: Icons.public,
                  label: l.language,
                  trailing: _ValueTrail(
                    value: _languageLabel(context, context.watch<LocaleProvider>().locale.languageCode),
                  ),
                  onTap: () => _showLanguagePicker(context),
                ),
                _SettingsRow(
                  icon: Icons.brightness_6_outlined,
                  label: l.theme,
                  trailing: _ValueTrail(
                    value: _themeLabel(context, context.watch<ThemeProvider>().mode),
                  ),
                  onTap: () => _showThemePicker(context),
                ),
                _SettingsRow(
                  icon: Icons.notifications_none,
                  label: l.notifications,
                  trailing: Consumer<NotificationProvider>(
                    builder: (_, n, __) => LimeSwitch(
                      value: n.enabled,
                      onChanged: (v) {
                        HapticService.lightImpact();
                        applyNotificationToggle(context, n.setEnabled(v));
                      },
                    ),
                  ),
                ),
                _SettingsRow(
                  icon: Icons.vibration,
                  label: l.moreVibration,
                  trailing: ValueListenableBuilder<bool>(
                    valueListenable: HapticService.enabledListenable,
                    builder: (_, enabled, __) => LimeSwitch(
                      value: enabled,
                      onChanged: HapticService.setEnabled,
                    ),
                  ),
                ),
              ],
            ),

            _SettingsGroup(
              title: l.moreGameSection,
              rows: [
                _SettingsRow(
                  icon: Icons.casino_outlined,
                  label: l.moreDefaultStrategy,
                  trailing: _ValueTrail(value: games.strategy.label(l)),
                  onTap: () => _showStrategyPicker(context),
                ),
                _SettingsRow(
                  icon: Icons.tune,
                  label: l.moreDefaultFilters,
                  trailing: _ValueTrail(value: l.moreActiveCount(_activeFilterCount(games))),
                  onTap: () => _showFiltersSheet(context),
                ),
                _SettingsRow(
                  icon: Icons.auto_awesome,
                  label: l.moreSmartBalance,
                  trailing: LimeSwitch(
                    value: games.smartBalance,
                    onChanged: (v) {
                      HapticService.lightImpact();
                      games.toggleSmartBalance(v);
                    },
                  ),
                ),
              ],
            ),

            _SettingsGroup(
              title: l.moreAnalysisSection,
              rows: [
                _SettingsRow(
                  icon: Icons.bolt_outlined,
                  label: l.mlPerformance,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MLPerformanceScreen())),
                ),
                _SettingsRow(
                  icon: Icons.compare_arrows,
                  label: l.strategyComparison,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StrategyComparisonScreen())),
                ),
                _SettingsRow(
                  icon: Icons.scatter_plot,
                  label: l.correlationAnalysis,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CorrelationAnalysisScreen())),
                ),
                _SettingsRow(
                  icon: Icons.gps_fixed,
                  label: l.morePatternPredictions,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PatternPredictionsScreen())),
                ),
              ],
            ),

            _SettingsGroup(
              title: l.moreDataSection,
              rows: [
                _SettingsRow(
                  icon: Icons.download,
                  label: l.moreExportImport,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExportImportScreen())),
                ),
                _SettingsRow(
                  icon: Icons.list,
                  label: l.moreSelectContest,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContestSelectorScreen())),
                ),
                _SettingsRow(
                  icon: Icons.receipt_long,
                  label: l.moreScanTicket,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketImportScreen())),
                ),
                _SettingsRow(
                  icon: Icons.refresh,
                  label: l.moreSyncResults,
                  trailing: const _ChevronTrail(),
                  onTap: () => _syncResults(context),
                ),
                _SettingsRow(
                  icon: Icons.settings,
                  label: l.settings,
                  trailing: const _ChevronTrail(),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                ),
                _SettingsRow(
                  icon: Icons.close,
                  label: l.moreDeleteAll,
                  danger: true,
                  trailing: const _ChevronTrail(),
                  onTap: () => _confirmDeleteAll(context),
                ),
              ],
            ),

            _SettingsGroup(
              title: l.about,
              rows: [
                _SettingsRow(
                  icon: Icons.info_outline,
                  label: l.moreAboutApp,
                  trailing: const _ChevronTrail(),
                  onTap: () => _showAboutDialog(context),
                ),
                _SettingsRow(
                  icon: Icons.ios_share,
                  label: l.share,
                  trailing: const _ChevronTrail(),
                  onTap: () => Share.share(l.shareAppMessage),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static Future<void> _syncResults(BuildContext context) async {
    HapticService.lightImpact();
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final stats = context.read<StatisticsProvider>();
    messenger.showSnackBar(SnackBar(content: Text(l.statsLoading)));
    await stats.loadStatistics();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(stats.hasData
            ? l.moreSyncDone(stats.latestResult?.number ?? 0)
            : l.statsNoData),
      ));
  }

  static Future<void> _confirmDeleteAll(BuildContext context) async {
    HapticService.mediumImpact();
    final l = AppLocalizations.of(context);
    final games = context.read<GameProvider>();
    if (games.generatedGames.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.gamesDeleteAllTitle),
        content: Text(l.gamesDeleteAllMessage(games.generatedGames.length)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: LotoTokens.coral),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) games.clearGames();
  }

  static Future<void> _showAboutDialog(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'LotoGenius',
      applicationVersion: '${l.aboutVersion} ${info.version}+${info.buildNumber}',
      applicationLegalese: '© 2026 LotoGenius',
      children: [
        const SizedBox(height: 16),
        Text(
          l.aboutDisclaimerTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(l.aboutDisclaimerBody),
      ],
    );
  }

  static String _languageLabel(BuildContext context, String code) {
    final l = AppLocalizations.of(context);
    switch (code) {
      case 'pt':
        return l.portuguese;
      case 'en':
        return l.english;
      case 'es':
        return l.spanish;
      default:
        return code;
    }
  }

  static int _activeFilterCount(GameProvider g) {
    var c = 0;
    c += g.fixedNumbers.length;
    c += g.excludedNumbers.length;
    if (g.allowLowNumbers == false) c++;
    if (g.allowHighNumbers == false) c++;
    if (g.allowDecade1 == false) c++;
    if (g.allowDecade2 == false) c++;
    if (g.allowDecade3 == false) c++;
    if (g.maxGap != null) c++;
    return c;
  }

  void _showStrategyPicker(BuildContext context) {
    HapticService.lightImpact();
    final provider = context.read<GameProvider>();
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Eyebrow(l.strategyEyebrow)),
                const SizedBox(height: 12),
                for (final st in GenerationStrategy.values)
                  ListTile(
                    title: Text(
                      st.label(l),
                      style: LotoTokens.sans(
                        size: 16,
                        weight: FontWeight.w700,
                        color: LotoSurface.of(sheetCtx).textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      st.summary(l),
                      style: LotoTokens.sans(size: 12, color: LotoSurface.of(sheetCtx).textMuted),
                    ),
                    trailing: provider.strategy == st
                        ? const Icon(Icons.check, color: LotoTokens.green)
                        : null,
                    onTap: () {
                      provider.setStrategy(st);
                      Navigator.pop(sheetCtx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFiltersSheet(BuildContext context) {
    HapticService.lightImpact();
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SafeArea(
          child: Consumer<GameProvider>(
            builder: (_, g, __) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Eyebrow(l.filtersEyebrow)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      l.moreFiltersSummary(g.fixedNumbers.length, g.excludedNumbers.length),
                      style: LotoTokens.sans(size: 12, color: LotoSurface.of(sheetCtx).textMuted),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      l.moreConfigureIndividualNumbers,
                      style: LotoTokens.sans(size: 11, color: LotoSurface.of(sheetCtx).textMuted),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FilterToggle(
                    label: l.filterExcludeLow,
                    value: g.allowLowNumbers == false,
                    onChanged: (v) => g.setAllowLowNumbers(v ? false : null),
                  ),
                  _FilterToggle(
                    label: l.filterExcludeHigh,
                    value: g.allowHighNumbers == false,
                    onChanged: (v) => g.setAllowHighNumbers(v ? false : null),
                  ),
                  _FilterToggle(
                    label: l.filterExcludeDecade1,
                    value: g.allowDecade1 == false,
                    onChanged: (v) => g.setAllowDecade1(v ? false : null),
                  ),
                  _FilterToggle(
                    label: l.filterExcludeDecade2,
                    value: g.allowDecade2 == false,
                    onChanged: (v) => g.setAllowDecade2(v ? false : null),
                  ),
                  _FilterToggle(
                    label: l.filterExcludeDecade3,
                    value: g.allowDecade3 == false,
                    onChanged: (v) => g.setAllowDecade3(v ? false : null),
                  ),
                  if (g.maxGap != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.filterMaxGap(g.maxGap!),
                          style: LotoTokens.sans(size: 14, weight: FontWeight.w600, color: LotoSurface.of(context).textPrimary)),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => g.setMaxGap(null),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      g.clearFilters();
                      Navigator.pop(sheetCtx);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(l.clearAllFilters),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _themeLabel(BuildContext context, ThemeMode mode) {
    final l = AppLocalizations.of(context);
    switch (mode) {
      case ThemeMode.light:
        return l.lightMode;
      case ThemeMode.dark:
        return l.darkMode;
      case ThemeMode.system:
        return l.systemMode;
    }
  }

  void _showThemePicker(BuildContext context) {
    HapticService.lightImpact();
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        final current = sheetCtx.read<ThemeProvider>().mode;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Eyebrow(l.theme.toUpperCase())),
                const SizedBox(height: 12),
                for (final mode in ThemeMode.values)
                  ListTile(
                    leading: Icon(_themeIcon(mode)),
                    title: Text(
                      _themeLabel(context, mode),
                      style: LotoTokens.sans(size: 16, weight: FontWeight.w700, color: LotoSurface.of(context).textPrimary),
                    ),
                    trailing: current == mode
                        ? const Icon(Icons.check, color: LotoTokens.green)
                        : null,
                    onTap: () {
                      sheetCtx.read<ThemeProvider>().setMode(mode);
                      Navigator.pop(sheetCtx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }

  void _showLanguagePicker(BuildContext context) {
    HapticService.lightImpact();
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Eyebrow(l.languageEyebrow)),
                const SizedBox(height: 12),
                for (final code in const ['pt', 'en', 'es'])
                  ListTile(
                    title: Text(_languageLabel(context, code), style: LotoTokens.sans(size: 16, weight: FontWeight.w700, color: LotoSurface.of(context).textPrimary)),
                    trailing: context.read<LocaleProvider>().locale.languageCode == code
                        ? const Icon(Icons.check, color: LotoTokens.green)
                        : null,
                    onTap: () {
                      context.read<LocaleProvider>().setLocaleFromCode(code);
                      Navigator.pop(sheetCtx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Pill({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: s.textPrimary),
          const SizedBox(height: 4),
          Text(value, style: LotoTokens.mono(size: 18, color: s.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: LotoTokens.sans(size: 10, color: s.textMuted)),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<_SettingsRow> rows;
  const _SettingsGroup({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
            child: Eyebrow(title),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(LotoTokens.rMd),
            child: Container(
              decoration: BoxDecoration(
                color: s.surface,
                borderRadius: BorderRadius.circular(LotoTokens.rMd),
                border: Border.all(color: s.cardBorder, width: 1.5),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < rows.length; i++) ...[
                    if (i > 0) Container(height: 1, color: s.hairline),
                    rows[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  /// Destructive action: coral icon and label (design: "Apagar tudo").
  final bool danger;
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: danger ? s.surfaceCoral : s.softTint,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 16, color: danger ? LotoTokens.coral : s.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: LotoTokens.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: danger ? LotoTokens.coral : s.textPrimary,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _ValueTrail extends StatelessWidget {
  final String value;
  const _ValueTrail({required this.value});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: LotoTokens.sans(size: 13, color: s.textMuted)),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, size: 16, color: s.textMuted),
      ],
    );
  }
}

class _ChevronTrail extends StatelessWidget {
  const _ChevronTrail();
  @override
  Widget build(BuildContext context) =>
      Icon(Icons.chevron_right, size: 16, color: LotoSurface.of(context).textMuted);
}

class _FilterToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _FilterToggle({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: LotoTokens.sans(size: 14, weight: FontWeight.w600, color: LotoSurface.of(context).textPrimary)),
          ),
          LimeSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

