import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 고1 수학(상) 다항식 트리 노드.
/// 수와 연산 탭 · [OperationCategory.polynomial] 열에 표시 (고등).
/// [idN] = 저장 키 H-POLY-XX, [lv] = 트리 표시 순서(Lv).
SkillLevelDefinition _highPoly(
  int idN,
  String ko,
  String en,
  double sTime, {
  int? lv,
  bool implemented = true,
}) {
  final n = lv ?? idN;
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'H-POLY-${idN.toString().padLeft(2, '0')}',
    category: OperationCategory.polynomial,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    gradeStepSeconds: 2.0,
    horizontalLayout: true,
    implemented: implemented,
  );
}

/// 고등 수학(상) 다항식 개념 트리
///
/// ```
/// Ⅰ 기본 → Ⅱ 곱셈·전개(공식1~4)
///   → Ⅲ 곱셈공식의 역(인수분해) → 직육면체응용1·2
///   → Ⅳ 나눗셈
///   → Ⅴ 고차 전략: 인수정리 → 나머지정리 → 조립제
///        → 계수비교 → 미정계수
///   → Ⅵ 종합
/// ```
final highPolynomialSkillLevels = <SkillLevelDefinition>[
  // ── Ⅰ. 다항식의 기본 (Lv1~4) ──
  _highPoly(1, '다항식의 뜻', 'Meaning of polynomials (terms, degree)', 7.0),
  _highPoly(2, '내림차순·오름차순', 'Descending and ascending order', 7.0),
  _highPoly(3, '동류항 정리', 'Combine like terms', 7.5),
  _highPoly(4, '다항식의 덧셈·뺄셈', 'Add and subtract polynomials', 8.0),

  // ── Ⅱ. 곱셈 · 곱셈공식 전개 (Lv5~9) ──
  _highPoly(5, '다항식의 곱셈', 'Multiply polynomials', 8.5, lv: 5),
  _highPoly(6, '곱셈공식 1 (전개)', 'Expand (a±b)², a²−b², (a+b+c)²', 8.5, lv: 6),
  _highPoly(7, '곱셈공식 2 (전개)', 'Expand (a±b)³, a³±b³', 9.0, lv: 7),
  _highPoly(23, '곱셈공식 3 (전개)', 'Expand (a²±ab+b²) products', 10.0, lv: 8),
  _highPoly(24, '곱셈공식 4 (전개)', 'Expand (a+b+c)(a²+…−ab−…)', 10.5, lv: 9),

  // ── Ⅲ. 곱셈공식의 역 · 인수분해 · 직육면체 응용 (Lv10~15) ──
  _highPoly(
    9,
    '공식역 1',
    'Factor via reverse identities: common, diff. sq., quad, perfect sq.',
    10.0,
    lv: 10,
  ),
  _highPoly(
    27,
    '공식역 2',
    'Factor via reverse cubes: (a±b)³, a³±b³',
    10.5,
    lv: 11,
  ),
  _highPoly(
    28,
    '공식역 3',
    'Factor via reverse identities 3–4 (quartic & a³+b³+c³−3abc)',
    11.0,
    lv: 12,
  ),
  _highPoly(
    10,
    '공식역 4 · 응용',
    'Factor a≠1 quadratics & grouping (beyond basic identities)',
    10.5,
    lv: 13,
  ),
  _highPoly(
    30,
    '직육면체응용1',
    'Box: edge sum, surface, space diagonal',
    11.0,
    lv: 14,
  ),
  _highPoly(31, '직육면체응용2', 'Box: volume and sum of three cubes', 11.0, lv: 15),

  // ── Ⅳ. 나눗셈 (Lv16) ──
  _highPoly(8, '다항식의 나눗셈', 'Polynomial division', 9.0, lv: 16),

  // ── Ⅴ. 고차 인수분해 전략 — 공식에 없는 식 (Lv17~30) ──
  // 순서: 수치대입 → 인수정리 → 나머지 → 조립제 → 계수비교 → 항등식·미정계수
  _highPoly(29, '수치대입법', 'Rational-root candidates and substitution checks', 10.0, lv: 17),
  _highPoly(16, '인수정리', 'Factor theorem', 10.0, lv: 18),
  _highPoly(14, '나머지정리', 'Remainder theorem', 9.5, lv: 19),
  _highPoly(15, '나머지정리 2', 'Remainder by factorable quadratic', 10.5, lv: 20),
  _highPoly(17, '조립제법 1', 'Synthetic division 1 (monic linear)', 10.0, lv: 21),
  _highPoly(
    18,
    '조립제법 2',
    'Synthetic division 2 (leading coeff ≠ 1)',
    10.5,
    lv: 22,
  ),
  _highPoly(
    19,
    '조립제법 3',
    'Synthetic division 3 (successive / quadratic factors)',
    11.0,
    lv: 23,
  ),
  _highPoly(
    26,
    '계수비교법',
    'Coefficient comparison for remaining factors',
    11.0,
    lv: 24,
  ),
  _highPoly(11, '항등식', 'Polynomial identities', 9.0, lv: 25),
  _highPoly(
    12,
    '미정계수법 1',
    'Undetermined coeff. 1: expand & linear eq',
    9.5,
    lv: 26,
  ),
  _highPoly(13, '미정계수법 2', 'Undetermined coeff. 2: systems', 10.0, lv: 27),
  _highPoly(
    25,
    '미정계수법 3',
    'Known linear factor → remaining via system',
    10.5,
    lv: 28,
  ),
  _highPoly(20, '3차 미정계수', 'Cubic undetermined coefficients', 10.5, lv: 29),
  _highPoly(21, '4차 미정계수', 'Quartic undetermined coefficients', 11.0, lv: 30),

  // ── Ⅵ. 종합 (Lv31) ──
  _highPoly(22, '다항식 종합', 'Polynomial review', 11.0, lv: 31),

  // ── Ⅶ. 별도 응용 (Lv32) ──
  _highPoly(
    32,
    '매개변수와 관계없이 일정한 식',
    'Expressions independent of a parameter',
    10.5,
    lv: 32,
  ),
];

// ============================================================
// 고등 행렬 (Matrices)
// ============================================================
SkillLevelDefinition _highMatrix(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.matrices,
    id: 'H-MAT-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.matrices,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

final highMatrixSkillLevels = <SkillLevelDefinition>[
  _highMatrix(1, 'Lv1. 행렬의 정의', 'Lv1. Definition of matrices', 7.0),
  _highMatrix(
    2,
    'Lv2. 행렬의 덧셈과 뺄셈',
    'Lv2. Matrix addition and subtraction',
    8.0,
  ),
  _highMatrix(3, 'Lv3. 행렬의 곱셈', 'Lv3. Matrix multiplication', 9.0),
  _highMatrix(
    4,
    'Lv4. 실수배와 행렬식 정리',
    'Lv4. Scalar multiplication and simplification',
    8.5,
  ),
  _highMatrix(5, 'Lv5. 영행렬과 단위행렬', 'Lv5. Zero and identity matrices', 8.0),
  _highMatrix(6, 'Lv6. 행렬의 거듭제곱', 'Lv6. Powers of matrices', 9.5),
  _highMatrix(7, 'Lv7. 성분 규칙으로 행렬 채우기', 'Lv7. Matrix entries by formula', 9.0),
  _highMatrix(8, 'Lv8. 행렬방정식', 'Lv8. Matrix equations', 10.0),
  _highMatrix(
    9,
    'Lv9. 행렬과 연립방정식',
    'Lv9. Matrices and systems of equations',
    10.5,
  ),
  _highMatrix(10, 'Lv10. 역행렬', 'Lv10. Inverse matrices', 10.0),
];
