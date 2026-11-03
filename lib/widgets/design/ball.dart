import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

enum BallVariant { defaultGreen, lime, cream, hot, cold, ghost, dim, match }

enum BallSize { sm, md, lg, xl }

class Ball extends StatelessWidget {
  final int n;
  final BallVariant variant;
  final BallSize size;
  final bool check;

  const Ball({
    super.key,
    required this.n,
    this.variant = BallVariant.defaultGreen,
    this.size = BallSize.md,
    this.check = false,
  });

  double get _diameter => switch (size) {
        BallSize.sm => 32,
        BallSize.md => 44,
        BallSize.lg => 56,
        BallSize.xl => 68,
      };

  double get _fontSize => switch (size) {
        BallSize.sm => 12,
        BallSize.md => 16,
        BallSize.lg => 20,
        BallSize.xl => 24,
      };

  _BallPalette _palette(bool isDark, LotoSurface s) {
    switch (variant) {
      case BallVariant.defaultGreen:
        return const _BallPalette(
          colors: [Color(0xFF2DB76C), Color(0xFF00A859), Color(0xFF007C3F)],
          text: Colors.white,
        );
      case BallVariant.lime:
        // ink-fixed: lime ball must keep dark numbers in both modes (design intent).
        return const _BallPalette(
          colors: [Color(0xFFECFF7D), Color(0xFFD9FF3D), Color(0xFF9DC100)],
          text: LotoTokens.ink,
          glow: Color(0x47D9FF3D),
          glowBlur: 12,
        );
      case BallVariant.cream:
        return const _BallPalette(
          colors: [Color(0xFFFFFCEC), Color(0xFFFFE9A8), Color(0xFFC99A1B)],
          text: LotoTokens.ink,
        );
      case BallVariant.hot:
        return const _BallPalette(
          colors: [Color(0xFFFF9F86), Color(0xFFFF6B4A), Color(0xFFC9341B)],
          text: Colors.white,
          glow: Color(0x40FF6B4A),
        );
      case BallVariant.cold:
        return const _BallPalette(
          colors: [Color(0xFFA8D5FF), Color(0xFF5FB4FF), Color(0xFF1F6FBF)],
          text: Colors.white,
          glow: Color(0x405FB4FF),
        );
      case BallVariant.match:
        return const _BallPalette(
          colors: [Color(0xFFDFFF7D), Color(0xFFC7F154), Color(0xFF7CAB1C)],
          text: LotoTokens.ink,
          haloLime: true,
          glow: Color(0x59D9FF3D),
          glowBlur: 16,
        );
      case BallVariant.ghost:
        // Dark: card-colored face with cream text + cream border.
        return isDark
            ? _BallPalette(
                colors: [s.surface, s.surface, s.surface],
                text: s.textPrimary,
                flat: true,
                border: true,
              )
            : const _BallPalette(
                colors: [LotoTokens.paper, LotoTokens.paper, LotoTokens.paper],
                text: LotoTokens.ink,
                flat: true,
                border: true,
              );
      case BallVariant.dim:
        // Dim balls need a proper dark variant; the cream-grey reads bad on dark.
        return isDark
            ? const _BallPalette(
                colors: [Color(0xFF2A2721), Color(0xFF2A2721), Color(0xFF24211C)],
                text: Color(0xFF7A7364),
                flat: true,
              )
            : const _BallPalette(
                colors: [Color(0xFFE8E2D0), Color(0xFFE8E2D0), Color(0xFFD9D3BF)],
                text: Color(0xFF8A8478),
                flat: true,
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _diameter;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = LotoSurface.of(context);
    final p = _palette(isDark, s);
    final label = n.toString().padLeft(2, '0');

    return SizedBox(
      width: d,
      height: d + 4, // a bit of room for the check badge overflow
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: p.flat
                  ? null
                  : RadialGradient(
                      center: const Alignment(-0.3, -0.4),
                      radius: 0.95,
                      colors: p.colors,
                      stops: const [0, 0.55, 1],
                    ),
              color: p.flat ? p.colors[0] : null,
              border: p.border
                  ? Border.all(
                      color: s.edgeStrong,
                      width: 1.5,
                    )
                  : null,
              boxShadow: [
                if (!p.flat)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    offset: const Offset(0, 2),
                    blurRadius: 0,
                  ),
                if (p.haloLime)
                  BoxShadow(
                    color: LotoTokens.lime.withValues(alpha: isDark ? 0.3 : 0.35),
                    spreadRadius: 3,
                  ),
                // Dark: lit balls glow ("Noite de sorteio").
                if (isDark && p.glow != null)
                  BoxShadow(color: p.glow!, blurRadius: p.glowBlur),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!p.flat) _innerShine(d),
                Text(
                  label,
                  style: LotoTokens.mono(
                    size: _fontSize,
                    color: p.text,
                    letterSpacing: -_fontSize * 0.02,
                  ),
                ),
              ],
            ),
          ),
          if (check)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  // Dark: lime badge on dark page (design tokens.css .app-root.dark .ball-check).
                  color: isDark ? LotoTokens.lime : LotoTokens.ink,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.check,
                  size: 12,
                  color: isDark ? LotoTokens.ink : LotoTokens.lime,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _innerShine(double d) {
    // Subtle top highlight + bottom darken — matches the radial gradient look.
    return IgnorePointer(
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.18),
              Colors.transparent,
              Colors.black.withValues(alpha: 0.10),
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
      ),
    );
  }
}

class _BallPalette {
  final List<Color> colors;
  final Color text;
  final bool flat;
  final bool border;
  final bool haloLime;

  /// Glow in dark mode, with its blur radius.
  final Color? glow;
  final double glowBlur;
  const _BallPalette({
    required this.colors,
    required this.text,
    this.flat = false,
    this.border = false,
    this.haloLime = false,
    this.glow,
    this.glowBlur = 10,
  });
}
