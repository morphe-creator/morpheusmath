import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart'
    show MathGapItem;
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const mathGapA06Id = 'CM1-POLY-20261220-A06';
const mathGapA06Enabled = true;
const disabledMathGapA06Types = <String>{};

const mathGapA06Items = <MathGapItem>[
  MathGapItem(
    id: '$mathGapA06Id-SQUARE-01',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-PERFECT-SQUARE-CONSTANT',
    difficulty: '표준',
    problem: MathProblem(
      question: 'x(x − 2)(x + 4)(x + 6) + k가 x에 대한 이차식의 제곱이 될 때, 실수 k의 값은?',
      answer: '36',
      hint: 'x(x + 4)와 (x − 2)(x + 6)을 짝지어 봐.',
      explanation:
          'T = x² + 4x로 놓으면 주어진 식은 T(T − 12) + k = T² − 12T + 0 + k야.\nT의 계수가 −12이므로 제곱하는 괄호는 T − 6. 상수항을 맞추면 0 + k = 36이어서 k = 36이야.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA06Id-SQUARE-02',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-PERFECT-SQUARE-CONSTANT',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '(x − 4)(x − 2)(x + 6)(x + 8) + k가 x에 대한 이차식의 제곱이 될 때, 실수 k의 값은?',
      answer: '100',
      hint: '두 쌍의 x의 계수가 모두 4가 되도록 괄호를 짝지어.',
      explanation:
          'T = x² + 4x로 놓으면 주어진 식은 (T − 32)(T − 12) + k = T² − 44T + 384 + k야.\nT의 계수가 −44이므로 제곱하는 괄호는 T − 22. 상수항을 맞추면 384 + k = 484이어서 k = 100이야.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA06Id-SQUARE-03',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-PERFECT-SQUARE-CONSTANT',
    difficulty: '응용',
    problem: MathProblem(
      question:
          '(x − 8)(x − 4)(x + 2)(x + 6) + k가 x에 대한 이차식의 제곱이 될 때, 실수 k의 값은?',
      answer: '400',
      hint: '네 괄호를 두 개씩 묶어 같은 이차식이 반복되게 해 봐.',
      explanation:
          'T = x² − 2x로 놓으면 주어진 식은 (T − 48)(T − 8) + k = T² − 56T + 384 + k야.\nT의 계수가 −56이므로 제곱하는 괄호는 T − 28. 상수항을 맞추면 384 + k = 784이어서 k = 400이야.',
      horizontalLayout: true,
    ),
  ),
];

/// A05 uses positions 3, 8 and 13 (one-based); A06 never replaces those.
List<MathProblem> mixMathGapA06(
  String levelId,
  List<MathProblem> base, {
  bool enabled = mathGapA06Enabled,
  Set<String> disabledTypes = disabledMathGapA06Types,
  List<MathGapItem> items = mathGapA06Items,
}) {
  if (!enabled || base.length < 4) return base;
  final eligible = items
      .where(
        (i) =>
            i.enabled &&
            i.levelId == levelId &&
            !disabledTypes.contains(i.typeId),
      )
      .take(3)
      .toList(growable: false);
  if (eligible.isEmpty) return base;
  final mixed = [...base];
  for (var i = 0; i < eligible.length; i++) {
    final index = 3 + 5 * i;
    if (index >= mixed.length) break;
    mixed[index] = eligible[i].problem;
  }
  return mixed;
}
