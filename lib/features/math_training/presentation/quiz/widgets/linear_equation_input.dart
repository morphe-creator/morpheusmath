import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class LinearEquationInputPanel extends StatelessWidget {
  const LinearEquationInputPanel({
    super.key,
    required this.input,
    required this.enabled,
    required this.onFieldSelected,
    this.answered = false,
    this.isCorrect = false,
    this.expectedM,
    this.expectedB,
  });

  final LinearEquationAnswerInput input;
  final bool enabled;
  final ValueChanged<LinearEquationField> onFieldSelected;
  final bool answered;
  final bool isCorrect;
  final String? expectedM;
  final String? expectedB;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.linearEquationInputHint,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: scaledFont(context, 12),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Wrap(
          spacing: scaledSpacing(context, 12),
          runSpacing: scaledSpacing(context, 8),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _FieldSlot(
              prefix: 'm =',
              value: input.m,
              selected: input.active == LinearEquationField.m,
              enabled: enabled,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expectedM : null,
              onTap: () => onFieldSelected(LinearEquationField.m),
            ),
            _FieldSlot(
              prefix: 'b =',
              value: input.b,
              selected: input.active == LinearEquationField.b,
              enabled: enabled,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expectedB : null,
              onTap: () => onFieldSelected(LinearEquationField.b),
            ),
          ],
        ),
      ],
    );
  }
}

class _FieldSlot extends StatelessWidget {
  const _FieldSlot({
    required this.prefix,
    required this.value,
    required this.selected,
    required this.enabled,
    required this.answered,
    required this.isCorrect,
    this.showExpected,
    required this.onTap,
  });

  final String prefix;
  final String value;
  final bool selected;
  final bool enabled;
  final bool answered;
  final bool isCorrect;
  final String? showExpected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final display = value.isEmpty ? '?' : value;
    Color borderColor = Colors.white24;
    if (selected && enabled) {
      borderColor = Colors.amber;
    } else if (answered) {
      borderColor = isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: scaledSpacing(context, 10),
            vertical: scaledSpacing(context, 6),
          ),
          decoration: BoxDecoration(
            color: selected
                ? Colors.amber.withValues(alpha: 0.12)
                : Colors.black26,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: selected ? 2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                prefix,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: scaledFont(context, 14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: scaledSpacing(context, 6)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    display,
                    style: TextStyle(
                      color: value.isEmpty ? Colors.white38 : Colors.amberAccent,
                      fontSize: scaledFont(context, 18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (showExpected != null) ...[
                    SizedBox(height: scaledSpacing(context, 2)),
                    Text(
                      showExpected!,
                      style: TextStyle(
                        color: Colors.lightGreenAccent.withValues(alpha: 0.9),
                        fontSize: scaledFont(context, 11),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
