import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 수열 레벨 정의.
///
/// - [id]: 문제 생성·저장 키 (SEQ-nn / SIG-nn — 변경하지 않음)
/// - [n]: 줄기(등차·등비·시그마) 안 표시 레벨 Lv1, Lv2, …
SkillLevelDefinition _seq(
  int n,
  String id,
  String titleKo,
  String titleEn,
  double sTime, {
  OperationCategory category = OperationCategory.arithmeticSequence,
  double? gradeStepSeconds,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.sequences,
    id: id,
    category: category,
    levelNumber: n,
    titleKo: titleKo,
    titleEn: titleEn,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    gradeStepSeconds:
        gradeStepSeconds ?? SkillLevelDefinition.defaultGradeStepSeconds,
  );
}

SkillLevelDefinition _geoSeq(
  int n,
  String id,
  String titleKo,
  String titleEn,
  double sTime, {
  double? gradeStepSeconds,
}) =>
    _seq(
      n,
      id,
      titleKo,
      titleEn,
      sTime,
      category: OperationCategory.geometricSequence,
      gradeStepSeconds: gradeStepSeconds,
    );

SkillLevelDefinition _sigmaSeq(
  int n,
  String id,
  String titleKo,
  String titleEn,
  double sTime,
) =>
    _seq(
      n,
      id,
      titleKo,
      titleEn,
      sTime,
      category: OperationCategory.sigma,
    );

/// 고등 수열 탭
///
/// 줄기별 **Lv1부터 순차** (levelNumber = 줄기 내 순서).
/// ID(SEQ/SIG)는 생성기·저장 호환을 위해 유지.
final arithmeticSequenceSkillLevels = [
  // ── 등차수열 Lv1~13 ──
  _seq(1, 'SEQ-01', '등차1 (a·d와 나열)', 'Arith 1 · a, d, listed terms', 5.5),
  _seq(2, 'SEQ-02', '등차2 (나열에서 a·d)', 'Arith 2 · a & d from list', 6.0),
  _seq(3, 'SEQ-03', '등차3 (n번째 항)', 'Arith 3 · nth term', 6.5),
  _seq(4, 'SEQ-04', '등차4 (일반항)', 'Arith 4 · general term', 7.5),
  _seq(5, 'SEQ-05', '등차5 (등차중항)', 'Arith 5 · middle term', 6.5),
  _seq(6, 'SEQ-06', '등차6 (연립)', 'Arith 6 · system', 11.0),
  _seq(7, 'SEQ-07', '등차7 (합 · 짝수 항)', 'Arith 7 · sum even n', 8.0),
  _seq(8, 'SEQ-09', '등차8 (합 · 첫·끝 항)', 'Arith 8 · sum first & last', 9.0),
  _seq(9, 'SEQ-08', '등차9 (부호가 바뀌는 항)', 'Arith 9 · sign-changing term', 7.0),
  _seq(10, 'SEQ-10', '등차10 (합의 최대·최소)', 'Arith 10 · max/min partial sum', 11.0),
  _seq(11, 'SEQ-11', '등차11 (Sₙ으로 항 구하기)', 'Arith 11 · term from S_n', 9.0),
  _seq(12, 'SEQ-12', '등차12 (Sₙ으로 일반항)', 'Arith 12 · general term from S_n', 10.0),
  _seq(13, 'SEQ-13', '등차13 (상수항 있는 Sₙ)', 'Arith 13 · S_n with constant', 11.0),

  // ── 등비수열 Lv1~12 ──
  _geoSeq(1, 'SEQ-14', '등비1 (a·r와 n번째 항)', 'Geo 1 · a, r, nth term', 6.0),
  _geoSeq(2, 'SEQ-18', '등비2 (공비 구하기)', 'Geo 2 · find r', 6.5),
  _geoSeq(3, 'SEQ-19', '등비3 (a₁과 r)', 'Geo 3 · a₁ & r', 7.0),
  _geoSeq(4, 'SEQ-15', '등비4 (등비중항)', 'Geo 4 · geometric mean', 7.0),
  _geoSeq(5, 'SEQ-16', '등비5 (등비수열의 합)', 'Geo 5 · geometric sum', 9.0),
  _geoSeq(6, 'SEQ-17', '등비6 (Sₙ으로 등비항)', 'Geo 6 · term from S_n', 10.0),
  _geoSeq(7, 'SEQ-24', '등비7 (Sₙ = arⁿ−b)', 'Geo 7 · S_n = arⁿ−b', 10.5),
  _geoSeq(8, 'SEQ-20', '등비8 (합에서 공비)', 'Geo 8 · ratio from sum', 10.0),
  _geoSeq(9, 'SEQ-21', '등비9 (무한등비급수)', 'Geo 9 · infinite series', 10.0),
  _geoSeq(10, 'SEQ-22', '등비10 (등비 활용)', 'Geo 10 · applications', 10.0),
  // 원리합계: S등급 60초(1분), 등급간격 20초
  _geoSeq(11, 'SEQ-23', '등비11 (원리합계)', 'Geo 11 · compound amount', 60.0,
      gradeStepSeconds: 20.0),
  _geoSeq(12, 'SEQ-25', '등비12 (원리합계2)', 'Geo 12 · compound vs inflation', 60.0,
      gradeStepSeconds: 20.0),

  // 빈출 보강: 점화식 · 수학적 귀납법 (등차·등비 이후)
  _seq(14, 'SEQ-26', '점화식 (aₙ₊₁=f(aₙ))', 'Recurrence a_{n+1}=f(a_n)', 11.0),
  _seq(15, 'SEQ-27', '수학적 귀납법', 'Mathematical induction', 12.0),

  // ── 시그마 Lv1~24 (점진 학습 순서 유지) ──
  // Ⅰ. 기초: 표기법
  _sigmaSeq(1, 'SIG-01', '시그마1 (시그마의 의미)', 'Sigma 1 · notation', 6.5),
  _sigmaSeq(2, 'SIG-02', '시그마2 (시그마 전개)', 'Sigma 2 · expand', 7.5),
  _sigmaSeq(3, 'SIG-03', '시그마3 (상수의 합)', 'Sigma 3 · constants', 6.5),
  _sigmaSeq(4, 'SIG-19', '시그마4 (항의 개수)', 'Sigma 4 · term count', 6.5),
  // Ⅱ. Σk
  _sigmaSeq(5, 'SIG-04', '시그마5 (Σk 계산)', 'Sigma 5 · sum of k', 7.0),
  _sigmaSeq(6, 'SIG-18', '시그마6 (Σk 부분범위)', 'Sigma 6 · partial Σk', 7.5),
  _sigmaSeq(7, 'SIG-07', '시그마7 (시작값이 다른 합)', 'Sigma 7 · non-1 start', 8.5),
  _sigmaSeq(8, 'SIG-20', '시그마8 (시그마 분할)', 'Sigma 8 · split sum', 8.5),
  // Ⅲ. 성질·기본 원리
  _sigmaSeq(9, 'SIG-15', '시그마9 (시그마의 정수배)', 'Sigma 9 · integer multiple', 7.0),
  _sigmaSeq(10, 'SIG-09', '시그마10 (시그마 성질)', 'Sigma 10 · properties', 8.0),
  _sigmaSeq(11, 'SIG-24', '시그마11 (시그마 합·차)', 'Sigma 11 · sum & difference', 8.0),
  _sigmaSeq(12, 'SIG-13', '시그마12 (첨자 변경)', 'Sigma 12 · reindexing', 8.5),
  _sigmaSeq(13, 'SIG-08', '시그마13 (등차수열과 Σ)', 'Sigma 13 · arithmetic & Σ', 8.5),
  _sigmaSeq(14, 'SIG-06', '시그마14 (Σ(ak+b))', 'Sigma 14 · linear', 9.0),
  _sigmaSeq(15, 'SIG-12', '시그마15 (홀수의 합)', 'Sigma 15 · odds', 8.0),
  _sigmaSeq(16, 'SIG-21', '시그마16 (짝수의 합)', 'Sigma 16 · evens', 8.0),
  // Ⅳ. 거듭제곱 합
  _sigmaSeq(17, 'SIG-05', '시그마17 (Σk² 계산)', 'Sigma 17 · sum of squares', 8.0),
  _sigmaSeq(18, 'SIG-22', '시그마18 (Σk² 정수배)', 'Sigma 18 · scaled k²', 8.5),
  _sigmaSeq(19, 'SIG-23', '시그마19 (Σk² 부분범위)', 'Sigma 19 · partial k²', 9.0),
  _sigmaSeq(20, 'SIG-11', '시그마20 (Σk³ 계산)', 'Sigma 20 · sum of cubes', 9.0),
  _sigmaSeq(21, 'SIG-16', '시그마21 (시그마 다항식)', 'Sigma 21 · polynomial deg≤3', 10.0),
  // Ⅴ. 심화
  _sigmaSeq(22, 'SIG-17', '시그마22 (같은 합 표현)', 'Sigma 22 · equivalent sums', 10.0),
  _sigmaSeq(23, 'SIG-10', '시그마23 (오류 찾기)', 'Sigma 23 · find error', 9.0),
  _sigmaSeq(24, 'SIG-14', '시그마24 (합에서 n 구하기)', 'Sigma 24 · find n from sum', 9.0),
];

/// 등차·등비·시그마 줄기 표시 순서용 ID 목록
const highArithmeticSequenceLevelIds = <String>[
  'SEQ-01',
  'SEQ-02',
  'SEQ-03',
  'SEQ-04',
  'SEQ-05',
  'SEQ-06',
  'SEQ-07',
  'SEQ-09',
  'SEQ-08',
  'SEQ-10',
  'SEQ-11',
  'SEQ-12',
  'SEQ-13',
];

const highGeometricSequenceLevelIds = <String>[
  'SEQ-14',
  'SEQ-18',
  'SEQ-19',
  'SEQ-15',
  'SEQ-16',
  'SEQ-17',
  'SEQ-24',
  'SEQ-20',
  'SEQ-21',
  'SEQ-22',
  'SEQ-23',
  'SEQ-25',
];

/// 점화식·수학적 귀납법. 개념은 등차 줄(arithmeticSequence)에 있어서
/// 등차 줄 마지막 번호 다음(Lv14, Lv15)으로 센다.
const highSequenceRecurrenceLevelIds = <String>[
  'SEQ-26', // 점화식
  'SEQ-27', // 수학적 귀납법
];

const highSigmaLevelIds = <String>[
  'SIG-01',
  'SIG-02',
  'SIG-03',
  'SIG-19',
  'SIG-04',
  'SIG-18',
  'SIG-07',
  'SIG-20',
  'SIG-15',
  'SIG-09',
  'SIG-24',
  'SIG-13',
  'SIG-08',
  'SIG-06',
  'SIG-12',
  'SIG-21',
  'SIG-05',
  'SIG-22',
  'SIG-23',
  'SIG-11',
  'SIG-16',
  'SIG-17',
  'SIG-10',
  'SIG-14',
];

/// 줄기 안 표시 레벨 (1부터). 없으면 null.
int? highSequenceDisplayLevel(String levelId) {
  for (final order in [
    highArithmeticSequenceLevelIds,
    highGeometricSequenceLevelIds,
    highSigmaLevelIds,
  ]) {
    final idx = order.indexOf(levelId);
    if (idx >= 0) return idx + 1;
  }
  final recurrence = highSequenceRecurrenceLevelIds.indexOf(levelId);
  if (recurrence >= 0) {
    return highArithmeticSequenceLevelIds.length + recurrence + 1;
  }
  return null;
}
