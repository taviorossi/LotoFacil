import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/notification_service.dart';
import '../theme/design_tokens.dart';
import 'tabs/home_tab.dart';
import 'tabs/games_tab.dart';
import 'tabs/statistics_tab.dart';
import 'tabs/more_tab.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  static const int homeTab = 0;
  static const int gamesTab = 1;
  static const int statisticsTab = 2;
  static const int moreTab = 3;

  /// Selected tab. Pushed routes (e.g. the reveal screen) set this to switch
  /// tabs after popping back to the shell.
  static final ValueNotifier<int> currentTab = ValueNotifier<int>(homeTab);

  /// Pops every route above the shell and shows [tab].
  static void showTab(BuildContext context, int tab) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    currentTab.value = tab;
  }

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int get _currentIndex => MainNavigationScreen.currentTab.value;
  bool _offline = false;
  StreamSubscription<ConnectivityResult>? _connSub;
  StreamSubscription<String>? _notificationSub;

  final _tabs = const [HomeTab(), GamesTab(), StatisticsTab(), MoreTab()];

  static const _icons = [
    Icons.home_outlined,
    Icons.casino_outlined,
    Icons.bar_chart,
    Icons.settings_outlined,
  ];

  List<_DockItem> _items(AppLocalizations l10n) => [
        _DockItem(l10n.navHome, _icons[0]),
        _DockItem(l10n.navGames, _icons[1]),
        _DockItem(l10n.navAnalysis, _icons[2]),
        _DockItem(l10n.navMore, _icons[3]),
      ];

  @override
  void initState() {
    super.initState();
    MainNavigationScreen.currentTab.addListener(_onTabChanged);
    final connectivity = Connectivity();
    connectivity.checkConnectivity().then(_applyConnectivity).catchError((_) {});
    _connSub = connectivity.onConnectivityChanged.listen(_applyConnectivity);

    final notifications = NotificationService();
    _notificationSub = notifications.taps.listen(_openFromNotification);
    notifications.launchPayload().then((p) {
      if (p != null) _openFromNotification(p);
    });
  }

  /// Prize/new-result notifications open the games list; reminders open Home.
  void _openFromNotification(String payload) {
    if (!mounted) return;
    MainNavigationScreen.showTab(
      context,
      payload == NotificationService.payloadGames
          ? MainNavigationScreen.gamesTab
          : MainNavigationScreen.homeTab,
    );
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  void _applyConnectivity(ConnectivityResult result) {
    final offline = result == ConnectivityResult.none;
    if (offline != _offline && mounted) setState(() => _offline = offline);
  }

  @override
  void dispose() {
    MainNavigationScreen.currentTab.removeListener(_onTabChanged);
    _connSub?.cancel();
    _notificationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final items = _items(l10n);
    // Back from any other tab returns to Home instead of closing the app.
    return PopScope(
      canPop: _currentIndex == MainNavigationScreen.homeTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          MainNavigationScreen.currentTab.value = MainNavigationScreen.homeTab;
        }
      },
      child: Scaffold(
      backgroundColor: s.pageBg,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (_offline) _OfflineBanner(message: l10n.noConnection),
            Expanded(child: IndexedStack(index: _currentIndex, children: _tabs)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: s.dockBg,
              borderRadius: BorderRadius.circular(LotoTokens.rPill),
              border: dark ? Border.all(color: s.cardBorder, width: 1.5) : null,
              boxShadow: [
                BoxShadow(
                  color: dark ? Colors.black.withValues(alpha: 0.55) : s.dockBg.withValues(alpha: 0.25),
                  offset: Offset(0, dark ? 12 : 6),
                  blurRadius: dark ? 30 : 18,
                ),
              ],
            ),
            child: Row(
              children: [
                for (int i = 0; i < items.length; i++)
                  Expanded(
                    child: _TabButton(
                      item: items[i],
                      active: i == _currentIndex,
                      onTap: () => MainNavigationScreen.currentTab.value = i,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _DockItem {
  final String label;
  final IconData icon;
  const _DockItem(this.label, this.icon);
}

class _OfflineBanner extends StatelessWidget {
  final String message;
  const _OfflineBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LotoTokens.coral,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.wifi_off, size: 16, color: LotoTokens.ink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: LotoTokens.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: LotoTokens.ink,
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

class _TabButton extends StatelessWidget {
  final _DockItem item;
  final bool active;
  final VoidCallback onTap;
  const _TabButton({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: active ? LotoTokens.lime : Colors.transparent,
          borderRadius: BorderRadius.circular(LotoTokens.rPill),
          boxShadow: active ? [BoxShadow(color: s.litGlow, blurRadius: 18)] : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 20,
              color: active ? LotoTokens.ink : LotoTokens.cream.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: LotoTokens.mono(
                size: 11,
                color: active ? LotoTokens.ink : LotoTokens.cream.withValues(alpha: 0.55),
                letterSpacing: 0.44,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
