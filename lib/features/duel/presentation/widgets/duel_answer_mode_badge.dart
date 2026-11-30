import 'package:flutter/material.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';

/// 방의 답하기 방식 배지(「필기 입력」). 객관식 방은 아무것도 그리지 않는다.
///
/// 대기실 위쪽 막대와 대전 중 머리줄이 같이 쓴다. 금색 테두리·검은 바탕으로
/// 대기실 무대의 제목 알약과 같은 모양이다.
class DuelAnswerModeBadge extends StatelessWidget {
  const DuelAnswerModeBadge({
    super.key,
    required this.mode,
    this.compact = false,
    this.height,
  });

  final DuelAnswerMode mode;
  final bool compact;

  /// 주어지면 이 높이의 알약으로 그린다(제목 알약과 높이를 맞출 때).
  final double? height;

  /// 배지를 그리는 방식인지.
  static bool shows(DuelAnswerMode mode) => mode.isHandwriting;

  @override
  Widget build(BuildContext context) {
    if (!shows(mode)) return const SizedBox.shrink();
    final h = height ?? (compact ? 26.0 : 32.0);
    return Container(
      key: const Key('duel-answer-mode-badge'),
      height: h,
      padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3A2A0C).withValues(alpha: 0.92),
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(h / 2),
        border: Border.all(color: DuelTheme.gold, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: DuelTheme.gold.withValues(alpha: 0.28),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.draw_outlined,
            size: compact ? 14 : 17,
            color: DuelTheme.gold,
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            mode.labelKo,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: DuelTheme.gold,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 12 : 14,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
