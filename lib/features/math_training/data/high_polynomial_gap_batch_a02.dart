import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart'
    show MathGapItem;

const mathGapA02Id = 'CM1-POLY-20261220-A02';
const mathGapA02Enabled = true;
const disabledMathGapA02Types = <String>{};

/// Set enabled: false on a single item to remove it from rotation.
const mathGapA02Items = <MathGapItem>[
  MathGapItem(
    id: '$mathGapA02Id-SQUARE-01',
    levelId: 'H-POLY-06',
    typeId: 'IDENTITY-SQUARE-VALUE',
    difficulty: '기초',
    problem: MathProblem(
      question:
          '실수 x, y가 x + y = 8, xy = 7을 만족할 때, x² + y²의 값은?\n1. 64\n2. 50\n3. 78\n4. 57',
      answer: '2',
      explanation:
          '(x + y)² = x² + 2xy + y²이야.\nx² + y² = (x + y)² − 2xy = 64 − 14 = 50.',
      hint: '(x + y)²에서 2xy를 빼.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA02Id-SQUARE-02',
    levelId: 'H-POLY-06',
    typeId: 'IDENTITY-SQUARE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 x, y가 x − y = 5, xy = −6을 만족할 때, x² + y²의 값은?\n1. 25\n2. 37\n3. 19\n4. 13',
      answer: '4',
      explanation:
          '(x − y)² = x² − 2xy + y²이야.\nx² + y² = (x − y)² + 2xy = 25 + 2 × (−6) = 13.',
      hint: '(x − y)²에 2xy를 더해.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA02Id-SQUARE-03',
    levelId: 'H-POLY-06',
    typeId: 'IDENTITY-SQUARE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 x, y가 x + y = −4, xy = −12를 만족할 때, x² + y²의 값은?\n1. 40\n2. 16\n3. 28\n4. −8',
      answer: '1',
      explanation:
          '(x + y)²에서 2xy를 빼면 x² + y²만 남아.\nx² + y² = (−4)² − 2 × (−12) = 16 + 24 = 40.',
      hint: '제곱한 값과 곱의 부호를 따로 확인해.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA02Id-CUBE-01',
    levelId: 'H-POLY-07',
    typeId: 'IDENTITY-CUBE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 x, y가 x + y = −5, xy = 6을 만족할 때, x³ + y³의 값은?\n1. −125\n2. −215\n3. −35\n4. −95',
      answer: '3',
      explanation:
          '(x + y)³ = x³ + y³ + 3xy(x + y)이야.\nx³ + y³ = (−5)³ − 3 × 6 × (−5) = −125 + 90 = −35.',
      hint: '(x + y)³의 가운데 두 항을 3xy(x + y)로 묶어.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA02Id-CUBE-02',
    levelId: 'H-POLY-07',
    typeId: 'IDENTITY-CUBE-VALUE',
    difficulty: '표준',
    problem: MathProblem(
      question:
          '실수 x, y가 x + y = 3, xy = −10을 만족할 때, x³ + y³의 값은?\n1. 57\n2. 27\n3. −63\n4. 117',
      answer: '4',
      explanation:
          '(x + y)³의 교차항은 3xy(x + y)야.\nx³ + y³ = 3³ − 3 × (−10) × 3 = 27 + 90 = 117.',
      hint: '(x + y)³에서 3xy(x + y)를 빼.',
      horizontalLayout: true,
    ),
  ),
  MathGapItem(
    id: '$mathGapA02Id-CUBE-03',
    levelId: 'H-POLY-07',
    typeId: 'IDENTITY-CUBE-VALUE',
    difficulty: '응용',
    problem: MathProblem(
      question:
          '실수 x, y가 x + y = 1, x² + y² = 25를 만족할 때, x³ + y³의 값은?\n1. 25\n2. 37\n3. −35\n4. 13',
      answer: '2',
      explanation:
          '(x + y)² = x² + y² + 2xy이므로 1 = 25 + 2xy, 따라서 xy = −12야.\nx³ + y³ = (x + y)³ − 3xy(x + y) = 1 − 3 × (−12) × 1 = 37.',
      hint: '두 수의 합을 제곱해 xy부터 구해.',
      horizontalLayout: true,
    ),
  ),
];

List<MathProblem> mixMathGapA02(
  String levelId,
  List<MathProblem> base, {
  bool enabled = mathGapA02Enabled,
  Set<String> disabledTypes = disabledMathGapA02Types,
  List<MathGapItem> items = mathGapA02Items,
}) {
  if (!enabled || base.length < 3) return base;
  final eligible = items
      .where(
        (item) =>
            item.enabled &&
            item.levelId == levelId &&
            !disabledTypes.contains(item.typeId),
      )
      .take(3)
      .toList(growable: false);
  if (eligible.isEmpty) return base;
  final mixed = [...base];
  for (var i = 0; i < eligible.length; i++) {
    final index = 2 + i * 5;
    if (index >= mixed.length) break;
    mixed[index] = eligible[i].problem;
  }
  return mixed;
}
