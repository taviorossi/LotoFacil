import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/statistics_provider.dart';
import '../theme/design_tokens.dart';
import '../widgets/design/loto_widgets.dart';
import 'main_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _drop;
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _drop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;
    // Kick off statistics load in the background — don't block navigation on it.
    // The home tab listens to StatisticsProvider and will rebuild when data arrives.
    unawaited(
      Provider.of<StatisticsProvider>(context, listen: false)
          .loadStatistics()
          .catchError((Object e) {
        debugPrint('SplashScreen: background stats load failed: $e');
      }),
    );

    // Wait only for the splash animation, then navigate.
    try {
      await _progress.forward().orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  @override
  void dispose() {
    _drop.dispose();
    _progress.dispose();
    super.dispose();
  }

  static const _fallingNumbers = [3, 7, 11, 13, 18, 22, 25];

  // Two staggered rows inside the top 20% of the screen, spaced so that
  // 56dp (BallSize.lg) balls never overlap on a 360dp-wide phone.
  // Row A (4 balls @ y=4%): indices 0,2,4,6  ·  Row B (3 balls @ y=15%): indices 1,3,5
  static const _ballX = [0.06, 0.18, 0.30, 0.42, 0.54, 0.66, 0.78];
  static const _ballY = [0.04, 0.15, 0.04, 0.15, 0.04, 0.15, 0.04];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LotoTokens.forest,
      body: Stack(
        children: [
          const Positioned.fill(
            child: HalftoneBackground(
              dotColor: Color(0x1FD9FF3D),
              dotSize: 1.5,
              spacing: 14,
            ),
          ),
          // Falling balls (cascade down, parallax + rotation)
          ...List.generate(_fallingNumbers.length, (i) {
            final n = _fallingNumbers[i];
            final delay = 0.05 + i * 0.08;
            final variant = i % 3 == 0
                ? BallVariant.lime
                : i % 3 == 1
                    ? BallVariant.cream
                    : BallVariant.defaultGreen;
            return AnimatedBuilder(
              animation: _drop,
              builder: (context, _) {
                final screen = MediaQuery.of(context).size;
                final t = ((_drop.value - delay) / (1 - delay)).clamp(0.0, 1.0);
                final eased = Curves.easeOutCubic.transform(t);
                final targetY = screen.height * _ballY[i];
                final left = screen.width * _ballX[i];
                return Positioned(
                  left: left,
                  top: -80 + eased * (targetY + 80),
                  child: Transform.rotate(
                    angle: i * 0.9 * eased,
                    child: Opacity(
                      opacity: eased,
                      child: Ball(n: n, variant: variant, size: BallSize.lg),
                    ),
                  ),
                );
              },
            );
          }),

          // Centerpiece
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _BigFifteen(controller: _drop),
                const SizedBox(height: 28),
                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _drop,
                    curve: const Interval(0.35, 1, curve: Curves.easeOutBack),
                  ),
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _drop,
                      curve: const Interval(0.35, 1, curve: Curves.easeIn),
                    ),
                    child: Text(
                      'LotoGenius',
                      style: LotoTokens.display(size: 56, color: LotoTokens.cream),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _drop,
                    curve: const Interval(0.55, 1),
                  ),
                  child: Eyebrow(
                    '${AppLocalizations.of(context).splashTagline} · v1.0',
                    color: LotoTokens.lime,
                    opacity: 1,
                  ),
                ),
              ],
            ),
          ),

          // Bottom progress bar
          Positioned(
            left: 40,
            right: 40,
            bottom: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) {
                  return LinearProgressIndicator(
                    value: _progress.value,
                    minHeight: 4,
                    backgroundColor: LotoTokens.cream.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation(LotoTokens.lime),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigFifteen extends StatelessWidget {
  final AnimationController controller;
  const _BigFifteen({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = Curves.elasticOut.transform(
          ((controller.value - 0.15) / 0.85).clamp(0.0, 1.0),
        );
        return Transform.scale(
          scale: 0.4 + t * 0.6,
          child: Transform.rotate(
            angle: -math.pi / 16 + (math.pi / 16) * t,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: LotoTokens.lime,
                shape: BoxShape.circle,
                border: Border.all(color: LotoTokens.ink, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: const Offset(0, 8),
                    blurRadius: 0,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                '15',
                style: LotoTokens.mono(
                  size: 56,
                  color: LotoTokens.ink,
                  letterSpacing: -2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
