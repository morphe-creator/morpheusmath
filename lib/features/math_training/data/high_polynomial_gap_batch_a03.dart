import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart'
    show MathGapItem;
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a02.dart'
    show mixMathGapA02;
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const mathGapA03Id = 'CM1-POLY-20261220-A03';
const mathGapA03Enabled = true;
const disabledMathGapA03Types = <String>{};

const mathGapA03Items = <MathGapItem>[
  MathGapItem(
    id: '$mathGapA03Id-SUM-01',
    levelId: 'H-POLY-24',
    typeId: 'IDENTITY-THREE-CUBE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 a, b, c에 대하여 a + b + c = 6, ab + bc + ca = 11, abc = 6일 때, a³ + b³ + c³의 값은?\n1. 18\n2. 36\n3. 54\n4. 72',
      answer: '2',
      explanation:
          'a² + b² + c² − ab − bc − ca = 6² − 3 × 11 = 3.\n따라서 a³ + b³ + c³ = 6 × 3 + 3 × 6 = 36.',
      hint: '세 수의 세제곱 합에서 3abc를 뺀 식의 곱셈공식을 떠올려.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA03Id-SUM-02',
    levelId: 'H-POLY-24',
    typeId: 'IDENTITY-THREE-CUBE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 a, b, c에 대하여 a + b + c = 5, ab + bc + ca = 2, abc = −8일 때, a³ + b³ + c³의 값은?\n1. 95\n2. 119\n3. 71\n4. 81',
      answer: '3',
      explanation:
          'a² + b² + c² − ab − bc − ca = 5² − 3 × 2 = 19.\n따라서 a³ + b³ + c³ = 5 × 19 + 3 × (−8) = 71.',
      hint: '세 수의 세제곱 합에서 3abc를 뺀 식의 곱셈공식을 떠올려.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA03Id-SUM-03',
    levelId: 'H-POLY-24',
    typeId: 'IDENTITY-THREE-CUBE-VALUE',
    difficulty: '응용',
    problem: MathProblem(
      question:
          '실수 a, b, c에 대하여 a + b + c = 3, a² + b² + c² = 21, abc = −8일 때, a³ + b³ + c³의 값은?\n1. 57\n2. 39\n3. 81\n4. 33',
      answer: '1',
      explanation:
          '(a + b + c)²에서 제곱의 합을 빼면 2(ab + bc + ca) = 9 − 21 = −12.\n따라서 ab + bc + ca = −6이고, a³ + b³ + c³ = 3 × (21 − (−6)) + 3 × (−8) = 57.',
      hint: '세 수의 세제곱 합에서 3abc를 뺀 식의 곱셈공식을 떠올려.',
      horizontalLayout: true,
    ),
  ),
];

List<MathProblem> mixMathGapA03(String levelId, List<MathProblem> base) =>
    mixMathGapA02(
      levelId,
      base,
      items: mathGapA03Items,
      enabled: mathGapA03Enabled,
      disabledTypes: disabledMathGapA03Types,
    );
