import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 2022 개정 **공통수학2** (고1 2학기) 스킬 트리 설계·레벨 정의.
///
/// ```
/// Ⅰ. 도형의 방정식  (도형 탭 · highGeometryOperationCategories 앞열)
///    평면좌표 → 직선의 방정식 → 원의 방정식 → 도형의 이동
///    ※ 외분 = 내분의 응용 관점으로 유지 (교육과정 삭제분 보완)
///
/// Ⅱ. 집합과 명제   (집합 탭 · sets / proposition)
///    집합 Lv1~ → 명제 Lv1~
///
/// Ⅲ. 함수와 그래프 (함수 탭 · 기존 H-FN 일반·유리·무리)
///    함수의 일반 → 유리함수 → 무리함수
///    ※ 지수·로그는 「대수」 영역 (공수2 아님)
/// ```
///
/// 도형 좌표·원·이동 본문은 [highGeometrySkillLevels] (H-GEO)에 두고
/// 카테고리·레벨 번호로 공수2 줄기에 배치한다.
/// 본 파일은 **집합·명제** 전용 레벨 + 공수2 트리 맵 상수.

// ── 헬퍼 ────────────────────────────────────────────────────

SkillLevelDefinition _set(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = true,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.sets,
    id: 'H-SET-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.sets,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
    implemented: implemented,
  );
}

SkillLevelDefinition _prop(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = true,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.sets,
    id: 'H-PROP-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.proposition,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
    implemented: implemented,
  );
}

// ════════════════════════════════════════════════════════════
// Ⅱ-1. 집합 (10공수2-02-01 ~ 03)
// ════════════════════════════════════════════════════════════

/// 집합 — 표현 · 포함 · 연산 · 개수 + 응용 유형
/// (생성기: 레벨당 2~4종 기본·응용 혼합)
final highSetSkillLevels = <SkillLevelDefinition>[
  _set(1, 'Lv1. 집합이란? (뜻·원소·특정)', 'Lv1. What is a set', 7.0),
  _set(2, 'Lv2. 표현방법 (나열·조건)', 'Lv2. Roster and set-builder', 7.5),
  _set(3, 'Lv3. 포함·상등·부분집합 개수', 'Lv3. Subset, equality, subset count', 8.0),
  _set(4, 'Lv4. 합집합·교집합·설문', 'Lv4. Union/inter & survey apps', 8.0),
  _set(5, 'Lv5. 여집합·차집합·적어도 하나', 'Lv5. Complement, difference, at-least', 8.5),
  _set(6, 'Lv6. 드모르간 법칙·벤 다이어그램', 'Lv6. De Morgan & Venn reading', 9.0),
  _set(7, 'Lv7. 개수 역산·세 칸', 'Lv7. Count reverse & regions', 9.0),
  _set(8, 'Lv8. 서로소·종합 문장제', 'Lv8. Disjoint & integrated apps', 9.5),
];

// ════════════════════════════════════════════════════════════
// Ⅱ-2. 명제 (10공수2-02-04 ~ 08)
// ════════════════════════════════════════════════════════════

/// 명제 — 조건 · 역대우 · 필요충분 · 증명 · 절대부등식 + 응용
final highPropositionSkillLevels = <SkillLevelDefinition>[
  _prop(1, 'Lv1. 명제 판별 (참거짓·실생활)', 'Lv1. Classify statements', 7.5),
  _prop(2, 'Lv2. 진리집합·수직선·방정식', 'Lv2. Truth set & line', 8.0),
  _prop(3, 'Lv3. 모든·어떤 (반례·예)', 'Lv3. All/some with counterex', 8.5),
  _prop(4, 'Lv4. 부정 (모든·어떤·이중)', 'Lv4. Negation apps', 8.5),
  _prop(5, 'Lv5. 역·이·대우·동치', 'Lv5. Forms & equivalence', 9.0),
  _prop(6, 'Lv6. 충분·필요·화살표', 'Lv6. Suff/nec & arrows', 9.5),
  _prop(7, 'Lv7. 대우·귀류·증명 전략', 'Lv7. Proof strategies', 10.0),
  _prop(8, 'Lv8. 절대부등식 응용', 'Lv8. Absolute inequality apps', 10.5),
  // Word 8·9단원 매핑: 기존 01~08 해금 기록 유지, 뒤에 추가
  _prop(9, 'Lv9. 명제 종합 [심화]', 'Lv9. Proposition synthesis', 11.0),
  _prop(10, 'Lv10. 명제 통합 모의', 'Lv10. Proposition mock exam', 11.0),
];

// ════════════════════════════════════════════════════════════
// 공수2 트리 맵 (문서·검증용 — UI는 category + levelNumber)
// ════════════════════════════════════════════════════════════

/// 도형의 방정식 권장 학습 순서 (H-GEO id 기준, 외분 유지)
///
/// 평면좌표
///   22 수직선 거리 → 23 좌표평면 거리 → 24~27 거리 응용
///   28 내분 기본 → 29 내분 응용
///   30 외분 기본 → 31 외분 응용   ← 내분 응용 관점 유지
///   32 중점 기본 → 33 중점 응용
///   34 무게중심 기본 → 35 무게중심 응용
/// 직선의 방정식
///   55 점·기울기 → 56 두 점 → 57 일반형
///   36 수직 기울기 → 37 수직 직선
///   58 두 직선 교점 → 59 평행·수직 종합
///   39 점과 직선 사이 거리
/// 원의 방정식
///   40 표준형 → 41 중심·r → 42 전개→표준
///   43 조건·넓이 → 44 원과 직선 위치 → 45 교점
///   46 두 원 위치 → 47 교점 → 48 공통현 → 49 접선
/// 도형의 이동
///   50 평행이동 → 51 대칭이동
const commonMath2PlaneCoordinateGeoIds = [
  22,
  23,
  24,
  25,
  26,
  27,
  28,
  29,
  30,
  31,
  32,
  33,
  34,
  35,
];
const commonMath2LineEquationGeoIds = [55, 56, 57, 36, 37, 58, 59, 39];
const commonMath2CircleGeoIds = [40, 41, 42, 43, 44, 45, 46, 47, 48, 49];
const commonMath2FigureMotionGeoIds = [50, 51];

/// 함수와 그래프 권장 줄기 (기존 H-FN, 공수2 필수만)
const commonMath2FunctionGeneralIds = [
  'H-FN-23',
  'H-FN-24',
  'H-FN-25',
  'H-FN-26',
  'H-FN-27',
  'H-FN-28',
  'H-FN-29',
  'H-FN-30',
];
const commonMath2RationalIds = [
  'H-FN-01',
  'H-FN-02',
  'H-FN-47',
  'H-FN-48',
  'H-FN-03',
  'H-FN-04',
  'H-FN-05',
  'H-FN-06',
  'H-FN-07',
  'H-FN-49',
  'H-FN-08',
  'H-FN-09',
  'H-FN-10',
  'H-FN-50',
  'H-FN-11',
  'H-FN-51',
];
const commonMath2RadicalIds = [
  'H-FN-12',
  'H-FN-13',
  'H-FN-14',
  'H-FN-15',
  'H-FN-16',
  'H-FN-17',
  'H-FN-18',
  'H-FN-19',
  'H-FN-20',
  'H-FN-21',
  'H-FN-22',
];
