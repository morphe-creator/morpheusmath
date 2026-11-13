import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// Duolingo-style top stats bar: Streak flame + XP + Gems (space theme).
/// 별 잔액은 화면 상단 AppBar에만 표시한다.
class GamificationHeader extends ConsumerWidget {
  const GamificationHeader({
    super.key,
    this.middle,
  });

  /// Optional widget to insert between the left stats (XP/Gems) and the right edge.
  /// Used to place the category tabs (수와식, 방정식 등) in the same row for vertical space saving in landscape.
  final Widget? middle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(gamificationRepositoryProvider);
    final streak = repo.currentStreak;
    final xp = repo.totalXP;
    final gems = repo.gems;
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, compact ? 12 : 16),
        vertical: scaledSpacing(context, 8),
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: [
          // Streak
          _StatItem(
            icon: Icons.local_fire_department,
            iconColor: Colors.orange,
            value: '$streak',
            label: '일',
            compact: compact,
          ),
          const SizedBox(width: 12),

          // XP
          _StatItem(
            icon: Icons.star,
            iconColor: Colors.amber,
            value: '$xp',
            label: 'XP',
            compact: compact,
          ),
          const SizedBox(width: 12),

          // Gems
          _StatItem(
            icon: Icons.diamond,
            iconColor: Colors.cyanAccent,
            value: '$gems',
            label: '',
            compact: compact,
          ),

          // Middle content (e.g. category tabs between XP/Gems and the right edge)
          if (middle != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: middle!,
            ),
            const SizedBox(width: 8),
          ] else ...[
            const Spacer(),
          ],

        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.compact,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: scaled(context, compact ? 18 : 20)),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: scaledFont(context, compact ? 13 : 14),
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: scaledFont(context, compact ? 10 : 11),
            ),
          ),
        ],
      ],
    );
  }
}
