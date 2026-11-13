import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사학습소 트리 노드. 사회학습소 노드와 같은 짜임으로
/// 별(위) → 개념·연습 버튼(가운데) → 단원명(아래) 순서로 쌓는다.
class HistoryTreeNode extends StatelessWidget {
  const HistoryTreeNode({
    super.key,
    required this.level,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
  });

  /// 노드 한 칸의 너비. 맵 간격은 이보다 넉넉하게 잡는다.
  static const double width = 112;

  /// 별 줄 높이 + 간격. 버튼 중심을 길 위에 두려고 맵에서 쓴다.
  static const double starRowHeight = 16;
  static const double starGap = 3;
  static const double buttonSize = 60;

  /// 노드 위쪽 끝에서 버튼 중심까지의 거리.
  static const double centerOffset = starRowHeight + starGap + buttonSize / 2;

  final ScienceLevel level;
  final bool unlocked;
  final bool isCurrent;

  /// 0~3. null이면 아직 풀지 않은 단원.
  final int? stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = !unlocked
        ? const Color(0xFF78909C)
        : level.isPractice
        ? const Color(0xFFFFB74D)
        : const Color(0xFF64B5F6);
    final icon = level.isPractice
        ? Icons.edit_note_rounded
        : Icons.menu_book_rounded;
    final earned = stars ?? 0;
    return SizedBox(
      key: ValueKey('history-node-${level.id}'),
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: starRowHeight,
            child: Row(
              key: ValueKey('history-node-stars-${level.id}'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < earned ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 15,
                    color: i < earned
                        ? const Color(0xFFFFD54F)
                        : Colors.white.withValues(alpha: unlocked ? 0.55 : 0.3),
                  ),
              ],
            ),
          ),
          const SizedBox(height: starGap),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('history-node-button-${level.id}'),
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: unlocked
                        ? [
                            accent.withValues(alpha: 0.95),
                            accent.withValues(alpha: 0.5),
                            const Color(0xFF1A140C),
                          ]
                        : const [Color(0xFF3A3530), Color(0xFF1A140C)],
                    stops: unlocked ? const [0.0, 0.55, 1.0] : const [0.0, 1.0],
                  ),
                  border: Border.all(
                    color: isCurrent
                        ? const Color(0xFFFFD54F)
                        : accent.withValues(alpha: unlocked ? 0.9 : 0.35),
                    width: isCurrent ? 3 : 2,
                  ),
                  boxShadow: [
                    if (isCurrent)
                      BoxShadow(
                        color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: unlocked
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, color: Colors.white, size: 18),
                              const SizedBox(height: 1),
                              Text(
                                level.kindLabelKo,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Icon(
                        Icons.lock_rounded,
                        color: Colors.white.withValues(alpha: 0.45),
                        size: 24,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            level.titleKo,
            key: ValueKey('history-node-title-${level.id}'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: unlocked
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              height: 1.25,
              shadows: const [Shadow(color: Colors.black87, blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }
}
