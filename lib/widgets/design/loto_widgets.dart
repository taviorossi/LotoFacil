import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

export 'ball.dart';

// ─── Entrance animations ────────────────────────────────────
//
// `PopIn` matches the design's `pop-in` CSS animation:
//   scale 0.3 → 1.08 (overshoot) → 1.0
//   rotate -12deg → 3deg → 0deg
//   opacity 0 → 1
// `SlideUp` matches the design's `slide-up`:
//   translateY 20px → 0px, opacity 0 → 1
// `DropIn` matches `drop-in`:
//   translateY -30px → 0px, opacity 0 → 1

class PopIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        // 0 → 0.6: scale to 1.08, opacity to 1. 0.6 → 1: scale to 1.
        final scale = t < 0.6
            ? 0.3 + (1.08 - 0.3) * (t / 0.6)
            : 1.08 - (1.08 - 1.0) * ((t - 0.6) / 0.4);
        final rotate = t < 0.6
            ? (-12 + (3 - -12) * (t / 0.6)) * math.pi / 180
            : (3 - 3 * ((t - 0.6) / 0.4)) * math.pi / 180;
        final opacity = (t / 0.6).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: rotate,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class SlideUp extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  const SlideUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  State<SlideUp> createState() => _SlideUpState();
}

class _SlideUpState extends State<SlideUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_c.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}


// ─── Eyebrow ─────────────────────────────────────────────────
class Eyebrow extends StatelessWidget {
  final String text;
  final double size;
  /// When null, uses theme's textPrimary so the widget flips with dark mode.
  final Color? color;
  final double opacity;
  const Eyebrow(
    this.text, {
    super.key,
    this.size = 11,
    this.color,
    this.opacity = 0.7,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? LotoSurface.of(context).textPrimary;
    return Text(
      text.toUpperCase(),
      style: LotoTokens.eyebrow(size: size, color: c, opacity: opacity),
    );
  }
}

// ─── Display ────────────────────────────────────────────────
class DisplayText extends StatelessWidget {
  final String text;
  final double size;
  /// When null, uses theme's textPrimary so the widget flips with dark mode.
  final Color? color;
  final TextAlign align;
  const DisplayText(
    this.text, {
    super.key,
    this.size = 32,
    this.color,
    this.align = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? LotoSurface.of(context).textPrimary;
    return Text(
      text,
      textAlign: align,
      style: LotoTokens.display(size: size, color: c),
    );
  }
}

// ─── Section heading ────────────────────────────────────────
class SectionHead extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHead({
    super.key,
    this.eyebrow,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Eyebrow(eyebrow!),
                  const SizedBox(height: 4),
                ],
                DisplayText(title, size: 26),
              ],
            ),
          ),
          if (action != null) Builder(builder: (ctx) {
            final s = LotoSurface.of(ctx);
            return TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action!,
                    style: LotoTokens.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: s.textMuted,
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: s.textPrimary),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Round IconButton ───────────────────────────────────────
class LotoIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String variant; // 'ghost' | 'ink' | 'lime' | 'transparent'
  final double size;
  final String? badge;

  /// What the button does, for screen readers and the long-press tooltip.
  final String? tooltip;
  const LotoIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.variant = 'ghost',
    this.size = 40,
    this.badge,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    Color bg;
    Color fg;
    Border? border;
    switch (variant) {
      case 'ink':
        bg = s.textPrimary;
        fg = s.pageBg;
        break;
      case 'lime':
        bg = LotoTokens.lime;
        fg = LotoTokens.ink;
        break;
      case 'transparent':
        bg = Colors.transparent;
        fg = s.textPrimary;
        break;
      default:
        bg = Colors.transparent;
        fg = s.textPrimary;
        border = Border.all(color: s.cardBorder, width: 1.5);
    }

    final button = GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: border,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: fg),
          ),
          if (badge != null)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: BoxDecoration(
                  color: LotoTokens.coral,
                  shape: BoxShape.circle,
                  border: Border.all(color: LotoTokens.cream, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  badge!,
                  style: LotoTokens.sans(
                    size: 10,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final label = tooltip;
    if (label == null) return button;
    return Tooltip(
      message: label,
      child: Semantics(button: true, label: label, excludeSemantics: true, child: button),
    );
  }
}

// ─── StatPill (used in row, dashed-divided) ─────────────────
class StatPill extends StatelessWidget {
  final String label;
  final String value;
  /// When null, uses theme's textPrimary so the value flips with dark mode.
  final Color? color;
  final IconData? icon;
  final bool lastInRow;
  const StatPill({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.icon,
    this.lastInRow = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final c = color ?? s.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: lastInRow
          ? null
          : BoxDecoration(
              border: Border(
                right: BorderSide(color: s.hairline, width: 1),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: c),
                const SizedBox(width: 6),
              ],
              Eyebrow(label, size: 9, opacity: 0.65),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: LotoTokens.mono(
              size: 24,
              color: c,
              letterSpacing: -0.48,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pill row (period selector) ─────────────────────────────
class PillRowSelector extends StatelessWidget {
  final List<({String id, String label})> items;
  final String activeId;
  final ValueChanged<String> onSelect;
  const PillRowSelector({
    super.key,
    required this.items,
    required this.activeId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rPill),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: Row(
        children: [
          for (final i in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(i.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i.id == activeId ? LotoTokens.lime : null,
                    borderRadius: BorderRadius.circular(LotoTokens.rPill),
                    boxShadow: i.id == activeId ? [BoxShadow(color: s.litGlow, blurRadius: 14)] : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    i.label,
                    style: LotoTokens.mono(
                      size: 13,
                      color: i.id == activeId ? LotoTokens.ink : s.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Chunky CTA (big lime button with offset ink shadow) ────
class ChunkyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double offset;
  final EdgeInsetsGeometry padding;
  final double radius;
  const ChunkyButton({
    super.key,
    required this.child,
    this.onTap,
    this.color = LotoTokens.lime,
    this.offset = 6,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
    this.radius = 28,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    final dy = _down ? widget.offset * 0.5 : 0.0;
    final shadow = _down ? widget.offset * 0.5 : widget.offset;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: widget.offset),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          transform: Matrix4.translationValues(0, dy, 0),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: LotoTokens.ink, width: 2),
            // --cta-shadow: an offset block (ink; deep lime in dark) plus, in
            // dark, a soft lime glow.
            boxShadow: [
              BoxShadow(
                color: s.ctaEdge,
                offset: Offset(0, shadow),
                blurRadius: 0,
              ),
              BoxShadow(
                color: s.litGlow.withValues(alpha: s.litGlow.a * 0.63),
                offset: Offset(0, shadow + 8),
                blurRadius: 40,
              ),
            ],
          ),
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}

// ─── Ticket card with perforated notches at the divider line ─
class TicketCard extends StatelessWidget {
  final Widget header;
  final Widget body;
  final Widget? footer;
  /// When null, uses theme's surface color.
  final Color? background;
  const TicketCard({
    super.key,
    required this.header,
    required this.body,
    this.footer,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(LotoTokens.rMd),
      child: Container(
        decoration: BoxDecoration(
          color: background ?? s.surface,
          border: Border.all(color: s.cardBorder, width: 1.5),
          borderRadius: BorderRadius.circular(LotoTokens.rMd),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            header,
            const _Perforation(),
            body,
            if (footer != null) ...[
              const _Perforation(asDashed: true),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _Perforation extends StatelessWidget {
  final bool asDashed;
  const _Perforation({this.asDashed = false});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return SizedBox(
      height: 20,
      child: Stack(
        children: [
          // Side notches — must match page bg so they "punch through" the card edge.
          Positioned(
            left: -10,
            top: 0,
            bottom: 0,
            child: Center(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: s.pageBg,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            right: -10,
            top: 0,
            bottom: 0,
            child: Center(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: s.pageBg,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          // Dashed line
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: _DashedLinePainter(s.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashGap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Dashed divider standalone ──────────────────────────────
class DashedDivider extends StatelessWidget {
  /// When null, uses theme's textPrimary so the divider flips with dark mode.
  final Color? color;
  final double opacity;
  const DashedDivider({super.key, this.color, this.opacity = 0.4});

  @override
  Widget build(BuildContext context) {
    final c = color ?? LotoSurface.of(context).textPrimary;
    return CustomPaint(
      painter: _DashedLineColoredPainter(c.withValues(alpha: opacity)),
      size: const Size(double.infinity, 1),
    );
  }
}

class _DashedLineColoredPainter extends CustomPainter {
  final Color color;
  _DashedLineColoredPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashGap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Lime/Ink diagonal striped band ─────────────────────────
class StripedBand extends StatelessWidget {
  final double height;
  final Color stripe;
  final Color bg;
  final double stripeWidth;
  const StripedBand({
    super.key,
    this.height = 18,
    this.stripe = LotoTokens.lime,
    this.bg = LotoTokens.ink,
    this.stripeWidth = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _StripesPainter(stripe: stripe, bg: bg, stripeWidth: stripeWidth),
      ),
    );
  }
}

class _StripesPainter extends CustomPainter {
  final Color stripe;
  final Color bg;
  final double stripeWidth;
  _StripesPainter({required this.stripe, required this.bg, required this.stripeWidth});

  @override
  bool shouldRepaint(_StripesPainter old) => old.bg != bg || old.stripe != stripe;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final paint = Paint()
      ..color = stripe
      ..strokeWidth = stripeWidth
      ..style = PaintingStyle.stroke;
    final step = stripeWidth * 2;
    // Diagonal stripes
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }
}

// ─── 5x5 number grid container ──────────────────────────────
class NumGrid5x5 extends StatelessWidget {
  final List<Widget> Function(int) builder; // returns the widget for number n (1..25)
  final double gap;
  const NumGrid5x5({super.key, required this.builder, this.gap = 8});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int row = 0; row < 5; row++) ...[
          if (row > 0) SizedBox(height: gap),
          Row(
            children: [
              for (int col = 0; col < 5; col++) ...[
                if (col > 0) SizedBox(width: gap),
                Expanded(
                  child: Center(
                    child: Wrap(
                      children: builder(row * 5 + col + 1),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

// ─── Halftone dot background ────────────────────────────────
class HalftoneBackground extends StatelessWidget {
  final Color dotColor;
  final double dotSize;
  final double spacing;
  const HalftoneBackground({
    super.key,
    this.dotColor = const Color(0x100D1A10),
    this.dotSize = 1.2,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _HalftonePainter(dotColor: dotColor, dotSize: dotSize, spacing: spacing),
      ),
    );
  }
}

class _HalftonePainter extends CustomPainter {
  final Color dotColor;
  final double dotSize;
  final double spacing;
  _HalftonePainter({required this.dotColor, required this.dotSize, required this.spacing});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Lime custom toggle switch ──────────────────────────────
class LimeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const LimeSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Semantics(
      toggled: value,
      child: GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? s.toggleOn : s.softTint,
          borderRadius: BorderRadius.circular(LotoTokens.rPill),
          border: Border.all(color: s.edgeStrong, width: 1.5),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: value ? LotoTokens.lime : Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      ),
    );
  }
}

// ─── Quality ring (circular progress) ────────────────────────
class QualityRing extends StatelessWidget {
  final int value; // 0..100
  final double size;
  /// Defaults to the theme's soft tint (--cream-2).
  final Color? trackColor;
  final Color progressColor;
  const QualityRing({
    super.key,
    required this.value,
    this.size = 80,
    this.trackColor,
    this.progressColor = LotoTokens.green,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              progress: value / 100,
              trackColor: trackColor ?? LotoSurface.of(context).softTint,
              progressColor: progressColor,
              strokeWidth: 8,
            ),
          ),
          Text(
            value.toString(),
            style: LotoTokens.mono(size: size * 0.275, letterSpacing: -0.4, color: LotoSurface.of(context).textPrimary),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final track = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, track);
    final fg = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ─── Confetti overlay ───────────────────────────────────────
class LotoConfetti extends StatefulWidget {
  final int count;
  final Duration duration;
  const LotoConfetti({
    super.key,
    this.count = 30,
    this.duration = const Duration(milliseconds: 3000),
  });

  @override
  State<LotoConfetti> createState() => _LotoConfettiState();
}

class _LotoConfettiState extends State<LotoConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Bit> _bits;

  static const _palette = [
    LotoTokens.lime,
    LotoTokens.gold,
    LotoTokens.green,
    LotoTokens.coral,
    LotoTokens.ice,
  ];

  @override
  void initState() {
    super.initState();
    final rnd = math.Random();
    _bits = List.generate(widget.count, (i) {
      return _Bit(
        leftPct: rnd.nextDouble(),
        delay: rnd.nextDouble() * 0.4,
        duration: 1.6 + rnd.nextDouble() * 1.4,
        color: _palette[i % _palette.length],
        size: 6 + rnd.nextDouble() * 8,
        rotate: rnd.nextDouble() * math.pi * 2,
        spin: rnd.nextDouble() * 6 + 2,
      );
    });
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, c) {
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final b in _bits)
                    _buildBit(b, c.maxHeight, c.maxWidth, _ctrl.value),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBit(_Bit b, double height, double width, double t) {
    final localT = ((t - b.delay) / (b.duration / widget.duration.inSeconds))
        .clamp(0.0, 1.0);
    if (localT <= 0) return const SizedBox.shrink();
    final y = -20.0 + localT * (height + 40);
    final rotation = b.rotate + localT * b.spin * math.pi;
    final opacity = localT < 0.1
        ? localT / 0.1
        : localT > 0.9
            ? (1 - localT) / 0.1
            : 1.0;
    return Positioned(
      left: width * b.leftPct,
      top: y,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: rotation,
          child: Container(
            width: b.size,
            height: b.size * 0.4,
            decoration: BoxDecoration(
              color: b.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bit {
  final double leftPct;
  final double delay;
  final double duration;
  final Color color;
  final double size;
  final double rotate;
  final double spin;
  _Bit({
    required this.leftPct,
    required this.delay,
    required this.duration,
    required this.color,
    required this.size,
    required this.rotate,
    required this.spin,
  });
}

// ─── Pulsing dot indicator ──────────────────────────────────
class PulseDot extends StatefulWidget {
  final Color color;
  final double size;
  const PulseDot({super.key, this.color = LotoTokens.lime, this.size = 8});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = (math.sin(_c.value * 2 * math.pi) + 1) / 2;
        final scale = 1.0 + t * 0.3;
        final opacity = 1.0 - t * 0.5;
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}


/// Bottom sheet with a short explanation, used by the screens' info buttons.
Future<void> showLotoInfoSheet(
  BuildContext context, {
  required String title,
  required String body,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetCtx) {
      final s = LotoSurface.of(sheetCtx);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              DisplayText(title, size: 24),
              const SizedBox(height: 12),
              Text(
                body,
                style: LotoTokens.sans(size: 14, color: s.textPrimary, height: 1.45),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Centered screen header from the design's TopBar: optional eyebrow over a
/// 17pt title, with 40px slots for an action on each side.
class LotoTopBar extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final Widget? left;
  final Widget? right;
  const LotoTopBar({super.key, required this.title, this.eyebrow, this.left, this.right});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          SizedBox(width: 44, child: Align(alignment: Alignment.centerLeft, child: left)),
          Expanded(
            child: Column(
              children: [
                if (eyebrow != null) ...[
                  Eyebrow(eyebrow!, size: 10),
                  const SizedBox(height: 2),
                ],
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: LotoTokens.sans(
                    size: 17,
                    weight: FontWeight.w700,
                    letterSpacing: -0.34,
                    color: s.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 44, child: Align(alignment: Alignment.centerRight, child: right)),
        ],
      ),
    );
  }
}

/// The design's `.card`: theme surface, 1.5px border, 20px radius.
class LotoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const LotoCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final s = LotoSurface.of(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(LotoTokens.rMd),
        border: Border.all(color: s.cardBorder, width: 1.5),
      ),
      child: child,
    );
  }
}
