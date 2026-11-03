import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import 'main_navigation_screen.dart';

class RevealScreen extends StatefulWidget {
  final List<Game> games;
  const RevealScreen({super.key, required this.games});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  int _revealed = 0;
  bool _showConfetti = false;
  int _page = 0;
  final _pageController = PageController();

  Game get _game => widget.games[_page];
  bool get _multiple => widget.games.length > 1;

  @override
  void initState() {
    super.initState();
    _runReveal();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Animates the first game ball by ball; the remaining games of a batch
  /// are shown fully revealed when paged to.
  Future<void> _runReveal() async {
    final count = widget.games.first.numbers.length;
    await Future.delayed(const Duration(milliseconds: 1400));
    for (int i = 0; i < count; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      setState(() => _revealed = i + 1);
    }
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    setState(() => _showConfetti = true);
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _showConfetti = false);
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  int _sum() => _game.numbers.fold(0, (a, b) => a + b);
  int _evens() => _game.numbers.where((n) => n.isEven).length;

  /// Height of a 5-column grid of large balls for [count] numbers.
  static double _gridHeight(int count) {
    final rows = (count + 4) ~/ 5;
    return rows * 56.0 + (rows - 1) * 10.0;
  }

  @override
  Widget build(BuildContext context) {
    final showingResult = _revealed > 0;
    final l10n = AppLocalizations.of(context);
    final qualityScore = context
        .read<GameProvider>()
        .qualityAnalyzer
        .calculateQualityScore(_game);
    final firstDone = _revealed >= widget.games.first.numbers.length;
    return Scaffold(
      backgroundColor: LotoTokens.forest,
      body: Stack(
        children: [
          const Positioned.fill(
            child: HalftoneBackground(
              dotColor: Color(0x14D9FF3D),
              dotSize: 1.5,
              spacing: 14,
            ),
          ),
          if (_showConfetti) const Positioned.fill(child: LotoConfetti(count: 60)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(Icons.close, color: LotoTokens.cream),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Eyebrow(
                          !showingResult
                              ? l10n.revealSpinning
                              : _multiple
                                  ? l10n.revealGameOf(_page + 1, widget.games.length)
                                  : l10n.revealYourGame,
                          color: LotoTokens.lime,
                          opacity: 1,
                        ),
                        const SizedBox(height: 10),
                        DisplayText(
                          showingResult ? l10n.revealNumbersCount(_game.numbers.length) : l10n.revealCalculating,
                          size: 32,
                          color: LotoTokens.cream,
                          align: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          height: _gridHeight(_game.numbers.length),
                          child: PageView.builder(
                            controller: _pageController,
                            // Paging only once the first game finished revealing.
                            physics: _multiple && firstDone
                                ? const PageScrollPhysics()
                                : const NeverScrollableScrollPhysics(),
                            itemCount: widget.games.length,
                            onPageChanged: (p) => setState(() => _page = p),
                            itemBuilder: (_, i) => Align(
                              alignment: Alignment.topCenter,
                              child: _ReelGrid(
                                numbers: widget.games[i].sortedNumbers,
                                revealed: i == 0 ? _revealed : widget.games[i].numbers.length,
                              ),
                            ),
                          ),
                        ),
                        if (_multiple && firstDone) ...[
                          const SizedBox(height: 12),
                          _PageArrows(
                            page: _page,
                            total: widget.games.length,
                            onPage: _goToPage,
                          ),
                        ],
                        if (showingResult) ...[
                          const SizedBox(height: 32),
                          SlideUp(
                            delay: const Duration(milliseconds: 500),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: LotoTokens.lime.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: LotoTokens.lime.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.auto_awesome, size: 14, color: LotoTokens.lime),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.revealQuality(qualityScore),
                                    style: LotoTokens.mono(size: 12, color: LotoTokens.lime),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SlideUp(
                            delay: const Duration(milliseconds: 650),
                            child: DefaultTextStyle.merge(
                              style: LotoTokens.sans(size: 12, color: LotoTokens.cream.withValues(alpha: 0.7)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(l10n.revealEvens(_evens())),
                                  const SizedBox(width: 12),
                                  const Text('·'),
                                  const SizedBox(width: 12),
                                  Text(l10n.revealOdds(_game.numbers.length - _evens())),
                                  const SizedBox(width: 12),
                                  const Text('·'),
                                  const SizedBox(width: 12),
                                  Text(l10n.revealSum(_sum())),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (showingResult)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).maybePop(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: LotoTokens.cream, width: 1.5),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.refresh, size: 16, color: LotoTokens.cream),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.revealAgain,
                                    style: LotoTokens.sans(size: 14, weight: FontWeight.w700, color: LotoTokens.cream),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () => MainNavigationScreen.showTab(
                              context,
                              MainNavigationScreen.gamesTab,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: LotoTokens.lime,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: LotoTokens.ink, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.star_border, size: 18, color: LotoTokens.ink),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.revealViewGames,
                                    style: LotoTokens.sans(size: 15, weight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageArrows extends StatelessWidget {
  final int page;
  final int total;
  final ValueChanged<int> onPage;
  const _PageArrows({required this.page, required this.total, required this.onPage});

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, int? target) => IconButton(
          onPressed: target == null ? null : () => onPage(target),
          icon: Icon(icon),
          color: LotoTokens.cream,
          disabledColor: LotoTokens.cream.withValues(alpha: 0.25),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        arrow(Icons.chevron_left, page > 0 ? page - 1 : null),
        for (int i = 0; i < total; i++)
          Container(
            width: i == page ? 16 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: i == page ? LotoTokens.lime : LotoTokens.cream.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        arrow(Icons.chevron_right, page < total - 1 ? page + 1 : null),
      ],
    );
  }
}

class _ReelGrid extends StatelessWidget {
  final List<int> numbers;
  final int revealed;
  const _ReelGrid({required this.numbers, required this.revealed});

  @override
  Widget build(BuildContext context) {
    // 5 columns
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: [
          for (int i = 0; i < numbers.length; i++)
            SizedBox(
              width: 56,
              height: 56,
              child: i < revealed
                  ? PopIn(
                      key: ValueKey('ball-$i-${numbers[i]}'),
                      child: Ball(n: numbers[i], variant: BallVariant.lime, size: BallSize.lg),
                    )
                  : _SpinningPlaceholder(index: i),
            ),
        ],
      ),
    );
  }
}

class _SpinningPlaceholder extends StatefulWidget {
  final int index;
  const _SpinningPlaceholder({required this.index});

  @override
  State<_SpinningPlaceholder> createState() => _SpinningPlaceholderState();
}

class _SpinningPlaceholderState extends State<_SpinningPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  static const _digits = [3, 11, 22, 7, 18, 25, 9, 14];

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 180 + widget.index * 20),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: LotoTokens.lime.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: LotoTokens.lime, width: 2),
      ),
      child: ClipOval(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final idx = (_c.value * _digits.length).floor() % _digits.length;
            return Center(
              child: Text(
                _digits[idx].toString().padLeft(2, '0'),
                style: LotoTokens.mono(size: 20, color: LotoTokens.lime),
              ),
            );
          },
        ),
      ),
    );
  }
}
