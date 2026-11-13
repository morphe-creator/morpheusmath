import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';

/// 단색(또는 만능 무지개) 별 잔액 `★ ×n`
class StarCountBadge extends StatelessWidget {
  const StarCountBadge({
    super.key,
    required this.count,
    this.compact = false,
    this.onTap,
    this.iconColor = Colors.amberAccent,
    this.kind,
  });

  final int count;
  final bool compact;
  final VoidCallback? onTap;
  final Color iconColor;
  final StarKind? kind;

  @override
  Widget build(BuildContext context) {
    final color = kind?.color ?? iconColor;
    final iconSize = scaled(context, compact ? 18 : 20);
    final fontSize = scaledFont(context, compact ? 13 : 14);
    final isOmni = kind?.isOmni ?? false;

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isOmni)
          RainbowStarIcon(size: iconSize)
        else
          Icon(Icons.star_rounded, color: color, size: iconSize),
        Text(
          '×$count',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      ],
    );

    if (onTap == null) return child;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: child,
      ),
    );
  }
}

/// 3색 별 잔액을 한 줄로 표시 (탭 → 상점).
class MultiStarBalanceBadge extends StatelessWidget {
  const MultiStarBalanceBadge({
    super.key,
    required this.red,
    required this.blue,
    required this.yellow,
    this.compact = false,
    this.onTap,
    this.showRed = true,
    this.showBlue = true,
    this.showYellow = true,
  });

  final int red;
  final int blue;
  final int yellow;
  final bool compact;
  final VoidCallback? onTap;
  final bool showRed;
  final bool showBlue;
  final bool showYellow;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    if (showRed) {
      items.add(StarCountBadge(
        count: red,
        compact: compact,
        kind: StarKind.red,
      ));
    }
    if (showBlue) {
      if (items.isNotEmpty) items.add(SizedBox(width: compact ? 6 : 8));
      items.add(StarCountBadge(
        count: blue,
        compact: compact,
        kind: StarKind.blue,
      ));
    }
    if (showYellow) {
      if (items.isNotEmpty) items.add(SizedBox(width: compact ? 6 : 8));
      items.add(StarCountBadge(
        count: yellow,
        compact: compact,
        kind: StarKind.yellow,
      ));
    }

    final row = Row(mainAxisSize: MainAxisSize.min, children: items);
    if (onTap == null) return row;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: row,
      ),
    );
  }
}
