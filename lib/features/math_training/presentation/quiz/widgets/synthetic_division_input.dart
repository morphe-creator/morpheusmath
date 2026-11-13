import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/synthetic_division_answer.dart';

/// 조립제법 과정 숫자 — 정사각 칸 순차 입력
class SyntheticDivisionInputPanel extends StatelessWidget {
  const SyntheticDivisionInputPanel({
    super.key,
    required this.input,
    required this.enabled,
    required this.onFieldSelected,
    this.answered = false,
    this.isCorrect = false,
    this.expected,
    this.labels,
  });

  final SyntheticDivisionAnswerInput input;
  final bool enabled;
  final ValueChanged<int> onFieldSelected;
  final bool answered;
  final bool isCorrect;
  final List<int>? expected;
  final List<String>? labels;

  @override
  Widget build(BuildContext context) {
    final n = input.slotCount;
    if (n == 0) return const SizedBox.shrink();
    final side = scaledSpacing(context, 56).clamp(48.0, 72.0);
    final gap = scaledSpacing(context, 8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '순서대로 입력 (m → n 또는 과정 칸)',
          style: TextStyle(
            color: Colors.white60,
            fontSize: scaledFont(context, 11),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < n; i++)
              _SquareField(
                size: side,
                label: (labels != null && i < labels!.length)
                    ? labels![i]
                    : '□${i + 1}',
                value: input.slots[i],
                selected: input.activeIndex == i,
                enabled: enabled,
                answered: answered,
                fieldCorrect: expected != null &&
                    i < expected!.length &&
                    int.tryParse(input.slots[i]) == expected![i],
                showExpected: answered &&
                        !isCorrect &&
                        expected != null &&
                        i < expected!.length &&
                        int.tryParse(input.slots[i]) != expected![i]
                    ? '${expected![i]}'
                    : null,
                onTap: () => onFieldSelected(i),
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
          style: TextStyle(
            color: Colors.white60,
            fontSize: scaledFont(context, 10),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 3)),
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      display,
                      style: TextStyle(
                        color: value.isEmpty
                            ? Colors.white38
                            : Colors.amberAccent,
                        fontSize: scaledFont(context, 20),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showExpected != null)
                    Text(
                      '→$showExpected',
                      style: TextStyle(
                        color: Colors.lightGreenAccent,
                        fontSize: scaledFont(context, 9),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
