import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/data/science_favorite_record.dart';

/// 다시 보기 항목의 종류를 알려 주는 작은 한국어 딱지.
class ScienceFavoriteTypeBadge extends StatelessWidget {
  const ScienceFavoriteTypeBadge({super.key, required this.type});

  final ScienceFavoriteType type;

  static Color colorOf(ScienceFavoriteType type) => switch (type) {
    ScienceFavoriteType.shortCheck => const Color(0xFF4DB6AC),
    ScienceFavoriteType.statement => const Color(0xFF64B5F6),
    ScienceFavoriteType.practice => const Color(0xFF81C784),
    ScienceFavoriteType.exam => const Color(0xFFFFB74D),
    ScienceFavoriteType.advanced => const Color(0xFFBA68C8),
    ScienceFavoriteType.figure => const Color(0xFF90A4AE),
    ScienceFavoriteType.other => const Color(0xFF90A4AE),
  };

  @override
  Widget build(BuildContext context) {
    final color = colorOf(type);
    return Container(
      key: ValueKey('science-favorite-badge-${type.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        type.labelKo,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
