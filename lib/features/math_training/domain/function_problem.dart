import 'package:morpheusmath/features/math_training/domain/math_utils.dart';



/// 좌표 찍기(H-FN-02) 격자 범위 — 칸을 크게 해 터치 정확도 향상

const kFunctionPlotGridMax = 5;



/// 좌표평면 구분·기울기 그래프 격자 범위

const kFunctionGridMax = 7;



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
}



enum PlaneRegion {

  q1,

  q2,

  q3,

  q4,

  xAxis,

  yAxis,

  origin,

}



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

(String?, String?) parseInterceptAnswer(String raw) {

  final xMatch = RegExp(r'x:\s*(-?\d+)').firstMatch(raw);

  final yMatch = RegExp(r'y:\s*(-?\d+)').firstMatch(raw);

  return (xMatch?.group(1), yMatch?.group(1));

}



String formatInterceptAnswer(int xIntercept, int yIntercept) =>
    'x:$xIntercept,y:$yIntercept';

String formatSingleInterceptAnswer({required bool askX, required int value}) =>
    askX ? 'x:$value' : 'y:$value';

bool singleInterceptAnswersEqual(String expected, String user) {
  final e = expected.trim();
  final u = user.trim();
  if (e == u) return true;
  final ex = RegExp(r'^(x|y):\s*(-?\d+)$').firstMatch(e);
  final ux = RegExp(r'^(x|y):\s*(-?\d+)$').firstMatch(u);
  if (ex == null || ux == null) return false;
  return ex.group(1) == ux.group(1) && ex.group(2) == ux.group(2);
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

String formatFunctionSlope(int num, int den) {
  if (den == 1) return num == 1 ? '' : '$num';
  if (num == 1) return '1/$den';
  if (num == -1) return '-1/$den';
  return '$num/$den';
}

String graphLineOptionLabel(GraphLineDescriptor line) {
  final b = line.yIntercept;
  final bPart = b == 0 ? '' : (b > 0 ? '+$b' : '$b');
  return '${_choiceLabels[line.index - 1]} y=${formatFunctionSlope(line.slopeNumerator, line.slopeDenominator)}x$bPart';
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

int compareSlopes(
  int n1,
  int d1,
  int n2,
  int d2,
) {
  if (d1 == 0 || d2 == 0) return 0;
  return n1 * d2 - n2 * d1;
}

/// |n1/d1| 과 |n2/d2| 비교 — 양수면 첫 번째 절대값이 더 큼
int compareAbsoluteSlopes(
  int n1,
  int d1,
  int n2,
  int d2,
) {
  if (d1 == 0 || d2 == 0) return 0;
  final a1 = n1.abs() * d2;
  final a2 = n2.abs() * d1;
  return a1.compareTo(a2);
}

/// H-FN-04 기울기 순위 문제 유형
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

    this.showDeltaHints = false,

    this.latticePoints = const [],

    this.showLatticeDots = false,

    this.graphPoint1,

    this.graphPoint2,

    this.workOverlayRegion,

    this.systemLines,

    this.graphLines = const [],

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

  final bool showDeltaHints;

  final List<GridPoint> latticePoints;

  final bool showLatticeDots;

  final GridPoint? graphPoint1;

  final GridPoint? graphPoint2;

  final PlaneRegion? workOverlayRegion;

  final String? systemLines;

  final List<GraphLineDescriptor> graphLines;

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
      if (singleInterceptAnswersEqual(expected, user)) return true;
      final bare = RegExp(r'^(x|y):\s*(-?\d+)$').firstMatch(expected.trim());
      if (bare != null && user.trim() == bare.group(2)) return true;
      return false;

    case FunctionQuizKind.lineInterceptSingle:
      if (singleInterceptAnswersEqual(expected, user)) return true;
      final bare = RegExp(r'^(x|y):\s*(-?\d+)$').firstMatch(expected.trim());
      if (bare != null && user.trim() == bare.group(2)) return true;
      return false;

    case FunctionQuizKind.slopeProportional:
    case FunctionQuizKind.slopeFromGraph:
    case FunctionQuizKind.slopeFromIntercepts:

      if (fractionsEqual(expected, user)) return true;

      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.slopeRank:
      if (choiceAnswersEqual(expected, user)) return true;
      if (fractionsEqual(expected, user)) return true;
      return numericAnswersEqual(expected, user);

    case FunctionQuizKind.linearFromTwoPoints:
      return choiceAnswersEqual(expected, user);

    case FunctionQuizKind.linearFromIntercepts:

      return linearEquationAnswersEqual(expected, user);

    case FunctionQuizKind.linearIdentify:

      return expected.trim() == user.trim();

  }

}

