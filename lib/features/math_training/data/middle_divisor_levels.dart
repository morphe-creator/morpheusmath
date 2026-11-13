import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 중등 약수·배수 → 최대공약수 → 최소공배수 (한 행, M-DIVM-01~)
/// 등급 시간 간격 **2초** 고정.
SkillLevelDefinition _middleDivm(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-DIVM-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.divisorMultiple,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    gradeStepSeconds: 2.0,
    implemented: true,
    horizontalLayout: true,
  );
}

/// 중등 수와 연산 — 약수·배수 → 최대공약수 → 최소공배수
///
/// - 01: 자연수의 구분 (1·소수·합성수) ← 약수·배수 1번
/// - 02: 소인수분해
/// - 03~04: 약수·배수의 뜻
/// - 05~09: 약수·배수 나열·개수·구분·응용
/// - 11~19: 최대공약수
/// - 20~29: 최소공배수
/// (구 M-DIVM-10 = 자연수의 구분 → 01로 이동. 구 01 소인수분해 → 02)
final middleDivisorSkillLevels = <SkillLevelDefinition>[
  // ── 약수·배수 ──
  _middleDivm(1, '자연수의 구분', 'Classify natural numbers: 1, prime, composite', 7.0),
  _middleDivm(2, '소인수분해', 'Prime factorization', 6.0),
  _middleDivm(3, '약수의 뜻', 'Meaning of divisors (incl. pick)', 5.5),
  _middleDivm(4, '배수의 뜻', 'Meaning of multiples (incl. pick)', 5.5),
  _middleDivm(5, '약수 나열하기', 'List all divisors', 6.5),
  _middleDivm(6, '약수의 개수', 'Count of divisors', 7.0),
  _middleDivm(7, '배수의 개수', 'Count of multiples in a range', 7.5),
  _middleDivm(8, '약수·배수 구분', 'Divisors vs multiples', 7.0),
  _middleDivm(9, '약수·배수 응용', 'Divisor and multiple applications', 8.0),

  // ── 최대공약수 (11–19) ──
  // 뜻 → 나열 → 두 수 계산 → 소인수분해 → 세 수 → 약분 → 응용 → 종합
  _middleDivm(11, '공약수의 뜻', 'Meaning of common divisors', 6.0),
  _middleDivm(12, '최대공약수의 뜻', 'Meaning of GCD', 6.5),
  _middleDivm(13, '공약수 나열·개수', 'Common divisors list and count', 7.0),
  _middleDivm(14, '두 수의 최대공약수', 'GCD of two numbers (list / direct)', 7.5),
  _middleDivm(15, '소인수분해로 최대공약수', 'GCD via prime factorization', 8.0),
  _middleDivm(16, '세 수의 최대공약수', 'GCD of three numbers', 8.0),
  _middleDivm(17, '최대공약수로 약분', 'Simplify fractions with GCD', 8.5),
  _middleDivm(18, '최대공약수 응용', 'GCD applications', 8.5),
  _middleDivm(19, '최대공약수 연산 종합', 'GCD operations review', 9.0),

  // ── 최소공배수 (20–29) ──
  // 뜻 → 나열 → 두 수 계산 → 소인수분해 → 세 수 → 관계 → 통분 → 응용 → 종합
  _middleDivm(20, '공배수의 뜻', 'Meaning of common multiples', 6.0),
  _middleDivm(21, '최소공배수의 뜻', 'Meaning of LCM', 6.5),
  _middleDivm(22, '공배수 나열·개수', 'Common multiples list and count', 7.0),
  _middleDivm(23, '두 수의 최소공배수', 'LCM of two numbers (list / direct)', 7.5),
  _middleDivm(24, '소인수분해로 최소공배수', 'LCM via prime factorization', 8.0),
  _middleDivm(25, '세 수의 최소공배수', 'LCM of three numbers', 8.0),
  _middleDivm(26, '최대공약수·최소공배수 관계', 'GCD–LCM relationship', 8.5),
  _middleDivm(27, '통분 (공통분모)', 'Common denominator via LCM', 8.5),
  _middleDivm(28, '최소공배수 응용', 'LCM applications', 8.5),
  _middleDivm(29, '최소공배수 연산 종합', 'LCM operations review', 9.0),
];

/// 중등 수와 연산: 약수·배수 행 뒤에 곱셈공식&인수분해를 이어서 한 줄로.
List<SkillLevelDefinition> orderMiddleDivisorThenFormulas(
  List<SkillLevelDefinition> raw,
) {
  final divm = <SkillLevelDefinition>[];
  final formulas = <SkillLevelDefinition>[];
  final rest = <SkillLevelDefinition>[];
  for (final l in raw) {
    if (l.id.startsWith('M-DIVM-')) {
      divm.add(l);
    } else if (l.category == OperationCategory.multiplicationFormulas ||
        l.category == OperationCategory.factorization) {
      formulas.add(l);
    } else {
      rest.add(l);
    }
  }
  int byLevel(SkillLevelDefinition a, SkillLevelDefinition b) =>
      a.levelNumber.compareTo(b.levelNumber);
  divm.sort(byLevel);
  formulas.sort(byLevel);
  return [...divm, ...formulas, ...rest];
}
