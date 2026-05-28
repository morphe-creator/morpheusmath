import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class SequenceSumEvenInputPanel extends StatelessWidget {
  const SequenceSumEvenInputPanel({
    super.key,
    required this.input,
    required this.expected,
    required this.enabled,
    required this.onFieldSelected,
    this.answered = false,
    this.isCorrect = false,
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
    final endsOk = input.ends == expected.ends;
    final pairsOk = endsOk && input.pairs == expected.pairs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sequenceSumEvenHint,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: scaledFont(context, 12),
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Wrap(
          spacing: scaledSpacing(context, 8),
          runSpacing: scaledSpacing(context, 8),
          children: [
            _FieldSlot(
              label: l10n.sequenceSumEvenFieldEnds,
              value: input.ends,
              selected: input.active == SequenceSumEvenField.ends,
              enabled: enabled,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expected.ends : null,
              onTap: () => onFieldSelected(SequenceSumEvenField.ends),
            ),
            Text(
              '×',
              style: TextStyle(
                color: Colors.white54,
                fontSize: scaledFont(context, 18),
                fontWeight: FontWeight.bold,
              ),
            ),
            _FieldSlot(
              label: l10n.sequenceSumEvenFieldPairs,
              value: input.pairs,
              selected: input.active == SequenceSumEvenField.pairs,
              enabled: enabled && endsOk,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expected.pairs : null,
              onTap: endsOk
                  ? () => onFieldSelected(SequenceSumEvenField.pairs)
                  : null,
            ),
            Text(
              '=',
              style: TextStyle(
                color: Colors.white54,
                fontSize: scaledFont(context, 18),
                fontWeight: FontWeight.bold,
              ),
            ),
            _FieldSlot(
              label: l10n.sequenceSumEvenFieldTotal,
              value: input.sum,
              selected: input.active == SequenceSumEvenField.sum,
              enabled: enabled && pairsOk,
              answered: answered,
              isCorrect: isCorrect,
              showExpected: answered && !isCorrect ? expected.sum : null,
              onTap: pairsOk
                  ? () => onFieldSelected(SequenceSumEvenField.sum)
                  : null,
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
            horizontal: scaledSpacing(context, 8),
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
                  fontSize: scaledFont(context, 10),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: scaledSpacing(context, 2)),
              Text(
                display,
                style: TextStyle(
                  color: value.isEmpty ? Colors.white38 : Colors.amberAccent,
                  fontSize: scaledFont(context, 17),
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (showExpected != null) ...[
                SizedBox(height: scaledSpacing(context, 2)),
                Text(
                  showExpected!,
                  style: TextStyle(
                    color: Colors.lightGreenAccent.withValues(alpha: 0.9),
                    fontSize: scaledFont(context, 10),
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
