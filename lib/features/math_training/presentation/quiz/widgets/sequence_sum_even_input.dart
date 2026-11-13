import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 등차수열의합1 — 처음+마지막 · 같은 합 개수 · 수열의 합
/// 정사각형 칸을 탭해 선택 후 키패드로 입력 (엔터/순차 확정 없음)
class SequenceSumEvenInputPanel extends StatelessWidget {
  const SequenceSumEvenInputPanel({
    super.key,
    required this.input,
    required this.expected,
    required this.enabled,
    required this.onFieldSelected,
    this.answered = false,
    this.isCorrect = false, // 호환용 (칸별 정오 표시는 fieldCorrect)
  });

  final SequenceSumEvenAnswerInput input;
  final SumEvenExpected expected;
  final bool enabled;
  final ValueChanged<SequenceSumEvenField> onFieldSelected;
  final bool answered;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gap = scaledSpacing(context, 10);
    final side = scaledSpacing(context, 72).clamp(56.0, 88.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _SquareField(
              size: side,
              label: l10n.sequenceSumEvenFieldEnds,
              value: input.ends,
              selected: input.active == SequenceSumEvenField.ends,
              enabled: enabled,
              answered: answered,
              fieldCorrect: input.ends == expected.ends,
              showExpected:
                  answered && input.ends != expected.ends ? expected.ends : null,
              onTap: () => onFieldSelected(SequenceSumEvenField.ends),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: gap * 0.4),
              child: Text(
                '×',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: scaledFont(context, 22),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _SquareField(
              size: side,
              label: l10n.sequenceSumEvenFieldPairs,
              value: input.pairs,
              selected: input.active == SequenceSumEvenField.pairs,
              enabled: enabled,
              answered: answered,
              fieldCorrect: input.pairs == expected.pairs,
              showExpected: answered && input.pairs != expected.pairs
                  ? expected.pairs
                  : null,
              onTap: () => onFieldSelected(SequenceSumEvenField.pairs),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: gap * 0.4),
              child: Text(
                '=',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: scaledFont(context, 22),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _SquareField(
              size: side,
              label: l10n.sequenceSumEvenFieldTotal,
              value: input.sum,
              selected: input.active == SequenceSumEvenField.sum,
              enabled: enabled,
              answered: answered,
              fieldCorrect: input.sum == expected.sum,
              showExpected:
                  answered && input.sum != expected.sum ? expected.sum : null,
              onTap: () => onFieldSelected(SequenceSumEvenField.sum),
            ),
          ],
        ),
      ],
    );
  }
}

class _SquareField extends StatelessWidget {
  const _SquareField({
    required this.size,
    required this.label,
    required this.value,
    required this.selected,
    required this.enabled,
    required this.answered,
    required this.fieldCorrect,
    this.showExpected,
    this.onTap,
  });

  final double size;
  final String label;
  final String value;
  final bool selected;
  final bool enabled;
  final bool answered;
  final bool fieldCorrect;
  final String? showExpected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final display = value.isEmpty ? '?' : value;
    Color borderColor = Colors.white24;
    if (selected && enabled) {
      borderColor = Colors.amber;
    } else if (answered) {
      borderColor =
          fieldCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white60,
            fontSize: scaledFont(context, 10),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 4)),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.amber.withValues(alpha: 0.14)
                    : Colors.black38,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: borderColor,
                  width: selected ? 2.5 : 1.5,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    display,
                    style: TextStyle(
                      color: value.isEmpty
                          ? Colors.white38
                          : Colors.amberAccent,
                      fontSize: scaledFont(context, 22),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showExpected != null) ...[
          SizedBox(height: scaledSpacing(context, 3)),
          Text(
            showExpected!,
            style: TextStyle(
              color: Colors.lightGreenAccent.withValues(alpha: 0.95),
              fontSize: scaledFont(context, 11),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
