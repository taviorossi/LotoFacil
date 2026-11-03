import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// LotoGenius design tokens — ported from design/tokens.css
class LotoTokens {
  // Surfaces
  static const cream = Color(0xFFFFF4DA);
  static const cream2 = Color(0xFFFFEBC4);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0D1A10);
  static const ink2 = Color(0xFF1A2D1F);
  static const inkSoft = Color(0xFF4D5C50);
  static const hairline = Color(0x1A0D1A10); // rgba(13,26,16,0.10)

  // Brand greens
  static const forest = Color(0xFF0A3F26);
  static const moss = Color(0xFF0E5132);
  static const green = Color(0xFF00A859);
  static const leaf = Color(0xFFB9E8A7);

  // Pops
  static const lime = Color(0xFFD9FF3D);
  static const gold = Color(0xFFF5C744);
  static const goldDeep = Color(0xFFC99A1B);
  static const coral = Color(0xFFFF6B4A);
  static const ice = Color(0xFF5FB4FF);
  static const plum = Color(0xFF4A2E6B);

  // Tints for cards
  static const coralTint = Color(0xFFFFE5DC);
  static const iceTint = Color(0xFFDCEEFF);

  // States
  static const win = green;
  static const warn = gold;
  static const error = Color(0xFFE04545);

  // Radii
  static const rXs = 8.0;
  static const rSm = 12.0;
  static const rMd = 20.0;
  static const rLg = 28.0;
  static const rPill = 999.0;

  // Typography — Space Grotesk + Space Mono via google_fonts.
  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = ink,
    double letterSpacing = -0.14,
    double? height,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w700,
    Color color = ink,
    double letterSpacing = 0,
    double? height,
  }) =>
      GoogleFonts.spaceMono(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle display({
    double size = 32,
    Color color = ink,
    double? height,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: -size * 0.035,
        color: color,
        height: height ?? 0.92,
      );

  static TextStyle eyebrow({
    double size = 11,
    Color color = ink,
    double opacity = 0.7,
  }) =>
      GoogleFonts.spaceMono(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: size * 0.14,
        color: color.withValues(alpha: opacity),
      );
}

/// Surface tokens that flip with theme brightness. Brand accents (lime, forest,
/// coral, gold, etc.) keep their constants on LotoTokens — only neutrals flip.
///
/// Dark values pulled verbatim from the design hand-off (tokens.css `.app-root.dark`).
@immutable
class LotoSurface extends ThemeExtension<LotoSurface> {
  /// Page background — replaces LotoTokens.cream as the scaffold bg.
  final Color pageBg;

  /// Elevated card / sheet surface — replaces LotoTokens.paper or .cream2.
  final Color surface;

  /// "Hero" / billboard surface — always darker than [pageBg]. Used for the
  /// next-draw ticket, stats hottest hero, more-tab profile card, etc.
  final Color invertedSurface;

  /// Bottom nav dock background — slightly deeper than [invertedSurface] in dark.
  /// In light mode this matches [invertedSurface].
  final Color dockBg;

  /// Primary text/icon on [pageBg] / [surface].
  final Color textPrimary;

  /// Secondary / muted text — about 70% of textPrimary.
  final Color textMuted;

  /// Primary text/icon on [invertedSurface].
  final Color onInverted;

  /// Hairline divider on [pageBg] / [surface].
  final Color hairline;

  /// Card border — full-strength outline in light mode, softer alpha in dark
  /// so the 1.5px cream-on-dark border doesn't visually overpower content.
  final Color cardBorder;

  /// Subtle filled card tone (e.g. tinted stat cards). Maps to --cream-2.
  final Color softTint;

  /// Accent surface tints used for hot / cold / info cards. These flip in dark
  /// to deep warm-rust / deep ice-blue / moss-lime variants per the design.
  final Color surfaceCoral;
  final Color surfaceIce;
  final Color surfaceLime;

  const LotoSurface({
    required this.pageBg,
    required this.surface,
    required this.invertedSurface,
    required this.dockBg,
    required this.textPrimary,
    required this.textMuted,
    required this.onInverted,
    required this.hairline,
    required this.cardBorder,
    required this.softTint,
    required this.surfaceCoral,
    required this.surfaceIce,
    required this.surfaceLime,
  });

  static const light = LotoSurface(
    pageBg: LotoTokens.cream,
    surface: LotoTokens.paper,
    invertedSurface: LotoTokens.ink,
    dockBg: LotoTokens.ink,
    textPrimary: LotoTokens.ink,
    textMuted: LotoTokens.inkSoft,
    onInverted: LotoTokens.cream,
    hairline: LotoTokens.hairline,
    cardBorder: LotoTokens.ink,
    softTint: LotoTokens.cream2,
    surfaceCoral: LotoTokens.coralTint,
    surfaceIce: LotoTokens.iceTint,
    surfaceLime: Color(0xFFEFFFB1),
  );

  // Dark palette — tokens.css `.app-root.dark`.
  static const dark = LotoSurface(
    pageBg: Color(0xFF0E1F14),          // --cream
    surface: Color(0xFF16291C),         // --paper
    invertedSurface: Color(0xFF0A2418), // --hero-bg, slightly elevated over pageBg
    dockBg: Color(0xFF0A1A0F),          // .app-root.dark .tabbar background
    textPrimary: Color(0xFFF2EAD0),     // --ink
    textMuted: Color(0xFF8FA396),       // --ink-soft
    onInverted: Color(0xFFF2EAD0),
    hairline: Color(0x24F2EAD0),        // rgba(242,234,208,0.14)
    cardBorder: Color(0x8CF2EAD0),      // rgba(242,234,208,0.55)
    softTint: Color(0xFF1A3023),        // --cream-2
    surfaceCoral: Color(0xFF3B1E16),    // --surface-coral
    surfaceIce: Color(0xFF14304A),      // --surface-ice
    surfaceLime: Color(0xFF2A3A0D),     // --surface-lime
  );

  static LotoSurface of(BuildContext context) =>
      Theme.of(context).extension<LotoSurface>() ?? light;

  @override
  LotoSurface copyWith({
    Color? pageBg,
    Color? surface,
    Color? invertedSurface,
    Color? dockBg,
    Color? textPrimary,
    Color? textMuted,
    Color? onInverted,
    Color? hairline,
    Color? cardBorder,
    Color? softTint,
    Color? surfaceCoral,
    Color? surfaceIce,
    Color? surfaceLime,
  }) =>
      LotoSurface(
        pageBg: pageBg ?? this.pageBg,
        surface: surface ?? this.surface,
        invertedSurface: invertedSurface ?? this.invertedSurface,
        dockBg: dockBg ?? this.dockBg,
        textPrimary: textPrimary ?? this.textPrimary,
        textMuted: textMuted ?? this.textMuted,
        onInverted: onInverted ?? this.onInverted,
        hairline: hairline ?? this.hairline,
        cardBorder: cardBorder ?? this.cardBorder,
        softTint: softTint ?? this.softTint,
        surfaceCoral: surfaceCoral ?? this.surfaceCoral,
        surfaceIce: surfaceIce ?? this.surfaceIce,
        surfaceLime: surfaceLime ?? this.surfaceLime,
      );

  @override
  LotoSurface lerp(ThemeExtension<LotoSurface>? other, double t) {
    if (other is! LotoSurface) return this;
    return LotoSurface(
      pageBg: Color.lerp(pageBg, other.pageBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      invertedSurface: Color.lerp(invertedSurface, other.invertedSurface, t)!,
      dockBg: Color.lerp(dockBg, other.dockBg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      onInverted: Color.lerp(onInverted, other.onInverted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      softTint: Color.lerp(softTint, other.softTint, t)!,
      surfaceCoral: Color.lerp(surfaceCoral, other.surfaceCoral, t)!,
      surfaceIce: Color.lerp(surfaceIce, other.surfaceIce, t)!,
      surfaceLime: Color.lerp(surfaceLime, other.surfaceLime, t)!,
    );
  }
}

/// Stripes / dots / halftone painter helpers.
class LotoPatterns {
  static BoxDecoration limeStripes({Color stripe = LotoTokens.lime, Color bg = LotoTokens.ink}) =>
      BoxDecoration(
        color: bg,
        backgroundBlendMode: BlendMode.src,
        gradient: LinearGradient(
          begin: const Alignment(-1, -1),
          end: const Alignment(1, 1),
          tileMode: TileMode.repeated,
          colors: [stripe, stripe, bg, bg],
          stops: const [0, 0.5, 0.5, 1],
        ),
      );
}
