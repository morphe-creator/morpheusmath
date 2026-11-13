import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// a₁ · d 입력 — 정사각형 칸 탭으로 선택 후 키패드 입력 (엔터/순차 확정 없음)
class SequenceA1dInputPanel extends StatelessWidget {
  const SequenceA1dInputPanel({
    super.key,
    required this.input,
    required this.enabled,
    required this.onFieldSelected,
    this.answered = false,
    this.isCorrect = false,
    this.expectedA1,
    this.expectedD,
  });

  final SequenceA1dAnswerInput input;
  final bool enabled;
  final ValueChanged<SequenceA1dField> onFieldSelected;
  final bool answered;
  final bool isCorrect;
  final String? expectedA1;
  final String? expectedD;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final side = scaledSpacing(context, 72).clamp(56.0, 88.0);
    final gap = scaledSpacing(context, 14);
    final firstLabel =
        input.isComplexReImMode ? '실수부' : l10n.sequenceA1dFieldA1;
    final secondLabel = input.isComplexReImMode
        ? '허수부'
        : (input.isRatioMode ? 'r (공비)' : l10n.sequenceA1dFieldD);

    return Row(
      children: [
        _SquareField(
          size: side,
          label: firstLabel,
          value: input.a1,
          selected: input.active == SequenceA1dField.a1,
          enabled: enabled,
          answered: answered,
          fieldCorrect: expectedA1 != null && input.a1 == expectedA1,
          showExpected:
              answered && !isCorrect && expectedA1 != null && input.a1 != expectedA1
                  ? expectedA1
                  : null,
          onTap: () => onFieldSelected(SequenceA1dField.a1),
        ),
        SizedBox(width: gap),
        _SquareField(
          size: side,
          label: secondLabel,
          value: input.d,
          selected: input.active == SequenceA1dField.d,
          enabled: enabled,
          answered: answered,
          fieldCorrect: expectedD != null && input.d == expectedD,
          showExpected:
              answered && !isCorrect && expectedD != null && input.d != expectedD
                  ? expectedD
                  : null,
          onTap: () => onFieldSelected(SequenceA1dField.d),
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
      crossAxisAlignment: CrossAxisAlignment.center,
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
                      color:
                          value.isEmpty ? Colors.white38 : Colors.amberAccent,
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
