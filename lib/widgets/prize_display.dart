import 'package:flutter/material.dart';
import '../services/prize_calculator.dart';

class PrizeDisplay extends StatelessWidget {
  final int points;

  const PrizeDisplay({
    super.key,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    if (points < 11) {
      return const SizedBox.shrink();
    }

    final prize = PrizeCalculator.calculatePrize(points);
    if (prize == null) {
      return const SizedBox.shrink();
    }

    Color color;
    IconData icon;
    if (points >= 15) {
      color = Colors.amber;
      icon = Icons.emoji_events;
    } else if (points >= 13) {
      color = Colors.green;
      icon = Icons.stars;
    } else {
      color = Colors.blue;
      icon = Icons.celebration;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              prize.description,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
