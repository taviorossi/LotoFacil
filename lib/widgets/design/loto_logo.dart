import 'package:flutter/material.dart';
import '../../theme/design_tokens.dart';

class LotoLogo extends StatelessWidget {
  final double size;
  /// When null, uses theme's textPrimary so the wordmark flips with dark mode.
  final Color? color;
  final bool wordmark;
  const LotoLogo({
    super.key,
    this.size = 28,
    this.color,
    this.wordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final wordColor = color ?? LotoSurface.of(context).textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: LotoTokens.lime,
            shape: BoxShape.circle,
            border: Border.all(color: LotoTokens.ink, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                offset: const Offset(0, -2),
                blurRadius: 4,
                spreadRadius: -2,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '15',
            style: LotoTokens.mono(
              size: size * 0.45,
              color: LotoTokens.ink,
              letterSpacing: -size * 0.01,
            ),
          ),
        ),
        if (wordmark) ...[
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Loto',
                style: LotoTokens.sans(
                  size: size * 0.6,
                  weight: FontWeight.w800,
                  color: wordColor,
                  letterSpacing: -size * 0.024,
                  height: 0.9,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'Genius',
                style: LotoTokens.sans(
                  size: size * 0.6,
                  weight: FontWeight.w800,
                  color: wordColor,
                  letterSpacing: -size * 0.024,
                  height: 0.9,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
