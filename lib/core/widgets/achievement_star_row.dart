import 'package:flutter/material.dart';

/// 타이틀 위에 두는 성취 별. 채운 개수는 0에서 3.
class AchievementStarRow extends StatelessWidget {
  const AchievementStarRow({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    final filled = stars.clamp(0, 3);
    return Row(
      key: ValueKey('lesson-stars-$filled'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < filled ? Icons.star_rounded : Icons.star_border_rounded,
            size: 18,
            color: const Color(0xFFE0A106),
          ),
      ],
    );
  }
}
