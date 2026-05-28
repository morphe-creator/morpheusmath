import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sequenceA1dHint,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: scaledFont(context, 12),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Row(
          children: [
            _FieldSlot(
              label: l10n.sequenceA1dFieldA1,
              value: input.a1,
              selected: input.active == SequenceA1dField.a1,
              enabled: enabled,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expectedA1 : null,
              onTap: () => onFieldSelected(SequenceA1dField.a1),
            ),
            SizedBox(width: scaledSpacing(context, 12)),
            _FieldSlot(
              label: l10n.sequenceA1dFieldD,
              value: input.d,
              selected: input.active == SequenceA1dField.d,
              enabled: enabled && input.a1.isNotEmpty,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expectedD : null,
              onTap: input.a1.isEmpty
                  ? null
                  : () => onFieldSelected(SequenceA1dField.d),
            ),
          ],
        ),
      ],
    );
  }
}

class _FieldSlot extends StatelessWidget {
  const _FieldSlot({
    required this.label,
    required this.value,
    required this.selected,
    required this.enabled,
    required this.answered,
    required this.isCorrect,
    this.showExpected,
    this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final bool enabled;
  final bool answered;
  final bool isCorrect;
  final String? showExpected;
  final VoidCallback? onTap;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: scaledFont(context, 11),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: scaledSpacing(context, 2)),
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
        ),
      ),
    );
  }
}
