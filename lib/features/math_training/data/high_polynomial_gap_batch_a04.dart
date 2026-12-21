import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart'
    show MathGapItem;
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a02.dart'
    show mixMathGapA02;
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const mathGapA04Id = 'CM1-POLY-20261220-A04';
const mathGapA04Enabled = true;
const disabledMathGapA04Types = <String>{};
const mathGapA04Items = <MathGapItem>[
  MathGapItem(
    id: '$mathGapA04Id-DIFF-01',
    levelId: 'H-POLY-27',
    typeId: 'FACTOR-TWO-VARIABLE-CUBES',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '8x³ − 125y³을 인수분해한 식은?\n1. (2x − 5y)(4x² − 10xy + 25y²)\n2. (2x − 5y)(4x² + 10xy + 25y²)\n3. (2x + 5y)(4x² − 10xy + 25y²)\n4. (2x − 5y)(4x² + 10xy − 25y²)',
      answer: '2',
      hint: '두 항을 각각 어떤 단항식의 세제곱으로 쓸 수 있을까?',
      explanation:
          '8x³ = (2x)³, 125y³ = (5y)³이야.\n두 세제곱의 차는 (A − B)(A² + AB + B²)로 바꿔.\nA = 2x, B = 5y를 넣으면 (2x − 5y)(4x² + 10xy + 25y²)야.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA04Id-SUM-01',
    levelId: 'H-POLY-27',
    typeId: 'FACTOR-TWO-VARIABLE-CUBES',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '27x³ + 64y³을 인수분해한 식은?\n1. (3x + 4y)(9x² + 12xy + 16y²)\n2. (3x − 4y)(9x² + 12xy + 16y²)\n3. (3x + 4y)(9x² − 12xy + 16y²)\n4. (3x + 4y)(9x² − 12xy − 16y²)',
      answer: '3',
      hint: '두 항을 각각 어떤 단항식의 세제곱으로 쓸 수 있을까?',
      explanation:
          '27x³ = (3x)³, 64y³ = (4y)³이야.\n합이면 일차인수는 더하고, 이차인수의 가운데는 빼야 섞인 항이 사라져.\n따라서 (3x + 4y)(9x² − 12xy + 16y²)야.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA04Id-COMMON-01',
    levelId: 'H-POLY-27',
    typeId: 'FACTOR-TWO-VARIABLE-CUBES',
    difficulty: '응용',
    problem: MathProblem(
      question:
          '54x³ − 16y³을 인수분해한 식은?\n1. 2(3x − 2y)(9x² + 6xy + 4y²)\n2. 2(3x − 2y)(9x² − 6xy + 4y²)\n3. (3x − 2y)(9x² + 6xy + 4y²)\n4. 2(3x + 2y)(9x² − 6xy + 4y²)',
      answer: '1',
      hint: '두 항의 계수에 공통인수가 있는지 먼저 봐.',
      explanation:
          '먼저 공통인수 2를 묶어 2(27x³ − 8y³)로 써.\n괄호 안의 두 항은 (3x)³과 (2y)³이야. 세제곱의 차 공식을 적용하면 2(3x − 2y)(9x² + 6xy + 4y²)가 돼.',
      horizontalLayout: true,
    ),
  ),
];

List<MathProblem> mixMathGapA04(String levelId, List<MathProblem> base) =>
    mixMathGapA02(
      levelId,
      base,
      items: mathGapA04Items,
      enabled: mathGapA04Enabled,
      disabledTypes: disabledMathGapA04Types,
    );
