import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';

/// 객관식 번호 선택 (1~N)
///
/// 그리드 모드: 원문자(①②…) + 정답을 **한 줄**에 붙여 공간 절약.
/// 5지선다 → 3행×2열 (마지막 칸 비움).
class QuizChoicePanel extends StatelessWidget {
  const QuizChoicePanel({
    super.key,
    required this.optionCount,
    required this.enabled,
    required this.onSelected,
    this.options,
    this.textScale = 1.0,
    this.answered = false,
    this.isCorrect = false,
    this.correctIndex,
    this.selected,
    this.useGridLayout = false,
  });

  final int optionCount;
  final bool enabled;
  final ValueChanged<int> onSelected;
  final List<String>? options;
  final double textScale;
  final bool answered;
  final bool isCorrect;
  final int? correctIndex;
  final int? selected;
  final bool useGridLayout;

  /// ① ② ③ ④ ⑤ ⑥ ⑦ ⑧ ⑨ ⑩
  static const _circled = [
    '①',
    '②',
    '③',
    '④',
    '⑤',
    '⑥',
    '⑦',
    '⑧',
    '⑨',
    '⑩',
  ];

  static bool _isSentenceOption(String raw) {
    final t = raw.trim();
    if (t.length < 10) return false;
    return RegExp(r'[가-힣]').hasMatch(t);
  }

  static String circledIndex(int oneBased) {
    if (oneBased >= 1 && oneBased <= _circled.length) {
      return _circled[oneBased - 1];
    }
    return '$oneBased.';
  }

  @override
  Widget build(BuildContext context) {
    final labels = options ?? List.generate(optionCount, (i) => '${i + 1}');
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final verticalPad = scaledSpacing(context, compact ? 4 : 6);
    final horizontalPad = scaledSpacing(context, compact ? 8 : 10);
    final optionGap = scaledSpacing(context, compact ? 4 : 5);
    final optionFont = scaledFont(context, compact ? 12.5 : 13.5) * textScale;
    final indexFont = scaledFont(context, compact ? 13.5 : 14.5) * textScale;

    // 짧은 보기만 2열. 문장형 보기는 4행(세로)로 읽어지게.
    final sentenceOptions = labels.any(_isSentenceOption);
    final gridMode = useGridLayout &&
        !sentenceOptions &&
        (labels.length == 4 || labels.length == 5 || labels.length == 6);
    final cols = 2;

    Widget buildOption(int i) {
      final index = i + 1;
      final showCorrect = answered && correctIndex == index;
      final showWrong = answered && !isCorrect && selected == index;
      final selectedNow = selected == index;
      final bg = showCorrect
          ? Colors.lightGreenAccent.withValues(alpha: 0.35)
          : showWrong
              ? Colors.redAccent.withValues(alpha: 0.24)
              : selectedNow
                  ? Colors.lightGreenAccent.withValues(alpha: 0.24)
                  : Colors.white.withValues(alpha: 0.10);
      final border = showCorrect
          ? Colors.lightGreenAccent
          : showWrong
              ? Colors.redAccent
              : selectedNow
                  ? Colors.lightGreenAccent
                  : Colors.white30;

      // 원문자 + 정답 인라인 (줄넘김 없음)
      // Align: Expanded가 분수 가로선을 칸 전체 폭으로 늘리지 않도록
      final mark = circledIndex(index);
      return StarBurstButton(
        scale: ButtonScale.small,
        onPressed: enabled ? () => onSelected(index) : null,
        backgroundColor: bg,
        borderColor: border,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPad,
          vertical: verticalPad,
        ),
        child: Row(
          children: [
            Text(
              mark,
              style: TextStyle(
                fontSize: indexFont,
                fontWeight: FontWeight.bold,
                color: Colors.amberAccent,
                height: 1.1,
              ),
            ),
            SizedBox(width: scaledSpacing(context, compact ? 4 : 6)),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _optionLabel(
                  context,
                  labels[i],
                  optionFont,
                  centered: false,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (gridMode) {
      final rows = <Widget>[];
      for (var r = 0; r < labels.length; r += cols) {
        final cells = <Widget>[];
        for (var c = 0; c < cols; c++) {
          final i = r + c;
          if (i < labels.length) {
            cells.add(Expanded(child: buildOption(i)));
          } else {
            cells.add(const Expanded(child: SizedBox.shrink()));
          }
          if (c + 1 < cols) cells.add(SizedBox(width: optionGap));
        }
        if (rows.isNotEmpty) rows.add(SizedBox(height: optionGap));
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: cells,
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          buildOption(i),
          if (i + 1 < labels.length) SizedBox(height: optionGap),
        ],
      ],
    );
  }

  Widget _optionLabel(
    BuildContext context,
    String label,
    double optionFont, {
    bool centered = false,
  }) {
    final style = TextStyle(
      fontSize: optionFont,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      height: 1.12,
    );
    final child = BoxAwareMathText(text: label, style: style);
    if (!centered) return child;
    return Align(alignment: Alignment.center, child: child);
  }
}
