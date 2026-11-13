import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/level_grading_policy.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highGeo(
  int n,
  String ko,
  String en,
  double sTime, {
  OperationCategory category = OperationCategory.trigonometry,
  List<String> answerSymbols = const [],
  double? gradeStepSeconds,
  /// 이차 이상 방정식 핵심 레벨 → S 40초·등급간격 30초 정책
  bool usesQuadraticOrHigherEquation = false,
}) {
  final quadratic = usesQuadraticOrHigherEquation;
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'H-GEO-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: quadratic
        ? LevelGradingPolicy.quadraticOrHigherSGradeSeconds
        : sTime,
    gradeStepSeconds: quadratic
        ? LevelGradingPolicy.quadraticOrHigherGradeStepSeconds
        : (gradeStepSeconds ?? SkillLevelDefinition.defaultGradeStepSeconds),
    answerSymbols: answerSymbols,
    implemented: true,
    usesQuadraticOrHigherEquation: quadratic,
  );
}

/// 고등 도형 - 삼각비(호도법) Lv1
/// (사용자 요청: 고등 함수 탭이 혼잡하므로 삼각비 관련은 도형 탭으로 배치.
///  중등 M-GEO-50의 호도법 개념+50문제(라디안 변환)+interactive 단위원을 고등 Lv1으로 이동/재명명)
final highGeometrySkillLevels = [
  _highGeo(
    1,
    'Lv1 호도법',
    'Lv1 Trigonometric ratios (Radian measure)',
    8.0,
    category: OperationCategory.trigonometry,
    answerSymbols: const ['π'],
  ),
  // 호도법 직후 · 그래프/특수각 전: 일반각 4유형 (동격·사분면·사분면2·다른 각)
  _highGeo(
    61,
    'Lv2. 일반각의 크기 (동경)',
    'Lv2. General angle form (θ = 360n + α)',
    9.0,
    category: OperationCategory.trigonometry,
  ),
  _highGeo(
    62,
    'Lv3. 몇 사분면의 각',
    'Lv3. Which quadrant (−1500°~1500°)',
    9.5,
    category: OperationCategory.trigonometry,
  ),
  _highGeo(
    63,
    'Lv4. 몇 사분면의 각 2',
    'Lv4. Quadrant of θ/m (general angles)',
    11.0,
    category: OperationCategory.trigonometry,
  ),
  _highGeo(
    64,
    'Lv5. 다른 각 찾기',
    'Lv5. Find other angles (coterminal · ±)',
    10.0,
    category: OperationCategory.trigonometry,
  ),
  // 일반각 응용: θ 범위 + θ와 nθ (동경·일직선·x/y축 대칭) — 학생 난구간
  _highGeo(
    65,
    'Lv6. θ와 nθ (범위·동경·대칭)',
    'Lv6. θ vs nθ (range · coterminal · symmetry)',
    12.0,
    category: OperationCategory.trigonometry,
  ),
  // 사용자 요청: 호도법(H-GEO-01)과 그래프 사이에 호의길이, 삼각형 넓이, 사인/코사인법칙 추가.
  // 호의길이/삼각형넓이: 초등 공식(호 길이=(θ/360)*2πr, 넓이=(θ/360)πr²) 에서 라디안 공식(l=rθ, A=½r²θ) 로의 증명 과정 포함 (개념설명).
  // 사인법칙/코사인법칙: 증명 + 예시 문제. 누구나 쉽게 이해할 수 있도록 단계별 설명 + 텍스트 도형.
  // (이후 그래프 레벨들은 +4 renumber: 02→06 ... 17→21)
  _highGeo(
    2,
    'Lv7. 부채꼴 (호의 길이·넓이)',
    'Sector: arc length & area (l=rθ, S=½r²θ)',
    9.5,
    answerSymbols: const ['π', 'θ', 'r', '√'],
  ),
  _highGeo(
    3,
    'Lv8. 삼각형의 넓이 (½ab sinC)',
    'Triangle area (½ab sinC · π angles)',
    9.5,
    answerSymbols: const ['π', '√'],
  ),
  _highGeo(4, 'Lv9. 사인법칙', 'Lv9. Law of sines', 10.0, answerSymbols: const ['√']),
  _highGeo(5, 'Lv10. 코사인법칙', 'Lv10. Law of cosines', 10.0, answerSymbols: const ['√']),

  // 그래프 전에: 상호관계·특수각 (ID 53 — 트리 순서상 05 다음)
  _highGeo(
    53,
    '삼각함수 상호관계·특수각',
    'Trig identities & special angles',
    11.0,
    answerSymbols: const ['π', '√'],
  ),
  // 빈출 보강: 덧셈정리 → 배각·반각 → 합성·최대최소 (그래프·방정식 전)
  _highGeo(
    67,
    '미적분 · 삼각함수 덧셈정리',
    'Trig addition formulas',
    11.0,
    answerSymbols: const ['π', '√'],
  ),
  _highGeo(
    68,
    '미적분 · 배각·반각 공식',
    'Double & half angle formulas',
    11.5,
    answerSymbols: const ['π', '√'],
  ),
  _highGeo(
    69,
    '미적분 · asinθ+bcosθ 합성 · 최대최소',
    'a sin + b cos composition & max/min',
    12.0,
    answerSymbols: const ['π', '√'],
  ),

  // sin 그래프 변환: 기본 → a → b → p → q → 종합 (그래프→식 MC)
  _highGeo(6, 'y=sin x 기본 그래프', 'y=sin x base graph', 9.0),
  _highGeo(7, 'y=a sin x (진폭)', 'y=a sin x amplitude', 9.0),
  _highGeo(8, 'y=sin(ax) (주기)', 'y=sin(ax) period', 9.0),
  _highGeo(9, 'y=sin(x−p) (좌우 이동)', 'y=sin(x−p) phase shift', 9.5),
  _highGeo(10, 'y=sin x + q (상하 이동)', 'y=sin x + q vertical shift', 9.5),
  _highGeo(11, 'y=a sin b(x−p)+q 종합', 'y=a sin b(x−p)+q full transform', 11.0),

  // cos 그래프 변환: 기본 → a → b → p → q → 종합 (그래프→식 MC, sin과 동일 규칙)
  _highGeo(12, 'y=cos x 기본 그래프', 'y=cos x base graph', 9.0),
  _highGeo(13, 'y=a cos x (진폭)', 'y=a cos x amplitude', 9.0),
  _highGeo(14, 'y=cos(ax) (주기)', 'y=cos(ax) period', 9.0),
  _highGeo(15, 'y=cos(x−p) (좌우 이동)', 'y=cos(x−p) phase shift', 9.5),
  _highGeo(16, 'y=cos x + q (상하 이동)', 'y=cos x + q vertical shift', 9.5),
  _highGeo(17, 'y=a cos b(x−p)+q 종합', 'y=a cos b(x−p)+q full transform', 11.0),

  // tan 그래프 (주기 π, 점근선 존재, 범위 무한, 진폭 대신 y-스케일 a, 수직이동 q)
  // 사용자 요청 1,2 개선: tan 레벨 확장 + richer expl (【기본 원리】+왜+과정+의미+검증). MC asymptote 품질 업.
  _highGeo(18, 'y=tan x의 그래프', 'y=tan x graph 1 (period/asymptotes/special values)', 9.0),
  _highGeo(19, 'y=a tan x의 그래프', 'y=a tan x graph (scale/steepness effect)', 9.0),
  _highGeo(20, 'y=tan(bx)의 그래프', 'y=tan(bx) graph (period effect)', 9.0),
  _highGeo(21, 'y=a tan b(x−p)+q의 그래프', 'y=a tan b(x-p)+q graph (full tan transformations)', 10.0),

  // 그래프 후: 삼각방정식 → 삼각부등식 (빈출)
  _highGeo(
    54,
    '삼각함수 방정식',
    'Trigonometric equations',
    12.0,
    answerSymbols: const ['π'],
  ),
  _highGeo(
    70,
    '삼각함수 부등식',
    'Trigonometric inequalities',
    12.5,
    answerSymbols: const ['π'],
  ),

  // ══════════════════════════════════════════════════════════
  // 2022 공통수학2 · Ⅰ 도형의 방정식
  // 평면좌표 → 직선 → 원 → 이동 (외분 = 내분 응용 유지)
  // ══════════════════════════════════════════════════════════

  // ── 평면좌표 (planeCoordinate) ────────────────────────────
  _highGeo(
    22,
    'Lv1. 수직선 위 두 점 거리',
    'Lv1. Distance on number line',
    7.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    23,
    'Lv2. 좌표평면 두 점 거리',
    'Lv2. Distance on plane (formula)',
    8.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    24,
    'Lv3. 거리·미지 좌표 (이차)',
    'Lv3. Distance · unknown coordinate',
    40.0,
    category: OperationCategory.planeCoordinate,
    usesQuadraticOrHigherEquation: true,
  ),
  _highGeo(
    25,
    'Lv4. 축 위 등거리 점',
    'Lv4. Equidistant point on axis',
    40.0,
    category: OperationCategory.planeCoordinate,
    usesQuadraticOrHigherEquation: true,
  ),
  _highGeo(
    26,
    'Lv5. 최소 경로 AP+BP',
    'Lv5. Min AP+BP (reflection)',
    40.0,
    category: OperationCategory.planeCoordinate,
    usesQuadraticOrHigherEquation: true,
  ),
  _highGeo(
    27,
    'Lv6. 최소 AP²+BP²',
    'Lv6. Min AP²+BP²',
    40.0,
    category: OperationCategory.planeCoordinate,
    usesQuadraticOrHigherEquation: true,
  ),
  _highGeo(
    32,
    'Lv7. 중점 기본',
    'Lv7. Midpoint (basic)',
    6.5,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    33,
    'Lv8. 중점 응용',
    'Lv8. Midpoint (equation)',
    8.5,
    category: OperationCategory.planeCoordinate,
  ),
  // 내분: 중점 다음 · 수직선 감각(기본1) → 좌표 공식(기본2) → 방정식 응용
  _highGeo(
    66,
    'Lv9. 내분점 기본1',
    'Lv9. Internal division 1 (number line touch)',
    6.5,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    28,
    'Lv10. 내분점 기본2',
    'Lv10. Internal division 2 (coordinate formula)',
    7.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    29,
    'Lv11. 내분점 응용',
    'Lv11. Internal division (equation)',
    9.0,
    category: OperationCategory.planeCoordinate,
  ),
  // 외분: 2022 성취기준에서 삭제되었으나 내분 공식의 응용으로 유지
  _highGeo(
    30,
    'Lv12. 외분점 기본 (내분 응용)',
    'Lv12. External division (from internal)',
    8.5,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    31,
    'Lv13. 외분점 응용',
    'Lv13. External division (equation)',
    9.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    34,
    'Lv14. 무게중심 기본',
    'Lv14. Centroid (basic)',
    7.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    35,
    'Lv15. 무게중심 응용',
    'Lv15. Centroid (equation)',
    10.0,
    category: OperationCategory.planeCoordinate,
  ),
  _highGeo(
    71,
    'Lv17. 좌표 삼각형 넓이',
    'Lv17. Triangle area on coordinate plane',
    9.5,
    category: OperationCategory.planeCoordinate,
    answerSymbols: const ['/'],
  ),

  // ── 직선의 방정식 (lineEquation) ──────────────────────────
  // 55~59: 필수 유형 보강 (점·기울기 · 두 점 · 일반형 · 교점 · 평행수직)
  _highGeo(
    55,
    'Lv18. 점·기울기 형태',
    'Lv18. Point-slope form',
    8.0,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    56,
    'Lv19. 두 점을 지나는 직선',
    'Lv19. Line through two points',
    8.5,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    57,
    'Lv20. 직선의 일반형·표준형',
    'Lv20. General & standard form',
    9.0,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    36,
    'Lv21. 수직인 직선의 기울기',
    'Lv21. Perpendicular slope',
    8.0,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    37,
    'Lv22. 수직인 직선의 방정식',
    'Lv22. Perpendicular line through a point',
    9.0,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    58,
    'Lv23. 두 직선의 교점',
    'Lv23. Intersection of two lines',
    9.0,
    category: OperationCategory.lineEquation,
  ),
  _highGeo(
    59,
    'Lv24. 평행·수직 종합',
    'Lv24. Parallel & perpendicular review',
    10.5,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),
  _highGeo(
    39,
    'Lv25. 점과 직선 사이의 거리',
    'Lv25. Point-to-line distance',
    9.0,
    category: OperationCategory.lineEquation,
    answerSymbols: const ['/'],
  ),

  // ── 원의 방정식 (circleGeometry) ──────────────────────────
  _highGeo(40,
    'Lv26. 원의 표준형',
    'Lv26. Circle standard form',
    9.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(41,
    'Lv27. 중심·반지름 → 방정식',
    'Lv27. Center & r → equation',
    9.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(42,
    'Lv28. 전개형 → 표준형',
    'Lv28. Expanded → standard',
    9.5,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(43,
    'Lv29. 원 조건·k·반지름·넓이',
    'Lv29. Condition k, r, area',
    10.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['π', '√', '²'],
  ),
  _highGeo(44,
    'Lv30. 원과 직선의 위치 관계',
    'Lv30. Circle & line position',
    30.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
    gradeStepSeconds: 20.0,
  ),
  _highGeo(45,
    'Lv31. 원과 직선의 교점',
    'Lv31. Circle & line intersection',
    30.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
    gradeStepSeconds: 15.0,
  ),
  _highGeo(46,
    'Lv34. 두 원의 위치 관계',
    'Lv34. Two circles position',
    10.5,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(47,
    'Lv35. 두 원의 교점',
    'Lv35. Two circles intersection',
    11.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(48,
    'Lv36. 두 원의 공통현',
    'Lv36. Common chord',
    30.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
    gradeStepSeconds: 20.0,
  ),
  _highGeo(49,
    'Lv32. 원의 접선의 방정식',
    'Lv32. Tangent to a circle',
    30.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
    gradeStepSeconds: 20.0,
  ),
  _highGeo(
    72,
    'Lv33. 접선의 길이',
    'Lv33. Length of tangent from a point',
    11.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(
    73,
    'Lv37. 두 원의 공통접선',
    'Lv37. Common tangents of two circles',
    12.0,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(
    74,
    'Lv38. 현의 방정식',
    'Lv38. Equation of a chord',
    11.5,
    category: OperationCategory.circleGeometry,
    answerSymbols: const ['√', '²'],
  ),

  // ── 도형의 이동 (figureMotion) ────────────────────────────
  _highGeo(50,
    'Lv39. 평행이동',
    'Lv39. Parallel translation',
    9.5,
    category: OperationCategory.figureMotion,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(51,
    'Lv40. 대칭이동 (원점·축·y=x)',
    'Lv40. Reflection (origin, axes, y=x)',
    9.5,
    category: OperationCategory.figureMotion,
    answerSymbols: const ['√', '²'],
  ),
  _highGeo(60,
    'Lv41. 이동 종합·실생활',
    'Lv41. Transformations review',
    11.5,
    category: OperationCategory.figureMotion,
    answerSymbols: const ['√', '²'],
  ),

  // ── 확장 (공수2 밖·연계) ──────────────────────────────────
  _highGeo(
    38,
    'Lv16. 파푸스의 중선정리',
    'Lv16. Pappus / Apollonius median theorem',
    9.0,
    category: OperationCategory.triangleCenters,
  ),
  _highGeo(52,
    '주기함수의 표현',
    'Periodic functions (period · expression)',
    10.0,
    category: OperationCategory.trigonometry,
    answerSymbols: const ['π'],
  ),
];
