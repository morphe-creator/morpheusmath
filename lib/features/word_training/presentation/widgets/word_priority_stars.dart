import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_priority.dart';

/// 단어 우선순위 별 표시 (3=중등 핵심, 2=고등 기초, 1=수능)
class WordPriorityStars extends StatelessWidget {
  const WordPriorityStars({
    super.key,
    required this.priority,
    this.size = 18,
    this.showLabel = false,
    this.alignment = MainAxisAlignment.center,
  });

  final int priority;
  final double size;
  final bool showLabel;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final stars = parseWordPriority(priority);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: alignment,
          children: [
            for (var i = 3; i >= 1; i--)
              Icon(
                i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: i <= stars
                    ? const Color(0xFFFBBF24)
                    : Colors.white.withValues(alpha: 0.25),
              ),
          ],
        ),
        if (showLabel) ...[
          const SizedBox(height: 2),
          Text(
            wordPriorityLabelKo(stars),
            style: TextStyle(
              color: const Color(0xFFFDE68A).withValues(alpha: 0.85),
              fontSize: size * 0.55,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}