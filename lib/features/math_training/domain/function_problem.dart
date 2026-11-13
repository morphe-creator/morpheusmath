import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// 좌표 찍기(M-FN-02) 격자 범위 — 칸을 크게 해 터치 정확도 향상

const kFunctionPlotGridMax = 5;

/// 좌표평면 구분·기울기 그래프 격자 범위

const kFunctionGridMax = 10;

enum FunctionQuizKind {
  planeRegion,
  plotPoint,
  slopeProportional,
  slopeRank,
  linearIdentify,
  slopeFromGraph,
  interceptFromEquation,
  lineInterceptSingle,
  linearFromTwoPoints,
  slopeFromIntercepts,
  linearFromIntercepts,
  twoLineQuadArea,
  twoLineTriArea,
  lineIntersection,
  interceptTriangleArea,
  areaToIntercept,
  quadraticIdentify,
  quadraticACompare,
  quadraticAFromPoint,
  quadraticGraphChoice,
}

enum PlaneRegion { q1, q2, q3, q4, xAxis, yAxis, origin }

extension PlaneRegionX on PlaneRegion {
  String get answerCode => switch (this) {
    PlaneRegion.q1 => 'Q1',

    PlaneRegion.q2 => 'Q2',

    PlaneRegion.q3 => 'Q3',

    PlaneRegion.q4 => 'Q4',

    PlaneRegion.xAxis => 'X_AXIS',

    PlaneRegion.yAxis => 'Y_AXIS',

    PlaneRegion.origin => 'ORIGIN',
  };

  String get labelKo => switch (this) {
    PlaneRegion.q1 => '제1사분면',

    PlaneRegion.q2 => '제2사분면',

    PlaneRegion.q3 => '제3사분면',

    PlaneRegion.q4 => '제4사분면',

    PlaneRegion.xAxis => 'x축',

    PlaneRegion.yAxis => 'y축',

    PlaneRegion.origin => '원점',
  };
}

PlaneRegion? planeRegionFromAnswer(String code) {
  for (final region in PlaneRegion.values) {
    if (region.answerCode == code) return region;
  }

  return null;
}

class GridPoint {
  const GridPoint(this.x, this.y);

  final int x;

  final int y;

  String get answerCode => '$x,$y';

  @override
  bool operator ==(Object other) =>
      other is GridPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

GridPoint? gridPointFromAnswer(String code) {
  final parts = code.split(',');

  if (parts.length != 2) return null;

  final x = int.tryParse(parts[0].trim());

  final y = int.tryParse(parts[1].trim());

  if (x == null || y == null) return null;

  return GridPoint(x, y);
}

/// x절편·y절편 답 형식: `x:2,y:-1`

String _normalizeInterceptText(String raw) {
  // digital_ink 와 동일 계열 마이너스 통일 (순환 import 피하기 위해 인라인)
  return raw
      .trim()
      .replaceAll(' ', '')
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('—', '-')
      .replaceAll('－', '-')
      .replaceAll('﹣', '-')
      .replaceAll('‐', '-')
      .replaceAll('‑', '-')
      .replaceAll('‒', '-');
}

(String?, String?) parseInterceptAnswer(String raw) {
  final s = _normalizeInterceptText(raw);
  final xMatch = RegExp(r'x\s*[:=]\s*(-?\d+(?:/\d+)?)').firstMatch(s);
  final yMatch = RegExp(r'y\s*[:=]\s*(-?\d+(?:/\d+)?)').firstMatch(s);
  return (xMatch?.group(1), yMatch?.group(1));
}

String formatInterceptAnswer(int xIntercept, int yIntercept) =>
    'x:$xIntercept,y:$yIntercept';

String formatSingleInterceptAnswer({required bool askX, required int value}) =>
    askX ? 'x:$value' : 'y:$value';

bool singleInterceptAnswersEqual(String expected, String user) {
  final e = _normalizeInterceptText(expected);
  final u = _normalizeInterceptText(user);
  if (e == u) return true;
  final ex = RegExp(r'^(x|y)\s*[:=]\s*(-?\d+(?:/\d+)?)$').firstMatch(e);
  final ux = RegExp(r'^(x|y)\s*[:=]\s*(-?\d+(?:/\d+)?)$').firstMatch(u);
  if (ex != null && ux != null) {
    return ex.group(1) == ux.group(1) && ex.group(2) == ux.group(2);
  }
  // 숫자만 입력 (필기) vs x:n / y:n
  if (ex != null) {
    final bare = RegExp(r'^-?\d+(?:/\d+)?$').firstMatch(u);
    if (bare != null && bare.group(0) == ex.group(2)) return true;
  }
  return false;
}

bool interceptAnswersEqual(String expected, String user) {
  final e = parseInterceptAnswer(expected);

  final u = parseInterceptAnswer(user);

  if (e.$1 == null || e.$2 == null || u.$1 == null || u.$2 == null) {
    return false;
  }

  return e.$1 == u.$1 && e.$2 == u.$2;
}

/// 일차함수 식 답: 기울기, y절편 (정수) `m:2,b:1` 또는 분수 기울기 `m:1/2,b:3`
/// (그래프 시각은 오른쪽 graph 탭으로, MC 선택으로 입력)

bool linearEquationAnswersEqual(String expected, String user) {
  if (expected.trim() == user.trim()) return true;

  final eSlope = _readLinearSlope(expected);

  final uSlope = _readLinearSlope(user);

  final eB = _readLinearIntercept(expected);

  final uB = _readLinearIntercept(user);

  if (eSlope == null || uSlope == null || eB == null || uB == null) {
    return false;
  }

  final eBi = int.tryParse(eB);

  final uBi = int.tryParse(uB);

  if (eBi == null || uBi == null) return false;

  return fractionsEqual(eSlope, uSlope) && eBi == uBi;
}

String? _readLinearSlope(String raw) {
  final m = RegExp(r'm:\s*([^,]+)').firstMatch(raw);

  return m?.group(1)?.trim();
}

String? _readLinearIntercept(String raw) {
  final b = RegExp(r'b:\s*(-?\d+)').firstMatch(raw);

  return b?.group(1)?.trim();
}

String formatLinearEquationAnswer(String slope, int yIntercept) =>
    'm:$slope,b:$yIntercept';

/// y = (slopeNumerator/slopeDenominator)·x + yIntercept 위의 정수 격자점인지 검사
bool gridPointOnLine(
  GridPoint p, {
  required int slopeNumerator,
  required int slopeDenominator,
  required int yIntercept,
}) {
  if (slopeDenominator == 0) return false;
  return p.y * slopeDenominator ==
      slopeNumerator * p.x + yIntercept * slopeDenominator;
}

List<GridPoint> latticePointsOnLine({
  required int slopeNumerator,
  required int slopeDenominator,
  required int yIntercept,
  required int gridMax,
}) {
  if (slopeDenominator == 0) return const [];

  final points = <GridPoint>[];
  for (var x = -gridMax; x <= gridMax; x++) {
    final yNum = slopeNumerator * x + yIntercept * slopeDenominator;
    if (yNum % slopeDenominator != 0) continue;
    final y = yNum ~/ slopeDenominator;
    if (y < -gridMax || y > gridMax) continue;
    final point = GridPoint(x, y);
    if (!gridPointOnLine(
      point,
      slopeNumerator: slopeNumerator,
      slopeDenominator: slopeDenominator,
      yIntercept: yIntercept,
    )) {
      continue;
    }
    points.add(point);
  }
  return points;
}

/// 기울기 보조선용: 직선 위 두 정수 격자점 (Δx > 0)
(GridPoint, GridPoint)? pickDeltaHintPair(List<GridPoint> lattice) {
  if (lattice.length < 2) return null;
  final sorted = List<GridPoint>.from(lattice)
    ..sort((a, b) => a.x.compareTo(b.x));

  for (var i = 0; i < sorted.length; i++) {
    for (var j = i + 1; j < sorted.length; j++) {
      final a = sorted[i];
      final b = sorted[j];
      final dx = b.x - a.x;
      if (dx <= 0 || dx > 6) continue;
      return (a, b);
    }
  }
  return null;
}

PlaneRegion workOverlayRegionForPoints(GridPoint a, GridPoint b) {
  final inQ1 = a.x > 0 && a.y > 0 && b.x > 0 && b.y > 0;

  final inQ2 = a.x < 0 && a.y > 0 && b.x < 0 && b.y > 0;

  final inQ3 = a.x < 0 && a.y < 0 && b.x < 0 && b.y < 0;

  final inQ4 = a.x > 0 && a.y < 0 && b.x > 0 && b.y < 0;

  if (inQ1) return PlaneRegion.q3;

  if (inQ2) return PlaneRegion.q4;

  if (inQ3) return PlaneRegion.q1;

  if (inQ4) return PlaneRegion.q2;

  return PlaneRegion.q3;
}

/// 직선 여러 개(기울기 순위 등) — [index]는 ①=1 … ⑤=5
class GraphLineDescriptor {
  const GraphLineDescriptor({
    required this.index,
    required this.slopeNumerator,
    required this.slopeDenominator,
    required this.yIntercept,
  });

  final int index;
  final int slopeNumerator;
  final int slopeDenominator;
  final int yIntercept;
}

class ParabolaDescriptor {
  const ParabolaDescriptor({
    required this.index,
    required this.aNumerator,
    required this.aDenominator,
    this.b = 0,
    this.c = 0,
    this.showVertex = false,
  });

  final int index;
  final int aNumerator;
  final int aDenominator;
  final int b;
  final int c;
  final bool showVertex;

  double get aValue =>
      aDenominator == 0 ? 0.0 : aNumerator / aDenominator;

  double yAt(double x) => aValue * x * x + b * x + c;

  double get vertexX {
    final a = aValue;
    if (a == 0) return 0;
    return -b / (2 * a);
  }

  double get vertexY => yAt(vertexX);

  /// y=0 실근 (없으면 빈 리스트). a·b·c 정수 계수 기준.
  List<double> realRoots() {
    final aN = aNumerator;
    final aD = aDenominator == 0 ? 1 : aDenominator;
    // (aN/aD)x² + bx + c = 0 → aN x² + b·aD x + c·aD = 0
    final A = aN;
    final B = b * aD;
    final C = c * aD;
    if (A == 0) {
      if (B == 0) return const [];
      return [-C / B];
    }
    final disc = B * B - 4 * A * C;
    if (disc < 0) return const [];
    final s = math.sqrt(disc.toDouble());
    final r1 = (-B + s) / (2 * A);
    final r2 = (-B - s) / (2 * A);
    if (disc == 0) return [r1];
    return r1 <= r2 ? [r1, r2] : [r2, r1];
  }
}

/// 포물선·참고점이 격자 안에 보이도록 대칭 격자 반경을 계산.
///
/// 꼭짓점·x절편·y절편 등 **핵심 점**이 기본 격자 밖일 때만 확장합니다.
/// (팔 끝 y까지 맞추면 y=x² 도 과도하게 확대되므로 핵심 점만 사용)
///
/// 예: y=x²+5x-6 의 꼭짓점 y≈-12.25 → ±10 범위에서는 그래프가 일부 잘릴 수
/// 있으므로 문제 생성 시 핵심 점이 ±10 안에 오도록 구성한다.
int functionGridExtentFor({
  List<ParabolaDescriptor> parabolas = const [],
  Iterable<GridPoint> points = const [],
  int fallback = kFunctionGridMax,
  int minExtent = 4,
  int maxExtent = 10,
}) {
  var need = 0.0;
  for (final p in points) {
    need = math.max(need, p.x.abs().toDouble());
    need = math.max(need, p.y.abs().toDouble());
  }
  for (final para in parabolas) {
    final a = para.aValue;
    if (a == 0) continue;
    final vx = para.vertexX;
    final vy = para.vertexY;
    need = math.max(need, vx.abs());
    need = math.max(need, vy.abs());
    need = math.max(need, para.c.abs().toDouble()); // y절편
    for (final r in para.realRoots()) {
      need = math.max(need, r.abs());
    }
    // 꼭짓점 바로 옆 소폭만 (형태 확인용, 과도 확대 방지)
    for (final dx in const [0.5, 1.0]) {
      need = math.max(need, para.yAt(vx + dx).abs());
      need = math.max(need, para.yAt(vx - dx).abs());
    }
  }
  if (need <= 0) return fallback;
  // 핵심 점이 기본 격자 안이면 확대하지 않음
  if (need + 0.5 <= fallback) return fallback;
  return (need + 1.2).ceil().clamp(minExtent, maxExtent);
}

const _choiceLabels = '①②③④⑤';

/// ①~⑤ 또는 1~5 숫자로 보기 번호 파싱
int? parseChoiceAnswer(String raw) {
  final t = raw.trim();
  if (t.length == 1 && _choiceLabels.contains(t)) {
    return _choiceLabels.indexOf(t) + 1;
  }
  return int.tryParse(t);
}

bool choiceAnswersEqual(String expected, String user) {
  final e = int.tryParse(expected.trim());
  final u = parseChoiceAnswer(user);
  return e != null && u != null && e == u;
}

/// 기울기 계수만 (정수 또는 `1/2`, `-1/2`). `(-1/2)` 괄호 묶음은 쓰지 않는다.
String formatFunctionSlope(int num, int den) {
  if (den == 0) return '$num';
  final g = num.gcd(den).abs();
  var n = num ~/ g;
  var d = den ~/ g;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  if (d == 1) return '$n';
  return '$n/$d';
}

/// 일차함수 mx 항. 분수 기울기는 `1/2 x`처럼 x 앞에 칸을 둬
/// `1/2x` → 1/(2x) 로 오인·오렌더되지 않게 한다.
String formatLinearMx(int num, int den) {
  if (den == 0) return '${num}x';
  final g = num.gcd(den).abs();
  var n = num ~/ g;
  var d = den ~/ g;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  if (d == 1) {
    if (n == 1) return 'x';
    if (n == -1) return '-x';
    return '${n}x';
  }
  return '$n/$d x';
}

/// ①~⑤. 이론 참고 그래프처럼 index가 1~5가 아니면 null.
String? graphChoiceMark(int index) {
  if (index < 1 || index > 5) return null;
  return _choiceLabels[index - 1];
}

String graphLineOptionLabel(GraphLineDescriptor line) {
  final b = line.yIntercept;
  final bPart = b == 0 ? '' : (b > 0 ? '+$b' : '$b');
  final mx = formatLinearMx(line.slopeNumerator, line.slopeDenominator);
  final mark = graphChoiceMark(line.index);
  return mark == null ? 'y=$mx$bPart' : '$mark  y=$mx$bPart';
}

/// 기울기 순위(M-FN-04): 식 없이 번호만. 값은 그래프에서 비교한다.
String graphLineChoiceOnlyLabel(GraphLineDescriptor line) {
  return graphChoiceMark(line.index) ?? '${line.index}번 직선';
}

/// 기울기 순위 문제 본문(보기 목록 제외)
String slopeRankQuestionStem(String question) {
  final stemLines = <String>[];
  for (final line in question.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.startsWith('①')) break;
    if (trimmed.contains('(답: 번호만')) continue;
    stemLines.add(line);
  }
  return stemLines.join('\n').trim();
}

int compareSlopes(int n1, int d1, int n2, int d2) {
  if (d1 == 0 || d2 == 0) return 0;
  return n1 * d2 - n2 * d1;
}

/// |n1/d1| 과 |n2/d2| 비교 — 양수면 첫 번째 절대값이 더 큼
int compareAbsoluteSlopes(int n1, int d1, int n2, int d2) {
  if (d1 == 0 || d2 == 0) return 0;
  final a1 = n1.abs() * d2;
  final a2 = n2.abs() * d1;
  return a1.compareTo(a2);
}

/// M-FN-04 기울기 순위 문제 유형
enum SlopeRankCriterion {
  /// 기울기가 N번째로 큰
  signedRank,

  /// 기울기 절대값이 가장 큰
  absoluteLargest,

  /// x축에 가장 가까운 (|기울기|가 가장 작은)
  closestToXAxis,

  /// y축에 가장 가까운 (|기울기|가 가장 큰)
  closestToYAxis,
}

class FunctionProblemExtras {
  const FunctionProblemExtras({
    required this.kind,

    this.region,

    this.targetPoint,

    this.slopeNumerator,

    this.slopeDenominator,

    this.yIntercept = 0,

    this.hintPoint1,

    this.hintPoint2,

    this.showGraph = true,

    this.showDeltaHints = false,

    this.latticePoints = const [],

    this.showLatticeDots = false,

    this.graphPoint1,

    this.graphPoint2,

    this.workOverlayRegion,

    this.systemLines,

    this.graphLines = const [],
    this.parabolas = const [],

    this.askXIntercept = true,

    this.showPointCoordinates = false,

    this.xIntercept,

    this.slopeRankCriterion,
  });

  final FunctionQuizKind kind;

  final PlaneRegion? region;

  final GridPoint? targetPoint;

  final int? slopeNumerator;

  final int? slopeDenominator;

  final int yIntercept;

  final GridPoint? hintPoint1;

  final GridPoint? hintPoint2;

  /// false 이면 문제 아래·탭 그래프를 그리지 않는다.
  final bool showGraph;

  final bool showDeltaHints;

  final List<GridPoint> latticePoints;

  final bool showLatticeDots;

  final GridPoint? graphPoint1;

  final GridPoint? graphPoint2;

  final PlaneRegion? workOverlayRegion;

  final String? systemLines;

  final List<GraphLineDescriptor> graphLines;

  final List<ParabolaDescriptor> parabolas;

  /// [lineInterceptSingle]에서 x절편을 묻는지(y절편이면 false)
  final bool askXIntercept;

  /// 기울기 그래프 격자점·보조점 옆에 (x, y) 좌표 표시
  final bool showPointCoordinates;

  /// x절편 (y=0인 점의 x좌표)
  final int? xIntercept;

  /// [slopeRank] 문제의 비교 기준
  final SlopeRankCriterion? slopeRankCriterion;
}

bool functionAnswersEqual(String expected, String user, FunctionQuizKind kind) {
  switch (kind) {
    case FunctionQuizKind.planeRegion:
      return expected.trim().toUpperCase() == user.trim().toUpperCase();

    case FunctionQuizKind.plotPoint:
      final e = gridPointFromAnswer(expected);

      final u = gridPointFromAnswer(user);

      return e != null && u != null && e == u;

    case FunctionQuizKind.interceptFromEquation:
    case FunctionQuizKind.lineInterceptSingle:
      if (singleInterceptAnswersEqual(expected, user)) return true;
      final e = _normalizeInterceptText(expected);
      final u = _normalizeInterceptText(user);
      final bare = RegExp(r'^(x|y)\s*[:=]\s*(-?\d+)$').firstMatch(e);
      if (bare != null && u == bare.group(2)) return true;
      // 필기 오인식 잔여 제거 후 재비교
      final uNum = RegExp(r'^-?\d+$').firstMatch(u)?.group(0);
      if (bare != null && uNum != null && uNum == bare.group(2)) return true;
      return false;

    case FunctionQuizKind.slopeProportional:
    case FunctionQuizKind.slopeFromGraph:
    case FunctionQuizKind.slopeFromIntercepts:
      final e = _normalizeInterceptText(expected);
      final u = _normalizeInterceptText(user);
      if (fractionsEqual(e, u)) return true;
      return numericAnswersEqual(e, u);

    case FunctionQuizKind.slopeRank:
      if (choiceAnswersEqual(expected, user)) return true;
      if (fractionsEqual(expected, user)) return true;
      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.linearFromTwoPoints:
      return choiceAnswersEqual(expected, user);

    case FunctionQuizKind.linearFromIntercepts:
      if (choiceAnswersEqual(expected, user)) return true;
      return linearEquationAnswersEqual(expected, user);

    case FunctionQuizKind.twoLineQuadArea:
    case FunctionQuizKind.twoLineTriArea:
      if (choiceAnswersEqual(expected, user)) return true;
      if (fractionsEqual(expected, user)) return true;
      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.lineIntersection:
      return choiceAnswersEqual(expected, user);

    case FunctionQuizKind.interceptTriangleArea:
      if (choiceAnswersEqual(expected, user)) return true;
      if (fractionsEqual(expected, user)) return true;
      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.areaToIntercept:
      if (choiceAnswersEqual(expected, user)) return true;
      if (fractionsEqual(expected, user)) return true;
      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.linearIdentify:
    case FunctionQuizKind.quadraticIdentify:
    case FunctionQuizKind.quadraticACompare:
    case FunctionQuizKind.quadraticAFromPoint:
    case FunctionQuizKind.quadraticGraphChoice:
      return expected.trim() == user.trim();
  }
}
