import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 고1 공통수학1 다항식 외장자료 대비 1차 보강. 원문 전재 없이 재작성.
const mathGapBatchId = 'CM1-POLY-20261220-A01';

/// false로 바꾸면 기존 생성기만 사용한다.
const mathGapBatchEnabled = true;

/// 이 목록에 유형 ID를 넣으면 해당 유형 전체를 끈다.
const disabledMathGapTypes = <String>{};

class MathGapItem {
  const MathGapItem({
    required this.id,
    required this.levelId,
    required this.typeId,
    required this.difficulty,
    required this.problem,
    this.enabled = true,
  });
  final String id;
  final String levelId;
  final String typeId;
  final String difficulty;
  final MathProblem problem;
  final bool enabled;
}

/// 선별 제거: 행을 없애거나 해당 문항에 enabled: false를 지정한다.
const mathGapBatchItems = <MathGapItem>[
  MathGapItem(
    id: '$mathGapBatchId-ORD-01',
    levelId: 'H-POLY-02',
    typeId: 'ORD-MULTIVAR',
    difficulty: '기초',
    problem: MathProblem(
      question:
          'P = 4xy² − 3y + 2y³ − xy + 5x² − y³.\nP를 y에 대한 내림차순으로 정리했을 때 y의 계수에 x = 2를 대입한 값은?',
      answer: '-5',
      explanation:
          'y³ 항을 합치면 y³, y가 한 번 들어가는 항은 −3y와 −xy야.\nP = y³ + 4xy² − (x + 3)y + 5x²이므로 y의 계수는 −(x + 3)이야.\nx = 2를 대입하면 −(2 + 3) = −5.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-ORD-02',
    levelId: 'H-POLY-02',
    typeId: 'ORD-MULTIVAR',
    difficulty: '표준',
    problem: MathProblem(
      question:
          'P = 3x²y − 2x² + xy² + 5x − x²y − 7y.\nP를 x에 대한 내림차순으로 정리했을 때 최고차항 x²의 계수에 y = 3을 대입한 값은?',
      answer: '4',
      explanation:
          'x²가 들어 있는 항은 3x²y, −2x², −x²y야.\nP = (2y − 2)x² + (y² + 5)x − 7y.\n따라서 x²의 계수 2y − 2에 y = 3을 대입하면 4.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-ORD-03',
    levelId: 'H-POLY-02',
    typeId: 'ORD-MULTIVAR',
    difficulty: '표준',
    problem: MathProblem(
      question:
          'P = (2x − 1)y³ + (7 − 2x)y³ − 5xy² + 4y² + 3x².\nP를 y에 대한 오름차순으로 정리했을 때 y²의 계수에 x = −1을 대입한 값은?',
      answer: '9',
      explanation:
          '같은 차수끼리 묶으면 P = 3x² + (4 − 5x)y² + 6y³이야.\ny²의 계수는 4 − 5x. x = −1을 대입하면 4 − 5 × (−1) = 9.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-MISS-01',
    levelId: 'H-POLY-04',
    typeId: 'ADD-MISSING',
    difficulty: '표준',
    problem: MathProblem(
      question:
          'A = 3x² − 5x + 2, B = 7x² + x − 6.\n2P + A = B를 만족하는 다항식 P에서 x의 계수는?',
      answer: '3',
      explanation:
          '2P = B − A이므로 2P = 4x² + 6x − 8.\n모든 항을 2로 나누면 P = 2x² + 3x − 4야. x의 계수는 3.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-MISS-02',
    levelId: 'H-POLY-04',
    typeId: 'ADD-MISSING',
    difficulty: '표준',
    problem: MathProblem(
      question:
          'A = 5x² + x − 4, B = 2x² + 7x + 2.\nA − 3P = B를 만족하는 다항식 P의 상수항은?',
      answer: '-2',
      explanation:
          'A − 3P = B를 3P = A − B로 바꿔. 상수항은 (−4) − 2 = −6.\n실제로 3P = 3x² − 6x − 6이고, 3으로 나누면 P의 상수항은 −2.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-MISS-03',
    levelId: 'H-POLY-04',
    typeId: 'ADD-MISSING',
    difficulty: '응용',
    problem: MathProblem(
      question:
          'A = 2x³ − 5x + 8, B = −4x³ + 6x² + x + 14.\nA + 2P = B를 만족하는 다항식 P에서 x³의 계수는?',
      answer: '-3',
      explanation:
          '2P = B − A = −6x³ + 6x² + 6x + 6.\n특히 x³의 계수는 (−4) − 2 = −6이야. P에서의 계수는 −6 ÷ 2 = −3.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-COEF-01',
    levelId: 'H-POLY-05',
    typeId: 'MUL-TARGET-COEFF',
    difficulty: '표준',
    problem: MathProblem(
      question: '(2x³ − x² + 4x − 3)(3x² − 2x + 5)을 전개할 때 x³의 계수는?',
      answer: '24',
      explanation:
          '두 항의 지수 합이 3인 곱만 찾자.\n(2x³)×5, (−x²)×(−2x), (4x)×(3x²)의 계수를 더하면 10 + 2 + 12 = 24.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-COEF-02',
    levelId: 'H-POLY-05',
    typeId: 'MUL-TARGET-COEFF',
    difficulty: '응용',
    problem: MathProblem(
      question: '(x³ + 2x² − 5x + 3)(2x³ − x² + 4x − 2)를 전개할 때 x⁴의 계수는?',
      answer: '-8',
      explanation:
          '지수의 합이 4가 되려면 (3,1), (2,2), (1,3)이어야 해.\n각 곱의 계수를 더하면 1×4 + 2×(−1) + (−5)×2 = 4 − 2 − 10 = −8.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapBatchId-COEF-03',
    levelId: 'H-POLY-05',
    typeId: 'MUL-TARGET-COEFF',
    difficulty: '응용',
    problem: MathProblem(
      question: '(3x⁴ − 2x³ + x − 4)(x² + 5x − 1)을 전개할 때 x³의 계수는?',
      answer: '3',
      explanation:
          'x³이 나오는 곱은 (−2x³)×(−1), x×x²야.\n첫 번째 다항식에 x² 항이 없어 (2,1)은 만들 수 없어. 계수 합은 2 + 1 = 3.',
      horizontalLayout: true,
    ),
  ),
];

/// 전체 문항 수와 기존 기초 예제를 유지하며 최대 3문항만 섞는다.
/// 짧은 1~2문항 세션은 기존 문제를 유지한다.
List<MathProblem> mixMathGapBatch(String levelId, List<MathProblem> base) {
  if (!mathGapBatchEnabled || base.length < 3) return base;
  final eligible = mathGapBatchItems
      .where(
        (item) =>
            item.enabled &&
            item.levelId == levelId &&
            !disabledMathGapTypes.contains(item.typeId),
      )
      .toList(growable: false);
  if (eligible.isEmpty) return base;
  final mixed = [...base];
  for (var i = 0; i < eligible.length && i < 3; i++) {
    final index = 2 + i * 5;
    if (index >= mixed.length) break;
    mixed[index] = eligible[i].problem;
  }
  return mixed;
}
