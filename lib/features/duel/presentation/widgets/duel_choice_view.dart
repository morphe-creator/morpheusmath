import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';

/// 과목별 연습 화면과 같은 보기 모양.
enum DuelChoiceStyle {
  /// 수학·영문법 해석: 연습의 [QuizChoicePanel](①②③④ + 수식 조판, 2열).
  quizPanel,

  /// 과학·국어·역사: 연습 책(SciencePracticeBook)의 보기 칸.
  practiceBook,
}

/// 대결 객관식 보기. 탭은 선택만 하고, 확인 뒤에 정답(초록)·고른 오답(빨강)을 보여 준다.
class DuelChoiceView extends StatelessWidget {
  const DuelChoiceView({
    super.key,
    required this.options,
    required this.correctIndex,
    required this.style,
    required this.selected,
    required this.answered,
    required this.onSelect,
    this.dense = false,
  });

  final List<String> options;
  final int correctIndex;
  final DuelChoiceStyle style;

  /// 폰 가로에서 자료가 오른쪽에 있을 때. 보기 칸을 낮춰 스크롤 없이 다 보이게 한다.
  final bool dense;

  /// 0부터.
  final int? selected;
  final bool answered;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    if (style == DuelChoiceStyle.quizPanel) {
      return QuizChoicePanel(
        optionCount: options.length.clamp(1, 10),
        options: options,
        enabled: !answered && onSelect != null,
        selected: selected == null ? null : selected! + 1,
        answered: answered,
        isCorrect: answered && selected == correctIndex,
        correctIndex: correctIndex + 1,
        useGridLayout:
            options.length == 4 ||
            options.length == 5 ||
            options.length == 6,
        textScale: 1.15,
        onSelected: (oneBased) => onSelect?.call(oneBased - 1),
      );
    }
    return _PracticeBookChoices(
      options: options,
      correctIndex: correctIndex,
      selected: selected,
      answered: answered,
      onSelect: onSelect,
      dense: dense,
    );
  }
}

/// science_practice_book.dart `_ChoiceList`와 같은 규칙:
/// 보기 4개가 모두 10자 이하면 2×2, 아니면 한 줄에 하나.
class _PracticeBookChoices extends StatelessWidget {
  const _PracticeBookChoices({
    required this.options,
    required this.correctIndex,
    required this.selected,
    required this.answered,
    required this.onSelect,
    this.dense = false,
  });

  final List<String> options;
  final int correctIndex;
  final int? selected;
  final bool answered;
  final ValueChanged<int>? onSelect;
  final bool dense;

  bool get _grid => options.length == 4 && options.every((c) => c.length <= 10);

  @override
  Widget build(BuildContext context) {
    Widget tile(int i) => _ChoiceTile(
      index: i,
      text: options[i],
      selected: selected == i,
      answered: answered,
      correct: i == correctIndex,
      onTap: answered || onSelect == null ? null : () => onSelect!(i),
      compact: _grid,
      dense: dense,
    );
    if (!_grid) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < options.length; i++) tile(i)],
      );
    }
    final gap = scaledSpacing(context, 8);
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: tile(0)),
            SizedBox(width: gap),
            Expanded(child: tile(1)),
          ],
        ),
        Row(
          children: [
            Expanded(child: tile(2)),
            SizedBox(width: gap),
            Expanded(child: tile(3)),
          ],
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.index,
    required this.text,
    required this.selected,
    required this.answered,
    required this.correct,
    required this.onTap,
    this.compact = false,
    this.dense = false,
  });

  final int index;
  final String text;
  final bool selected;
  final bool answered;
  final bool correct;
  final VoidCallback? onTap;
  final bool compact;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    Color border = Colors.white24;
    Color fill = Colors.white.withValues(alpha: 0.04);
    if (answered && correct) {
      border = const Color(0xFF81C784);
      fill = const Color(0xFF1B5E20).withValues(alpha: 0.45);
    } else if (answered && selected && !correct) {
      border = const Color(0xFFE57373);
      fill = const Color(0xFFB71C1C).withValues(alpha: 0.35);
    } else if (selected) {
      border = const Color(0xFFFFF59D);
      fill = Colors.white.withValues(alpha: 0.12);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, dense ? 4 : 6)),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            alignment: compact ? Alignment.center : Alignment.centerLeft,
            padding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 10),
              vertical: scaledSpacing(context, dense ? 5 : (compact ? 12 : 9)),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Text(
              compact ? text : '${index + 1}. $text',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: scaledFont(context, dense ? 13 : 15),
                height: dense ? 1.2 : 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
