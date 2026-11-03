import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// LotoGenius design tokens — ported from design/tokens.css
class LotoTokens {
  // Surfaces
  static const cream = Color(0xFFFFF4DA);
  static const cream2 = Color(0xFFFFEBC4);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0D1A10);
  static const inkSoft = Color(0xFF4D5C50);
  static const hairline = Color(0x1A0D1A10); // rgba(13,26,16,0.10)

  // Brand greens
  static const forest = Color(0xFF0A3F26);
  static const moss = Color(0xFF0E5132);
  static const green = Color(0xFF00A859);

  // Pops
  static const lime = Color(0xFFD9FF3D);
  static const gold = Color(0xFFF5C744);
  static const goldDeep = Color(0xFFC99A1B);
  static const coral = Color(0xFFFF6B4A);
  static const ice = Color(0xFF5FB4FF);

  // Tints for cards
  static const coralTint = Color(0xFFFFE5DC);
  static const iceTint = Color(0xFFDCEEFF);

  // States
  static const error = Color(0xFFE04545);

  // Radii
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
/// coral, gold, etc.) keep their constants on LotoTokens — only these flip.
///
/// Values from the design hand-off (tokens.css `:root` and `.app-root.dark`,
/// "Noite de sorteio": a warm graphite base, green only for heroes and wins,
/// lime as the light of selections and drawn numbers).
@immutable
class LotoSurface extends ThemeExtension<LotoSurface> {
  /// Page background — replaces LotoTokens.cream as the scaffold bg.
  final Color pageBg;

  /// Elevated card / sheet surface — replaces LotoTokens.paper or .cream2.
  final Color surface;

  /// "Hero" / billboard surface: ink in light, deep forest in dark (green is
  /// kept for these brand moments). Used for the next-draw ticket, stats
  /// hottest hero, more-tab profile card, etc. For selected controls use
  /// [selBg] / [selFg]; for primary buttons [textPrimary] + [pageBg].
  final Color invertedSurface;

  /// Bottom nav dock background (outlined by [cardBorder] in dark).
  final Color dockBg;

  /// Primary text/icon on [pageBg] / [surface].
  final Color textPrimary;

  /// Secondary / muted text — about 70% of textPrimary.
  final Color textMuted;

  /// Primary text/icon on [invertedSurface].
  final Color onInverted;

  /// Hairline divider on [pageBg] / [surface].
  final Color hairline;

  /// Card / chip / ghost-button outline: full ink in light, a faint cream
  /// edge in dark.
  final Color cardBorder;

  /// Stronger outline for small controls (toggles, ghost balls).
  final Color edgeStrong;

  /// Outline of hot (coral) cards.
  final Color edgeCoral;

  /// Outline of cold (ice) cards.
  final Color edgeIce;

  /// Subtle filled tone (icon tiles, dim chips). Maps to --cream-2.
  final Color softTint;

  /// Empty part of progress bars.
  final Color track;

  /// Low-quality badge fill.
  final Color chipMuted;

  /// Selected chip / pill fill: ink in light, lime "lit" in dark.
  final Color selBg;

  /// Text on [selBg].
  final Color selFg;

  /// Track of a switch that is on (the thumb is lime).
  final Color toggleOn;

  /// Offset "chunky" shadow under lime CTAs.
  final Color ctaEdge;

  /// Glow around lit (lime) elements; none in light.
  final Color litGlow;

  /// Gold for text/icons ("best" score, trend line).
  final Color goldDeep;

  /// Hot card fill.
  final Color surfaceCoral;

  /// Cold card fill.
  final Color surfaceIce;

  /// Lime-tinted card fill.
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
    required this.edgeStrong,
    required this.edgeCoral,
    required this.edgeIce,
    required this.softTint,
    required this.track,
    required this.chipMuted,
    required this.selBg,
    required this.selFg,
    required this.toggleOn,
    required this.ctaEdge,
    required this.litGlow,
    required this.goldDeep,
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
    edgeStrong: LotoTokens.ink,
    edgeCoral: LotoTokens.ink,
    edgeIce: LotoTokens.ink,
    softTint: LotoTokens.cream2,
    track: Color(0x1A0D1A10),
    chipMuted: Color(0xFFEEEEEE),
    selBg: LotoTokens.ink,
    selFg: LotoTokens.cream,
    toggleOn: LotoTokens.ink,
    ctaEdge: LotoTokens.ink,
    litGlow: Color(0x00D9FF3D),
    goldDeep: LotoTokens.goldDeep,
    surfaceCoral: LotoTokens.coralTint,
    surfaceIce: LotoTokens.iceTint,
    surfaceLime: Color(0xFFEFFFB1),
  );

  static const dark = LotoSurface(
    pageBg: Color(0xFF12110E),  // --cream
    surface: Color(0xFF1C1A16),  // --paper
    invertedSurface: Color(0xFF0A3F26),  // --hero-bg
    dockBg: Color(0xFF1F1D18),  // .tabbar
    textPrimary: Color(0xFFF4EBD3),  // --ink
    textMuted: Color(0xFFA39C8A),  // --ink-soft
    onInverted: LotoTokens.cream,  // --hero-text
    hairline: Color(0x1AF4EBD3),  // --hairline
    cardBorder: Color(0x29F4EBD3),  // --edge
    edgeStrong: Color(0x6BF4EBD3),  // --edge-strong
    edgeCoral: Color(0x80FF6B4A),  // --edge-coral
    edgeIce: Color(0x805FB4FF),  // --edge-ice
    softTint: Color(0xFF29261F),  // --cream-2
    track: Color(0x1AF4EBD3),  // --track
    chipMuted: Color(0xFF2F2C24),  // --chip-muted
    selBg: LotoTokens.lime,  // --sel-bg
    selFg: LotoTokens.ink,  // --sel-fg
    toggleOn: LotoTokens.moss,  // --toggle-on
    ctaEdge: Color(0xFF6E8A00),  // --cta-shadow
    litGlow: Color(0x59D9FF3D),  // dark glows
    goldDeep: LotoTokens.gold,  // --gold-deep
    surfaceCoral: Color(0xFF34190F),  // --surface-coral
    surfaceIce: Color(0xFF0E2232),  // --surface-ice
    surfaceLime: Color(0xFF252E0E),  // --surface-lime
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
    Color? edgeStrong,
    Color? edgeCoral,
    Color? edgeIce,
    Color? softTint,
    Color? track,
    Color? chipMuted,
    Color? selBg,
    Color? selFg,
    Color? toggleOn,
    Color? ctaEdge,
    Color? litGlow,
    Color? goldDeep,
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
        edgeStrong: edgeStrong ?? this.edgeStrong,
        edgeCoral: edgeCoral ?? this.edgeCoral,
        edgeIce: edgeIce ?? this.edgeIce,
        softTint: softTint ?? this.softTint,
        track: track ?? this.track,
        chipMuted: chipMuted ?? this.chipMuted,
        selBg: selBg ?? this.selBg,
        selFg: selFg ?? this.selFg,
        toggleOn: toggleOn ?? this.toggleOn,
        ctaEdge: ctaEdge ?? this.ctaEdge,
        litGlow: litGlow ?? this.litGlow,
        goldDeep: goldDeep ?? this.goldDeep,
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
      edgeStrong: Color.lerp(edgeStrong, other.edgeStrong, t)!,
      edgeCoral: Color.lerp(edgeCoral, other.edgeCoral, t)!,
      edgeIce: Color.lerp(edgeIce, other.edgeIce, t)!,
      softTint: Color.lerp(softTint, other.softTint, t)!,
      track: Color.lerp(track, other.track, t)!,
      chipMuted: Color.lerp(chipMuted, other.chipMuted, t)!,
      selBg: Color.lerp(selBg, other.selBg, t)!,
      selFg: Color.lerp(selFg, other.selFg, t)!,
      toggleOn: Color.lerp(toggleOn, other.toggleOn, t)!,
      ctaEdge: Color.lerp(ctaEdge, other.ctaEdge, t)!,
      litGlow: Color.lerp(litGlow, other.litGlow, t)!,
      goldDeep: Color.lerp(goldDeep, other.goldDeep, t)!,
      surfaceCoral: Color.lerp(surfaceCoral, other.surfaceCoral, t)!,
      surfaceIce: Color.lerp(surfaceIce, other.surfaceIce, t)!,
      surfaceLime: Color.lerp(surfaceLime, other.surfaceLime, t)!,
    );
  }
}
