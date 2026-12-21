import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart'
    show MathGapItem;
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a02.dart'
    show mixMathGapA02;
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const mathGapA05Id = 'CM1-POLY-20261220-A05';
const mathGapA05Enabled = true;
const disabledMathGapA05Types = <String>{};

const mathGapA05Items = <MathGapItem>[
  MathGapItem(
    id: '$mathGapA05Id-SUB-01',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-SUBSTITUTE-QUADRATIC',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '(x² + 2x)(x² + 2x + 9) + 14 = (x² + 2x + a)(x² + 2x + b)가 항등식이고 a ≤ b일 때, b의 값은?',
      answer: '7',
      hint: '두 괄호에 반복되는 x² + 2x를 한 문자로 놓아 봐.',
      explanation:
          'T = x² + 2x로 놓으면 왼쪽은 T(T + 9) + 14 = T² + 9T + 14야.\n합이 9이고 곱이 14인 두 수는 2와 7이므로 (T + 2)(T + 7)이야. a ≤ b이므로 b = 7.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA05Id-SUB-02',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-SUBSTITUTE-QUADRATIC',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '(x² − 4x + 1)(x² − 4x − 8) + 20 = (x² − 4x + a)(x² − 4x + b)가 항등식이고 a ≤ b일 때, a의 값은?',
      answer: '-4',
      hint: '반복되는 x² − 4x를 T로 놓고, +20은 괄호 밖에 남겨.',
      explanation:
          'T = x² − 4x로 놓으면 (T + 1)(T − 8) + 20 = T² − 7T + 12야.\n합이 −7이고 곱이 12인 두 수는 −4, −3이므로 (T − 4)(T − 3)이야. a ≤ b이므로 a = −4.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA05Id-SUB-03',
    levelId: 'H-POLY-10',
    typeId: 'FACTOR-SUBSTITUTE-QUADRATIC',
    difficulty: '응용',
    problem: MathProblem(
      question:
          '(x − 3)(x − 1)(x + 4)(x + 6) + 33 = (x² + 3x + a)(x² + 3x + b)가 항등식이고 a ≤ b일 때, b의 값은?',
      answer: '-7',
      hint: '두 괄호씩 곱할 때 x의 계수가 둘 다 3이 되도록 짝을 골라 보자.',
      explanation:
          '(x − 3)(x + 6) = x² + 3x − 18, (x − 1)(x + 4) = x² + 3x − 4야.\nT = x² + 3x로 놓으면 (T − 18)(T − 4) + 33 = T² − 22T + 105.\n(T − 15)(T − 7)이므로 a ≤ b에서 b = −7.',
      horizontalLayout: true,
    ),
  ),
];

List<MathProblem> mixMathGapA05(String levelId, List<MathProblem> base) =>
    mixMathGapA02(
      levelId,
      base,
      items: mathGapA05Items,
      enabled: mathGapA05Enabled,
      disabledTypes: disabledMathGapA05Types,
    );
