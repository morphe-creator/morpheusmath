import 'package:flutter/material.dart';

/// 문제 번호 칩. 미풀이·현재·맞음·틀림을 보여 주고 누르면 이동한다.
class KoreanQuizQuestionChips extends StatelessWidget {
  const KoreanQuizQuestionChips({
    super.key,
    required this.total,
    required this.currentIndex,
    required this.answered,
    required this.correct,
    required this.onSelect,
    this.revealCorrectness = true,
    this.marked,
  });

  final int total;
  final int currentIndex;
  final List<bool> answered;
  final List<bool> correct;
  final ValueChanged<int> onSelect;

  /// false면 맞음·틀림 색을 숨기고, 고른 문항만 표시한다 (실전 채점 전).
  final bool revealCorrectness;
  final List<bool>? marked;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < total; i++)
          _ChipButton(
            number: i + 1,
            selected: i == currentIndex,
            answered: i < answered.length && answered[i],
            isCorrect: i < correct.length && correct[i],
            revealCorrectness: revealCorrectness,
            marked: marked != null && i < marked!.length && marked![i],
            onTap: () => onSelect(i),
          ),
      ],
    );
  }
}

class _ChipButton extends StatelessWidget {
  const _ChipButton({
    required this.number,
    required this.selected,
    required this.answered,
    required this.isCorrect,
    required this.revealCorrectness,
    required this.marked,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final bool answered;
  final bool isCorrect;
  final bool revealCorrectness;
  final bool marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color border;
    final Color fill;
    final Color text;
    if (revealCorrectness && answered && isCorrect) {
      border = Colors.greenAccent;
      fill = Colors.green.withValues(alpha: selected ? 0.45 : 0.22);
      text = Colors.greenAccent;
    } else if (revealCorrectness && answered && !isCorrect) {
      border = Colors.redAccent;
      fill = Colors.red.withValues(alpha: selected ? 0.4 : 0.2);
      text = Colors.redAccent;
    } else if (selected) {
      border = Colors.amberAccent;
      fill = Colors.amber.withValues(alpha: 0.28);
      text = Colors.amberAccent;
    } else if (!revealCorrectness && marked) {
      border = const Color(0xFF4FC3F7);
      fill = const Color(0xFF4FC3F7).withValues(alpha: 0.22);
      text = const Color(0xFF4FC3F7);
    } else {
      border = Colors.white24;
      fill = Colors.white.withValues(alpha: 0.06);
      text = Colors.white70;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 32,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: selected ? 1.6 : 1),
          ),
          child: Text(
            '$number',
            style: TextStyle(
              color: text,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
