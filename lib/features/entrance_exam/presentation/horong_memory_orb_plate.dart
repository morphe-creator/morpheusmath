import 'package:flutter/material.dart';

import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';

/// 오늘 미션 진행을 구슬로 보여 주는 작은 접시. 횃대 그림이 생기면 가지 끝에 붙인다.
class HorongMemoryOrbPlate extends StatelessWidget {
  const HorongMemoryOrbPlate({
    super.key,
    required this.box,
    this.onTap,
    this.compact = false,
  });

  final HorongDailyMissionBox box;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final total = box.totalCount;
    final filled = box.completedCount;
    final child = DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xDD1B2033),
        borderRadius: BorderRadius.circular(compact ? 9 : 12),
        border: Border.all(color: const Color(0x88E7B65A)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 4 : 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < (total == 0 ? 0 : total); i++) ...[
              if (i > 0) const SizedBox(width: 4),
              _orb(lit: i < filled, size: compact ? 10 : 16),
            ],
            if (total == 0)
              _orb(lit: false, size: compact ? 10 : 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                compact
                    ? box.todayOrbLabel
                    : '${box.todayOrbLabel} · 모은 구슬 ${box.orbCount}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFFF6EED4),
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 11 : 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(compact ? 9 : 12),
      child: child,
    );
  }

  static Widget _orb({required bool lit, required double size}) {
    if (!lit) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xAAB9A77F), width: 2),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFFFFFFF), Color(0xFFBFE6FF), Color(0xFF6AA8E8), Color(0xFF3A5FA8)],
          stops: [0, 0.3, 0.6, 1],
        ),
        boxShadow: [BoxShadow(color: Color(0xAA9FD0FF), blurRadius: 6)],
      ),
    );
  }
}
