import 'package:flutter/material.dart';

/// 과목 공용 O/X 입력: X를 고르면 문장에서 근거가 되는 구절을 선택한다.
/// 각 과목은 문항·채점·해설·진도를 소유하고 버튼과 선택 흐름만 공유한다.
class OxClauseChoices extends StatelessWidget {
  const OxClauseChoices({
    super.key,
    required this.prefix,
    required this.sentence,
    required this.clauses,
    required this.chooseClause,
    required this.canAnswer,
    required this.onTrue,
    required this.onFalse,
    required this.onClause,
    this.selectedAnswer,
    this.selectedClause,
  });

  final String prefix, sentence;
  final List<String> clauses;
  final bool chooseClause, canAnswer;
  final int? selectedAnswer, selectedClause;
  final VoidCallback onTrue, onFalse;
  final ValueChanged<int> onClause;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chooseClause) ...[
          const Text('문장에서 틀린 구절을 눌러 보세요.'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (var i = 0; i < clauses.length; i++)
                OutlinedButton(
                  key: ValueKey('$prefix-clause-$i'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: selectedClause == i
                        ? const Color(0xFFDCEBEF)
                        : null,
                  ),
                  onPressed: canAnswer ? () => onClause(i) : null,
                  child: Text(clauses[i], style: const TextStyle(fontSize: 19)),
                ),
            ],
          ),
        ] else
          Text(
            sentence,
            key: ValueKey('$prefix-sentence'),
            style: const TextStyle(
              fontSize: 20,
              height: 1.55,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (canAnswer) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                key: ValueKey('$prefix-true'),
                style: selectedAnswer == 0
                    ? FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDCEBEF),
                      )
                    : null,
                onPressed: onTrue,
                child: const Text('O · 맞아요'),
              ),
              FilledButton.tonal(
                key: ValueKey('$prefix-false'),
                style: selectedAnswer == 1
                    ? FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDCEBEF),
                      )
                    : null,
                onPressed: chooseClause ? null : onFalse,
                child: const Text('X · 틀려요'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
