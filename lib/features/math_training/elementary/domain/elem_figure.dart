/// 초등 개념·연산 화면에서 쓰는 그림 사양(데이터만).
///
/// 이미지 파일 대신 Flutter 위젯·CustomPainter 로 그린다. 그리는 쪽은
/// `presentation/elem_figure_view.dart` 의 `ElemFigureView`.
/// 숫자(개수)만 바꾸면 그림이 따라 바뀐다.
library;

import 'dart:math' as math;

/// 사물 묶음에 쓰는 생활 사물.
enum ElemThing {
  cookie('과자', '개'),
  car('자동차', '대'),
  shoe('신발', '켤레'),
  tangerine('귤', '개'),
  apple('사과', '개'),
  block('블록', '개'),
  person('사람', '명'),
  coin('동전', '개'),
  book('동화책', '권'),
  milk('우유', '개'),
  crayon('크레용', '자루'),
  bread('빵', '개'),
  ball('공', '개'),
  flower('꽃', '송이'),
  balloon('풍선', '개'),
  candy('사탕', '개');

  const ElemThing(this.nameKo, this.counter);

  final String nameKo;

  /// 세는 말(개·대·명·권·자루…).
  final String counter;
}

/// 사물 한 묶음. [faded] 개는 흐리게(덜어 낸 것), [hidden] 개는 점선 빈칸(□)으로 그린다.
class ElemGroup {
  const ElemGroup(this.thing, this.count, {this.faded = 0, this.hidden = 0});

  final ElemThing thing;
  final int count;
  final int faded;
  final int hidden;
}

/// 입체·평면 모양.
enum ElemShape {
  box('상자 모양'),
  cylinder('둥근기둥 모양'),
  sphere('공 모양'),
  triangle('삼각형 모양'),
  square('사각형 모양'),
  circle('원 모양'),
  quad('사각형'),
  openTriangle('열린 모양'),
  roundSquare('굽은 선이 있는 모양');

  const ElemShape(this.labelKo);

  final String labelKo;
}

enum ElemCompareKind { length, height, weight, capacity, area }

sealed class ElemFigure {
  const ElemFigure({this.caption = ''});

  /// 그림 아래 짧은 설명(학생이 읽는 글이 아니어도 됨).
  final String caption;
}

/// 다른 과목(과학 등)이 등록한 그림. 원고 `그림: ext:이름:값1,값2` 로 쓴다.
/// 그리는 쪽은 `presentation/elem_external_figure.dart` 의 [ElemExternalFigures] 등록표.
/// 수학 그림 사양은 건드리지 않고, 과목별 그림(움직임 · 조작 카드)을 같은 개념 틀에 끼워 넣기 위한 칸이다.
class ElemExternalFigure extends ElemFigure {
  const ElemExternalFigure(this.name, {this.args = const [], super.caption});

  /// 등록 이름(예: `sci_layers`).
  final String name;

  /// 이름 뒤 `:` 다음을 쉼표로 나눈 값.
  final List<String> args;
}

/// 등록된 [ElemExternalFigure] 이름표(데이터 쪽에서 원고 검사에 쓴다). 그리는 쪽이 등록할 때 함께 채운다.
abstract final class ElemExternalFigureNames {
  static final Set<String> _names = {};

  static void add(String name) => _names.add(name);

  static bool known(String name) => _names.contains(name);
}

/// 사물 묶음. [joiner] 가 있으면 묶음 사이에 기호(+, −, →)를 둔다.
/// [merged] 이면 모든 묶음을 한 접시(상자)에 모아 그린다.
class ElemGroupsFigure extends ElemFigure {
  const ElemGroupsFigure(
    this.groups, {
    this.joiner,
    this.merged = false,
    this.showCounts = false,
    super.caption,
  });

  final List<ElemGroup> groups;
  final String? joiner;
  final bool merged;
  final bool showCounts;
}

/// 10칸 틀. [first] 개는 진한 색, [second] 개는 다른 색, [faded] 개는 덜어 낸 것.
/// 합이 10을 넘으면 틀을 두 개 그린다.
class ElemTenFrameFigure extends ElemFigure {
  const ElemTenFrameFigure({
    required this.first,
    this.second = 0,
    this.faded = 0,
    super.caption,
  });

  final int first;
  final int second;
  final int faded;
}

/// 가르기 나무(전체-부분). null 인 칸은 □ 로 그린다.
class ElemPartWholeFigure extends ElemFigure {
  const ElemPartWholeFigure({this.whole, this.left, this.right, super.caption});

  final int? whole;
  final int? left;
  final int? right;
}

/// 수 막대(십 모형 막대 + 낱개). [rows] 한 줄이 수 하나, 줄 사이에 [op].
class ElemTensOnesFigure extends ElemFigure {
  const ElemTensOnesFigure(this.rows, {this.op, this.fadedOnes = 0, super.caption});

  /// (십 막대 수, 낱개 수)
  final List<(int, int)> rows;
  final String? op;

  /// 마지막 줄 낱개 가운데 흐리게(덜어 낸) 그릴 개수.
  final int fadedOnes;
}

/// 수직선. [start] 에서 [jumps] 만큼 차례로 뛴다(음수면 왼쪽).
class ElemNumberLineFigure extends ElemFigure {
  const ElemNumberLineFigure({
    required this.min,
    required this.max,
    this.start,
    this.jumps = const [],
    this.marks = const [],
    super.caption,
  });

  final int min;
  final int max;
  final int? start;
  final List<int> jumps;

  /// 동그라미로 표시할 수.
  final List<int> marks;
}

/// 모형 시계.
class ElemClockFigure extends ElemFigure {
  const ElemClockFigure(this.hour, this.minute, {this.second, super.caption});

  final int hour;
  final int minute;

  /// 초바늘(3학년 「시각과 시간」). 없으면 그리지 않는다.
  final int? second;
}

/// 모양 여러 개를 나란히. [labels] 가 true 면 모양 이름을 아래에 적는다.
class ElemShapesFigure extends ElemFigure {
  const ElemShapesFigure(this.shapes, {this.labels = false, super.caption});

  final List<ElemShape> shapes;
  final bool labels;
}

/// 초1 도형에서 쓰는 일상 물건. 모양이 여러 가지일 수 있는 물건(필통·연필꽂이 등)은
/// 글만으로 내지 않고 이 그림과 함께 낸다.
enum ElemEverydayObject {
  dice('주사위', ElemShape.box),
  tissueBox('휴지 상자', ElemShape.box),
  giftBox('선물 상자', ElemShape.box),
  pencilCase('필통', ElemShape.box),
  fridge('냉장고', ElemShape.box),
  drinkCan('음료 캔', ElemShape.cylinder),
  toiletPaper('두루마리 휴지', ElemShape.cylinder),
  glueStick('딱풀', ElemShape.cylinder),
  drum('북', ElemShape.cylinder),
  pencilHolder('연필꽂이 통', ElemShape.cylinder),
  soccerBall('축구공', ElemShape.sphere),
  marble('구슬', ElemShape.sphere),
  watermelon('수박', ElemShape.sphere),
  basketball('농구공', ElemShape.sphere),
  baseball('야구공', ElemShape.sphere),
  setSquare('삼각자', ElemShape.triangle),
  sandwich('샌드위치 조각', ElemShape.triangle),
  triangleKimbap('삼각김밥', ElemShape.triangle),
  trafficSign('세모 표지판', ElemShape.triangle),
  notebook('공책', ElemShape.square),
  window('창문', ElemShape.square),
  frame('액자', ElemShape.square),
  sketchbook('스케치북', ElemShape.square),
  coin('동전', ElemShape.circle),
  plate('접시', ElemShape.circle),
  clock('시계', ElemShape.circle),
  button('단추', ElemShape.circle);

  const ElemEverydayObject(this.labelKo, this.shape);

  final String labelKo;
  final ElemShape shape;

  static ElemEverydayObject byLabel(String label) =>
      values.firstWhere((o) => o.labelKo == label);
}

/// 일상 물건 아이콘을 나란히. [labels] 가 true 면 물건 이름을 아래에 적는다.
class ElemObjectsFigure extends ElemFigure {
  const ElemObjectsFigure(this.items, {this.labels = true, super.caption});

  final List<ElemEverydayObject> items;
  final bool labels;
}

/// 두(세) 물건 비교. [values] 는 길이·무게·양·넓이의 상대값, [names] 는 이름.
class ElemCompareFigure extends ElemFigure {
  const ElemCompareFigure(
    this.kind,
    this.values,
    this.names, {
    super.caption,
  });

  final ElemCompareKind kind;
  final List<int> values;
  final List<String> names;
}

/// 규칙 배열. [tokens] 의 원소는 `r`,`b`,`y`,`g`(색 동그라미), `△`,`□`,`○`(모양),
/// 또는 수(문자열). [blank] 칸은 □ 로 그린다.
class ElemPatternFigure extends ElemFigure {
  const ElemPatternFigure(this.tokens, {this.blank, super.caption});

  final List<String> tokens;
  final int? blank;
}

/// 점 묶음 힌트(●●●● + ●●●). 문장제 2단계 힌트용.
class ElemDotsFigure extends ElemFigure {
  const ElemDotsFigure(this.counts, {this.op = '+', this.fadedLast = 0, super.caption});

  final List<int> counts;
  final String op;

  /// 마지막 묶음 가운데 흐리게 그릴 개수(뺄셈 힌트).
  final int fadedLast;
}

/// 그림 여러 개를 가로로 나란히(예: 가르기 나무 두 개).
class ElemRowFigure extends ElemFigure {
  const ElemRowFigure(this.children, {this.joiner, super.caption});

  final List<ElemFigure> children;

  /// 그림 사이 기호(예: →). 없으면 간격만 둔다.
  final String? joiner;
}

// ───────────────────────── 2학년에서 더한 그림 ─────────────────────────

/// 자릿값 모형: 천 모형(큰 정육면체), 백 모형(판), 십 모형(막대), 일 모형(낱개).
/// [rows] 가 둘 이상이면 줄마다 수 하나를 그리고 줄 사이에 [op] 를 둔다.
class ElemPlaceValueFigure extends ElemFigure {
  const ElemPlaceValueFigure({
    this.thousands = 0,
    this.hundreds = 0,
    this.tens = 0,
    this.ones = 0,
    super.caption,
  });

  final int thousands;
  final int hundreds;
  final int tens;
  final int ones;
}

/// 쌓기나무. [columns] 는 왼쪽부터 한 칸씩, 문자열은 아래층부터 색 글자.
/// 색 글자: `w` 나무색, `r` 빨강, `b` 파랑, `y` 노랑, `g` 초록.
class ElemCubesFigure extends ElemFigure {
  const ElemCubesFigure(this.columns, {super.caption});

  final List<String> columns;
}

/// 자로 재기. 물건 막대를 자 위에 [start] cm 눈금부터 [length] cm 만큼 그린다.
/// [about] 이 true 면 끝이 눈금 사이(약)에 오도록 0.3 cm 를 더 그린다.
class ElemRulerFigure extends ElemFigure {
  const ElemRulerFigure({
    required this.length,
    this.start = 0,
    this.maxCm = 15,
    this.about = false,
    this.label = '',
    super.caption,
  });

  final int length;
  final int start;
  final int maxCm;
  final bool about;
  final String label;
}

/// 여러 가지 단위로 재기. 물건 막대 아래 단위(클립·지우개·뼘)를 [count] 번 이어 그린다.
class ElemUnitMeasureFigure extends ElemFigure {
  const ElemUnitMeasureFigure(this.count, {this.unit = '클립', this.label = '', super.caption});

  final int count;
  final String unit;
  final String label;
}

/// 몇 m 몇 cm 띠. 1 m 칸 [meters] 개와 [cm] 만큼의 조각.
class ElemTapeFigure extends ElemFigure {
  const ElemTapeFigure(this.meters, this.cm, {super.caption});

  final int meters;
  final int cm;
}

/// 분류할 물건들. 항목은 색 글자 + 모양 글자(`r△`, `b○`, `y□`).
class ElemSortFigure extends ElemFigure {
  const ElemSortFigure(this.items, {super.caption});

  final List<String> items;
}

/// 표. 첫 줄은 머리글. [blankRow]·[blankCol] 칸은 □ 로 그린다(머리글 아래 0번 줄부터).
class ElemTableFigure extends ElemFigure {
  const ElemTableFigure(this.header, this.rows, {this.blankRow, this.blankCol, super.caption});

  final List<String> header;
  final List<List<String>> rows;
  final int? blankRow;
  final int? blankCol;
}

/// ○ 그래프. 항목마다 아래에서 위로 [mark] 를 [counts] 개 쌓는다.
class ElemGraphFigure extends ElemFigure {
  const ElemGraphFigure(this.labels, this.counts, {this.mark = '○', super.caption});

  final List<String> labels;
  final List<int> counts;
  final String mark;
}

/// 배열(줄 × 칸). 곱셈 힌트. [thing] 이 있으면 사물 아이콘, 없으면 점.
class ElemArrayFigure extends ElemFigure {
  const ElemArrayFigure(this.rows, this.cols, {this.thing, super.caption});

  final int rows;
  final int cols;
  final ElemThing? thing;
}

/// 달력 한 달. [firstWeekday] 0 = 일요일. [marks] 는 동그라미 칠 날짜.
class ElemCalendarFigure extends ElemFigure {
  const ElemCalendarFigure({
    required this.month,
    required this.days,
    this.firstWeekday = 0,
    this.marks = const [],
    this.blank,
    super.caption,
  });

  final int month;
  final int days;
  final int firstWeekday;
  final List<int> marks;

  /// □ 로 가릴 날짜.
  final int? blank;
}


// ───────────────────────── 3~6학년 그림 ─────────────────────────

enum ElemFracShape { bar, circle, grid }

/// 분수 그림: 전체 [wholes] 개를 각각 [den] 등분하고 앞에서부터 [num] 칸을 칠한다.
/// [grid] 는 10 × 10 모눈(소수 두 자리, 백분율)에 쓴다.
class ElemFractionFigure extends ElemFigure {
  const ElemFractionFigure(this.num, this.den, {this.wholes = 1, this.shape = ElemFracShape.bar, super.caption});

  final int num;
  final int den;
  final int wholes;
  final ElemFracShape shape;
}

/// 다각형·각·도형 그림. 점은 0~1 좌표(왼쪽 위가 0,0).
/// [sideLabels] 는 i번째 변(점 i → i+1)에 붙일 글자, [rightAngles] 는 직각 표시할 꼭짓점 번호.
/// [extra] 는 점선으로 그을 선(높이·대각선·대칭축), [closed] 가 false 면 꺾은선(각)으로 그린다.
class ElemPolyFigure extends ElemFigure {
  const ElemPolyFigure(
    this.points, {
    this.sideLabels = const [],
    this.vertexLabels = const [],
    this.rightAngles = const [],
    this.extra = const [],
    this.closed = true,
    this.fill = true,
    super.caption,
  });

  final List<(double, double)> points;
  final List<String> sideLabels;
  final List<String> vertexLabels;
  final List<int> rightAngles;
  final List<((double, double), (double, double))> extra;
  final bool closed;
  final bool fill;
}

/// 직선·선분·반직선. [kind] 는 'line' · 'segment' · 'ray' · 'perpendicular' · 'parallel' · 'transversal' · 'intersect' · 'foot'.
class ElemLinesFigure extends ElemFigure {
  const ElemLinesFigure(this.kind, {this.labels = const ['ㄱ', 'ㄴ'], super.caption});

  final String kind;
  final List<String> labels;
}

/// 각 하나(도). [showValue] 면 각도를 적는다.
class ElemAngleFigure extends ElemFigure {
  const ElemAngleFigure(this.degrees, {this.showValue = false, super.caption});

  final int degrees;
  final bool showValue;
}

/// 원: 중심·반지름·지름 표시.
class ElemCircleFigure extends ElemFigure {
  const ElemCircleFigure({this.radiusLabel = '', this.diameterLabel = '', this.showCenter = true, super.caption});

  final String radiusLabel;
  final String diameterLabel;
  final bool showCenter;
}

/// 막대그래프(세로). [step] 은 눈금 한 칸의 크기.
class ElemBarGraphFigure extends ElemFigure {
  const ElemBarGraphFigure(this.labels, this.values, {this.step = 1, this.unit = '', this.histogram = false, super.caption});

  final List<String> labels;
  final List<int> values;
  final int step;
  final String unit;

  /// 히스토그램이면 막대 사이 틈이 없고, 가로축에 계급 경계를 적는다.
  final bool histogram;
}

/// 꺾은선그래프. [values] 는 시간 순서.
class ElemLineGraphFigure extends ElemFigure {
  const ElemLineGraphFigure(this.labels, this.values, {this.step = 1, this.unit = '', super.caption});

  final List<String> labels;
  final List<int> values;
  final int step;
  final String unit;
}

/// 그림그래프: 큰 그림 하나가 [big], 작은 그림 하나가 [small].
class ElemPictureGraphFigure extends ElemFigure {
  const ElemPictureGraphFigure(this.labels, this.values, {this.big = 10, this.small = 1, super.caption});

  final List<String> labels;
  final List<int> values;
  final int big;
  final int small;
}

/// 모눈 위 점 옮기기. [from] → [to] (열, 행), 0부터.
class ElemGridMoveFigure extends ElemFigure {
  const ElemGridMoveFigure(this.cols, this.rows, this.from, {this.to, super.caption});

  final int cols;
  final int rows;
  final (int, int) from;
  final (int, int)? to;
}

/// 평면도형의 이동: 기준 조각과 [transform] 한 조각을 나란히 그린다.
/// 'slide' · 'flipH'(오른쪽으로 뒤집기) · 'flipV'(아래로 뒤집기) · 'rot90' · 'rot180' · 'rot270'(시계 방향).
class ElemTileFigure extends ElemFigure {
  const ElemTileFigure(this.transform, {this.showResult = true, super.caption});

  final String transform;
  final bool showResult;
}

/// 저울·비커 눈금. [kind] 'scale'(무게) 또는 'beaker'(들이). [value]·[max] 는 작은 단위(g, mL).
class ElemGaugeFigure extends ElemFigure {
  const ElemGaugeFigure(this.kind, this.value, this.max, {super.caption});

  final String kind;
  final int value;
  final int max;
}

/// 직육면체(겨냥도). 길이 글자를 가로·세로·높이에 붙인다.
class ElemCuboidFigure extends ElemFigure {
  const ElemCuboidFigure({this.w = '', this.d = '', this.h = '', this.cube = false, super.caption});

  final String w;
  final String d;
  final String h;
  final bool cube;
}

/// 입체도형. [kind] 'prism' · 'pyramid' · 'cylinder' · 'cone' · 'sphere', [sides] 는 밑면 변의 수.
class ElemSolidFigure extends ElemFigure {
  const ElemSolidFigure(this.kind, {this.sides = 4, super.caption});

  final String kind;
  final int sides;
}

/// 입체도형의 전개도. [kind] 는 'cube' · 'prism' · 'cylinder' · 'cone'.
class ElemNetFigure extends ElemFigure {
  const ElemNetFigure(this.kind, {this.sides = 4, super.caption});

  final String kind;
  final int sides;
}

/// 띠그래프·원그래프(백분율). [pie] 면 원그래프.
class ElemRatioGraphFigure extends ElemFigure {
  const ElemRatioGraphFigure(this.labels, this.percents, {this.pie = false, super.caption});

  final List<String> labels;
  final List<int> percents;
  final bool pie;
}


/// 두 식의 계산 과정을 나란히 또는 위아래로 비교한다.
class ElemExprCompareFigure extends ElemFigure {
  const ElemExprCompareFigure({
    required this.leftExpr,
    required this.leftSteps,
    required this.leftResult,
    required this.rightExpr,
    required this.rightSteps,
    required this.rightResult,
    this.leftLabel = '',
    this.rightLabel = '',
    this.note = '',
    this.stacked = false,
    this.highlightRight = false,
    super.caption,
  });

  final String leftExpr;
  final List<String> leftSteps;
  final String leftResult;
  final String leftLabel;
  final String rightExpr;
  final List<String> rightSteps;
  final String rightResult;
  final String rightLabel;
  final String note;
  final bool stacked;
  final bool highlightRight;
}

/// 혼합 계산 순서 세 겹 약속과 보기 식.
class ElemOrderFlowFigure extends ElemFigure {
  const ElemOrderFlowFigure({
    this.layers = const ['( ) 안을 먼저', '곱셈 · 나눗셈 (왼쪽부터)', '덧셈 · 뺄셈 (왼쪽부터)'],
    this.example = '',
    this.exampleSteps = const [],
    this.exampleResult = '',
    super.caption,
  });

  final List<String> layers;
  final String example;
  final List<String> exampleSteps;
  final String exampleResult;
}

/// 좌표평면(중등). 눈금은 −[range]~[range]. [points] 는 (이름, x, y),
/// [slopes] 는 원점을 지나는 직선 y = a·x 의 a, [hyperbolas] 는 반비례 y = k/x 의 k,
/// [lines] 는 일차함수 y = a·x + b 의 (a, b)(눈금 범위 밖은 잘라 그린다),
/// [verticals] 는 y축에 평행한 직선 x = k 의 k. 직선이 여럿이면 [lines] → [verticals] 순서로 색을 바꿔 그린다.
/// [curves] 는 고1 유리함수 · 무리함수 곡선([ElemPlaneCurve]).
class ElemPlaneFigure extends ElemFigure {
  const ElemPlaneFigure({
    this.range = 5,
    this.points = const [],
    this.slopes = const [],
    this.hyperbolas = const [],
    this.lines = const [],
    this.verticals = const [],
    this.parabolas = const [],
    this.curves = const [],
    this.circles = const [],
    this.grid = true,
    this.labels = const [],
    this.piTicks = false,
    this.view,
    this.segs = const [],
    this.tris = const [],
    this.rights = const [],
    this.notes = const [],
    this.dots = const [],
    this.guideBoard = false,
    this.numberLine = false,
    this.labelFontFamily,
    this.functionPlotAxisScale = false,
    this.functionPlotAxisRatioCap = 6.0,
    this.functionPlotSparseGrid = false,
    super.caption,
  });

  final int range;
  final String? labelFontFamily;
  /// Function plots only: separate labeled x/y scales; never for geometric length or angle comparisons.
  final bool functionPlotAxisScale;
  /// Opt-in only for non-geometric function plots with unequal labeled axis units.
  final double functionPlotAxisRatioCap;
  final bool functionPlotSparseGrid;

  /// 안내 그래프(개념 화면 왼쪽 판): 눈금 범위를 (xmin, xmax, ymin, ymax)로 잘라 보이고(눈금 −[range]~[range] 대신),
  /// 아래 선분 · 삼각형 · 직각 표시 · 글 · 소수 점을 그린다. null 이면 예전 그림 그대로.
  final (double, double, double, double)? view;

  /// 안내 그래프 선분(색 · 실선/점선/굵은선 · 이름표). 두 끝점은 소수도 된다.
  final List<ElemPlaneSeg> segs;

  /// 안내 그래프 색칠한 삼각형(꼭짓점 세 개, 색 번호).
  final List<ElemPlaneTri> tris;

  /// 안내 그래프 직각 표시: (꼭짓점 x, y, 한 변 방향 dx, 다른 변 방향 dy) — 방향은 ±1.
  final List<(double, double, int, int)> rights;

  /// 안내 그래프 글자(근호 · 첨자 포함 가능): (글, x, y, 색 번호).
  final List<(String, double, double, int)> notes;

  /// 안내 그래프 점(이름은 `A(x₁, y₁)` 처럼 길어도 된다): [ElemPlaneDot].
  final List<ElemPlaneDot> dots;

  /// 참이면 개념 화면에서 이 그림과 칠판 식 · 규칙 · 계산 줄을 한 판에 함께 보인다.
  final bool guideBoard;

  /// 참이면 안내 그래프를 수직선(가로축 하나, 모눈 · y축 없음)으로 그린다.
  final bool numberLine;

  bool get isGuide => view != null || segs.isNotEmpty || tris.isNotEmpty || rights.isNotEmpty || notes.isNotEmpty || dots.isNotEmpty;

  /// 거짓이면 모의고사처럼 모눈(격자)과 정수 눈금 글자를 그리지 않는다(축 · 화살표 · x · y · O 는 그린다).
  /// 문제 글에 없는 좌표를 그림에서 읽히지 않게 할 때 쓴다. 기본값 참(예전 그림 그대로).
  final bool grid;

  /// 그림 위 글자 이름표: (글, x, y). 곡선 이름(`y = f(x)`, `y = 2ˣ`)이나 점근선 이름(`y = −1`)처럼
  /// 문제 글에 나온 것만 적는다(정답 · 미지 좌표 금지).
  final List<(String, double, double)> labels;

  /// 참이면 x축 눈금 글자를 {π/2} 단위(π/2, π, 3π/2, 2π, …)로 단다(삼각함수 그래프, 고2 대수).
  final bool piTicks;
  final List<(String, int, int)> points;
  final List<double> slopes;
  final List<double> hyperbolas;
  final List<(double, double)> lines;
  final List<double> verticals;

  /// 이차함수 y = a(x − p)^{2} + q 의 그래프(중3). 이름표는 [ElemParabola] 에 적는다.
  final List<ElemParabola> parabolas;

  /// 유리함수 · 무리함수 곡선(고1). 점근선 · 시작점 표시는 [ElemPlaneCurve] 에 적는다.
  final List<ElemPlaneCurve> curves;

  /// 원(고1 원의 방정식): (중심 x, 중심 y, 반지름). 좌표 눈금 범위 안쪽만 그린다.
  final List<(double, double, double)> circles;
}

/// 안내 그래프 색 번호: 0 파랑 · 1 주황 · 2 초록 · 3 빨강 · 4 보라 · 5 먹색.
const int kElemPlaneColors = 6;

enum ElemSegStyle { solid, dash, bold }

/// 안내 그래프 선분 (x1, y1) – (x2, y2). [label] 은 선분 가운데 옆에 적는다(`√{…}` 근호 가능).
class ElemPlaneSeg {
  const ElemPlaneSeg(this.x1, this.y1, this.x2, this.y2, {this.style = ElemSegStyle.solid, this.color = 0, this.label = '', this.labelAt = 1});

  final double x1, y1, x2, y2;
  final ElemSegStyle style;
  final int color;
  final String label;

  /// 이름표를 선분의 어느 쪽에 둘지: 1 · −1 (선분 진행 방향의 왼쪽/오른쪽 위쪽), 0 선 위.
  final int labelAt;

  @override
  String toString() => '$x1,$y1,$x2,$y2,${style.index},$color,$label,$labelAt';
}

/// 안내 그래프 색칠한 삼각형.
class ElemPlaneTri {
  const ElemPlaneTri(this.x1, this.y1, this.x2, this.y2, this.x3, this.y3, {this.color = 0});
  final double x1, y1, x2, y2, x3, y3;
  final int color;
  @override
  String toString() => '$x1,$y1,$x2,$y2,$x3,$y3,$color';
}

/// 안내 그래프 점: 소수 좌표도 되고, [hollow] 면 속이 빈 점, [name] 은 점 옆에 적는다.
class ElemPlaneDot {
  const ElemPlaneDot(this.name, this.x, this.y, {this.color = 3, this.hollow = false});
  final String name;
  final double x, y;
  final int color;
  final bool hollow;
  @override
  String toString() => '$name,$x,$y,$color,$hollow';
}

/// [ElemPlaneCurve] 의 꼴.
enum ElemPlaneCurveKind { rational, root, sideways, segment, exp, log, trig }

/// 좌표평면 위 고1 함수 곡선. 점근선 · 시작점은 켤 때만 그린다(문제 그림이 답을 미리 보여 주지 않게).
/// - [ElemPlaneCurve.rational] 유리함수 y = k/(x − p) + q. [asymptotes] 가 참이면 점근선 x = p, y = q 를 점선으로 그린다.
/// - [ElemPlaneCurve.root] 무리함수 y = s√(k(x − p)) + q (s = [sign], ±1). [startDot] 이 참이면 시작점 (p, q) 에 점을 찍는다.
/// - [ElemPlaneCurve.sideways] 누운 포물선 x = k(y − q)^{2} + p (함수가 아닌 그래프의 예).
/// - [ElemPlaneCurve.segment] 선분 (p, q) – ([x2], [y2]) (고2 극한 · 연속의 그래프 읽기). 두 끝에 [startMark] · [endMark]로
///   점을 찍는다(0 없음, 1 속이 찬 점 = 그 점의 함숫값, 2 속이 빈 점 = 빠진 점). 두 끝이 같으면 점 하나만 찍는다.
/// - [ElemPlaneCurve.exp] 지수함수 y = k^{x − p} + q (k > 0, k ≠ 1). [asymptotes] 가 참이면 점근선 y = q 를 점선으로 그린다.
/// - [ElemPlaneCurve.log] 로그함수 y = log_{k}(x − p) + q (k > 0, k ≠ 1). [asymptotes] 가 참이면 점근선 x = p 를 점선으로 그린다.
/// - [ElemPlaneCurve.trig] 삼각함수 y = a·f(bθ + c) + d (f = sin · cos · tan, 고2 대수). 그림의 x 한 눈금은 θ = {π/2}이다
///   ([ElemPlaneFigure.piTicks] 로 눈금 글자를 π/2 · π · …로 단다). [asymptotes] 가 참이면 tan 의 점근선을 점선으로 그린다.
class ElemPlaneCurve {
  const ElemPlaneCurve.rational(this.k, this.p, this.q, {this.asymptotes = false})
      : kind = ElemPlaneCurveKind.rational,
        sign = 1,
        startDot = false,
        x2 = 0,
        y2 = 0,
        startMark = 0,
        endMark = 0;

  const ElemPlaneCurve.root(this.k, this.p, this.q, {this.sign = 1, this.startDot = false})
      : kind = ElemPlaneCurveKind.root,
        asymptotes = false,
        x2 = 0,
        y2 = 0,
        startMark = 0,
        endMark = 0;

  const ElemPlaneCurve.sideways(this.k, this.p, this.q)
      : kind = ElemPlaneCurveKind.sideways,
        sign = 1,
        asymptotes = false,
        startDot = false,
        x2 = 0,
        y2 = 0,
        startMark = 0,
        endMark = 0;

  /// 지수함수 y = k^{x − p} + q (고2 대수).
  const ElemPlaneCurve.exp(this.k, this.p, this.q, {this.asymptotes = false})
      : kind = ElemPlaneCurveKind.exp,
        sign = 1,
        startDot = false,
        x2 = 0,
        y2 = 0,
        startMark = 0,
        endMark = 0;

  /// 로그함수 y = log_{k}(x − p) + q (고2 대수).
  const ElemPlaneCurve.log(this.k, this.p, this.q, {this.asymptotes = false})
      : kind = ElemPlaneCurveKind.log,
        sign = 1,
        startDot = false,
        x2 = 0,
        y2 = 0,
        startMark = 0,
        endMark = 0;

  /// 삼각함수 y = [k]·f([p]θ + [x2]) + [q] (θ = x·π/2). [fn]: 0 sin, 1 cos, 2 tan (고2 대수).
  const ElemPlaneCurve.trig(int fn, this.k, this.p, this.x2, this.q, {this.asymptotes = false})
      : kind = ElemPlaneCurveKind.trig,
        sign = 1,
        startDot = false,
        y2 = 0,
        startMark = fn,
        endMark = 0;

  /// 선분 (x1, y1) – (x2, y2). [startMark] · [endMark]: 0 점 없음, 1 속이 찬 점, 2 속이 빈 점.
  const ElemPlaneCurve.segment(double x1, double y1, this.x2, this.y2, {this.startMark = 0, this.endMark = 0})
      : kind = ElemPlaneCurveKind.segment,
        k = 0,
        p = x1,
        q = y1,
        sign = 1,
        asymptotes = false,
        startDot = false;

  final ElemPlaneCurveKind kind;

  /// 유리함수의 k, 무리함수 근호 안 x의 계수, 누운 포물선의 계수.
  final double k;
  final double p;
  final double q;

  /// 무리함수 근호 앞 부호(1 또는 −1).
  final int sign;
  final bool asymptotes;
  final bool startDot;

  /// 선분의 끝점(선분일 때만 씀. 시작점은 ([p], [q])).
  final double x2;
  final double y2;

  /// 선분 두 끝의 점 모양: 0 없음, 1 속이 찬 점, 2 속이 빈 점.
  final int startMark;
  final int endMark;

  /// x에서의 y값(정의되지 않으면 null). 누운 포물선은 함수가 아니라 늘 null.
  double? at(double x) {
    switch (kind) {
      case ElemPlaneCurveKind.rational:
        return x == p ? null : k / (x - p) + q;
      case ElemPlaneCurveKind.root:
        final t = k * (x - p);
        return t < 0 ? null : sign * math.sqrt(t) + q;
      case ElemPlaneCurveKind.sideways:
        return null;
      case ElemPlaneCurveKind.segment:
        final lo = math.min(p, x2), hi = math.max(p, x2);
        if (x < lo || x > hi) return null;
        if (x2 == p) return q;
        return q + (y2 - q) * (x - p) / (x2 - p);
      case ElemPlaneCurveKind.exp:
        return math.pow(k, x - p) + q;
      case ElemPlaneCurveKind.log:
        return x <= p ? null : math.log(x - p) / math.log(k) + q;
      case ElemPlaneCurveKind.trig:
        final u = p * x * math.pi / 2 + x2;
        if (startMark == 2) {
          final c = math.cos(u);
          return c.abs() < 1e-9 ? null : k * math.sin(u) / c + q;
        }
        return k * (startMark == 0 ? math.sin(u) : math.cos(u)) + q;
    }
  }

  @override
  String toString() => kind == ElemPlaneCurveKind.segment
      ? 'Cvsegment($p,$q)-($x2,$y2)/$startMark$endMark'
      : kind == ElemPlaneCurveKind.trig
          ? 'Cvtrig$startMark:$k/$p/$x2/$q/$asymptotes'
          : 'Cv${kind.name}$k/$p/$q/$sign/$asymptotes/$startDot';
}

/// 좌표평면 위 포물선 y = a(x − p)^{2} + q (중3 이차함수).
/// 이름표가 null 이면 그 점 · 선을 그리지 않는다(문제의 답을 그림이 미리 보여 주지 않게).
/// - [vertexLabel] 꼭짓점 점과 이름표, [axisLabel] 축(점선 x = p)과 이름표
/// - [xIntLabels] x축과 만나는 점(작은 것부터)의 이름표. 빈 목록이면 그리지 않고, 빈 글자이면 점만 찍는다.
/// - [yIntLabel] y축과 만나는 점의 이름표
class ElemParabola {
  const ElemParabola(this.a, this.p, this.q, {this.vertexLabel, this.axisLabel, this.xIntLabels = const [], this.yIntLabel});

  final double a;
  final double p;
  final double q;
  final String? vertexLabel;
  final String? axisLabel;
  final List<String> xIntLabels;
  final String? yIntLabel;

  /// x축과 만나는 점의 x좌표(작은 것부터). 만나지 않으면 빈 목록, 접하면 하나.
  List<double> get xIntercepts {
    final t = -q / a;
    if (t < -1e-9) return const [];
    if (t.abs() < 1e-9) return [p];
    final d = math.sqrt(t);
    return [p - d, p + d];
  }

  double at(double x) => a * (x - p) * (x - p) + q;

  @override
  String toString() => 'Pa$a/$p/$q/$vertexLabel/$axisLabel/$xIntLabels/$yIntLabel';
}

/// 도형 그림(중등 기하: 삼각형의 성질 · 외심 · 내심). [points] 는 (이름, x, y) 실제 좌표(y 는 위쪽)이고,
/// 화면에 맞게 가로세로 비율을 지켜 줄인다. 이름이 대문자로 시작하는 점만 이름표를 단다(소문자는 보조점).
/// 선 · 표시는 점 이름으로 가리킨다.
/// - [polygon] 색칠한 다각형(꼭짓점 이름 순서), [segments] 실선, [dashed] 점선
/// - [ticks] 같은 길이 표시 (점1, 점2, 눈금 수), [sideLabels] 변 글자 (점1, 점2, 글자)
/// - [angles] 각 표시 (점1, 꼭짓점, 점2, 글자: '40°' · 'x' · 빈 글자는 호만), [rightAngles] 직각 표시 (점1, 꼭짓점, 점2)
/// - [circles] 원 (중심 점 이름, 반지름), [dots] 점을 찍을 이름(꼭짓점이 아닌 O · I · P 등)
class ElemGeoFigure extends ElemFigure {
  const ElemGeoFigure({
    required this.points,
    this.polygon = const [],
    this.segments = const [],
    this.dashed = const [],
    this.ticks = const [],
    this.sideLabels = const [],
    this.angles = const [],
    this.rightAngles = const [],
    this.circles = const [],
    this.dots = const [],
    super.caption,
  });

  final List<(String, double, double)> points;
  final List<String> polygon;
  final List<(String, String)> segments;
  final List<(String, String)> dashed;
  final List<(String, String, int)> ticks;
  final List<(String, String, String)> sideLabels;
  final List<(String, String, String, String)> angles;
  final List<(String, String, String)> rightAngles;
  final List<(String, double)> circles;
  final List<String> dots;

  /// 이름으로 점 찾기(없으면 null).
  (double, double)? at(String name) {
    for (final (n, x, y) in points) {
      if (n == name) return (x, y);
    }
    return null;
  }
}

/// 부등식의 해를 나타낸 수직선(중등). 눈금 숫자는 [min]~[max] 의 정수.
/// [from] 에서 오른쪽, [to] 에서 왼쪽으로 화살표를 긋고, 둘 다 있으면 그 사이를 잇는다.
/// 경계를 포함하면(≤, ≥) 속이 찬 점([fromClosed], [toClosed]), 포함하지 않으면(<, >) 속이 빈 점.
class ElemIneqLineFigure extends ElemFigure {
  const ElemIneqLineFigure({
    required this.min,
    required this.max,
    this.from,
    this.to,
    this.fromClosed = false,
    this.toClosed = false,
    super.caption,
  }) : assert(from != null || to != null);

  final int min;
  final int max;
  final int? from;
  final int? to;
  final bool fromClosed;
  final bool toClosed;
}


/// 세로셈. [op]는 `+`, `-`, `×`, `÷`.
/// [step]이 `null`이면 완성된 계산, `0`이면 식만, `1` 이상이면 그 단계까지 보여 준다.
class ElemVerticalCalcFigure extends ElemFigure {
  const ElemVerticalCalcFigure({
    required this.op,
    required this.a,
    required this.b,
    this.step,
    super.caption,
  });

  final String op;
  final int a;
  final int b;
  final int? step;
}

/// 산점도(중3 통계): 두 변량의 순서쌍 [points] 를 좌표평면 위의 점으로 찍는다.
/// 가로축은 [xMin]~[xMax]([xStep] 눈금), 세로축은 [yMin]~[yMax]([yStep] 눈금), 축 이름은 [xLabel] · [yLabel].
/// [diagonal] 이면 두 값이 같은 점을 잇는 점선(x = y)을 긋는다(「x보다 y가 큰」 물음용).
class ElemScatterFigure extends ElemFigure {
  const ElemScatterFigure(
    this.points, {
    required this.xMin,
    required this.xMax,
    this.xStep = 1,
    required this.yMin,
    required this.yMax,
    this.yStep = 1,
    this.xLabel = '',
    this.yLabel = '',
    this.diagonal = false,
    super.caption,
  });

  final List<(int, int)> points;
  final int xMin;
  final int xMax;
  final int xStep;
  final int yMin;
  final int yMax;
  final int yStep;
  final String xLabel;
  final String yLabel;
  final bool diagonal;
}

/// 상자그림 한 줄: 이름과 다섯 수치(최솟값, 제1사분위수, 중앙값, 제3사분위수, 최댓값).
typedef ElemBox = (String name, int min, int q1, int median, int q3, int max);

/// 상자그림(중3 통계). [boxes] 가 둘 이상이면 집단을 위아래로 견준다.
/// 가로축은 [min]~[max], [step] 눈금마다 수를 적는다. [values] 이면 다섯 수치를 상자 둘레에 적는다.
class ElemBoxPlotFigure extends ElemFigure {
  const ElemBoxPlotFigure(
    this.boxes, {
    required this.min,
    required this.max,
    this.step = 5,
    this.unit = '',
    this.values = true,
    super.caption,
  });

  final List<ElemBox> boxes;
  final int min;
  final int max;
  final int step;
  final String unit;
  final bool values;
}

/// 벤 다이어그램(고1 집합). 집합 1~3개([sets], 예: `['A', 'B']`)를 전체집합 [universe] 직사각형 안에 그린다.
///
/// 영역 이름은 그 영역이 속한 집합 이름을 [sets] 순서대로 이어 쓴 글이다.
/// 예(두 집합): `'A'` = A에만, `'AB'` = A∩B, `'B'` = B에만, `''` = 어느 집합에도 없음(전체집합 안 바깥).
/// - [regions]: 영역마다 적을 원소(또는 개수) 글.
/// - [shaded]: 색칠할 영역 이름들.
///
/// 문제 그림에는 문제에 주어진 자료만 넣는다(정답이 되는 색칠 · 원소는 넣지 않는다).
/// 정답 그림은 채점 뒤 풀이 그림([ElemProblem.solutionFigure])에만 쓴다.
class ElemVennFigure extends ElemFigure {
  const ElemVennFigure({
    required this.sets,
    this.universe = 'U',
    this.regions = const {},
    this.shaded = const {},
    super.caption,
  }) : assert(sets.length >= 1 && sets.length <= 3);

  final List<String> sets;

  /// 전체집합 이름. 빈 글이면 직사각형 이름을 적지 않는다.
  final String universe;
  final Map<String, List<String>> regions;
  final Set<String> shaded;

  /// 이 그림에서 쓸 수 있는 영역 이름(바깥 `''` 포함).
  List<String> get regionCodes {
    final out = <String>[''];
    final n = sets.length;
    for (var mask = 1; mask < (1 << n); mask++) {
      out.add([for (var i = 0; i < n; i++) if (mask & (1 << i) != 0) sets[i]].join());
    }
    return out;
  }
}

/// 같은 문항인지 가리는 그림 요약(문제 · 답과 함께 비교한다).
String elemFigureKey(ElemFigure? f) => switch (f) {
      null => '',
      ElemGroupsFigure(:final groups, :final merged) =>
        'G${[for (final g in groups) '${g.thing.name}${g.count}/${g.faded}/${g.hidden}'].join(',')}$merged',
      ElemTenFrameFigure(:final first, :final second, :final faded) => 'T$first/$second/$faded',
      ElemPartWholeFigure(:final whole, :final left, :final right) => 'P$whole/$left/$right',
      ElemTensOnesFigure(:final rows, :final op) => 'O$rows$op',
      ElemNumberLineFigure(:final min, :final max, :final start, :final jumps, :final marks) =>
        'L$min/$max/$start/$jumps/$marks',
      ElemClockFigure(:final hour, :final minute, :final second) => 'C$hour:$minute:$second',
      ElemShapesFigure(:final shapes) => 'S${shapes.map((s) => s.name).join(',')}',
      ElemObjectsFigure(:final items, :final labels) =>
        'Ob${items.map((o) => o.name).join(',')}$labels',
      ElemCompareFigure(:final kind, :final values, :final names) => 'K${kind.name}$values$names',
      ElemPatternFigure(:final tokens, :final blank) => 'R$tokens$blank',
      ElemDotsFigure(:final counts, :final op, :final fadedLast) => 'D$counts$op$fadedLast',
      ElemRowFigure(:final children) => 'W${children.map(elemFigureKey).join('|')}',
      ElemPlaceValueFigure(:final thousands, :final hundreds, :final tens, :final ones) =>
        'V$thousands/$hundreds/$tens/$ones',
      ElemCubesFigure(:final columns) => 'Q$columns',
      ElemRulerFigure(:final length, :final start, :final about, :final label) => 'U$length/$start/$about$label',
      ElemUnitMeasureFigure(:final count, :final unit, :final label) => 'M$count$unit$label',
      ElemTapeFigure(:final meters, :final cm) => 'E$meters/$cm',
      ElemSortFigure(:final items) => 'F$items',
      ElemTableFigure(:final header, :final rows, :final blankRow, :final blankCol) =>
        'B$header$rows$blankRow/$blankCol',
      ElemGraphFigure(:final labels, :final counts, :final mark) => 'H$labels$counts$mark',
      ElemArrayFigure(:final rows, :final cols, :final thing) => 'A$rows/$cols${thing?.name}',
      ElemCalendarFigure(:final month, :final firstWeekday, :final marks, :final blank) =>
        'Y$month/$firstWeekday$marks$blank',
      ElemFractionFigure(:final num, :final den, :final wholes, :final shape) => 'Fr$num/$den/$wholes${shape.name}',
      ElemPolyFigure(:final points, :final sideLabels, :final vertexLabels, :final rightAngles, :final extra) =>
        'Po$points$sideLabels$vertexLabels$rightAngles$extra',
      ElemLinesFigure(:final kind, :final labels) => 'Li$kind$labels',
      ElemAngleFigure(:final degrees, :final showValue) => 'An$degrees$showValue',
      ElemCircleFigure(:final radiusLabel, :final diameterLabel) => 'Ci$radiusLabel/$diameterLabel',
      ElemBarGraphFigure(:final labels, :final values, :final step, :final histogram) => 'Bg$labels$values$step$histogram',
      ElemLineGraphFigure(:final labels, :final values, :final step) => 'Lg$labels$values$step',
      ElemPictureGraphFigure(:final labels, :final values, :final big) => 'Pg$labels$values$big',
      ElemGridMoveFigure(:final cols, :final rows, :final from, :final to) => 'Gm$cols/$rows$from$to',
      ElemTileFigure(:final transform, :final showResult) => 'Ti$transform$showResult',
      ElemGaugeFigure(:final kind, :final value, :final max) => 'Ga$kind$value/$max',
      ElemCuboidFigure(:final w, :final d, :final h, :final cube) => 'Cu$w/$d/$h$cube',
      ElemSolidFigure(:final kind, :final sides) => 'So$kind$sides',
      ElemNetFigure(:final kind, :final sides) => 'Nt$kind$sides',
      ElemRatioGraphFigure(:final labels, :final percents, :final pie) => 'Rg$labels$percents$pie',
      ElemExprCompareFigure(:final leftExpr, :final rightExpr, :final leftResult, :final rightResult, :final stacked) =>
        'Xc$leftExpr/$rightExpr/$leftResult/$rightResult$stacked',
      ElemOrderFlowFigure(:final layers, :final example, :final exampleResult) =>
        'Xf$layers$example$exampleResult',
      ElemPlaneFigure(:final grid, :final labels, :final range, :final points, :final slopes, :final hyperbolas, :final lines, :final verticals, :final parabolas, :final curves, :final circles, :final view, :final segs, :final tris, :final rights, :final notes, :final dots, :final numberLine) =>
        '${view == null && segs.isEmpty && tris.isEmpty && rights.isEmpty && notes.isEmpty && dots.isEmpty ? '' : 'G${numberLine ? 'n' : ''}$view$segs$tris$rights$notes$dots'}Pl$range$points$slopes$hyperbolas$lines${verticals.isEmpty ? '' : 'v$verticals'}${parabolas.isEmpty ? '' : 'q$parabolas'}${curves.isEmpty ? '' : 'c$curves'}${circles.isEmpty ? '' : 'o$circles'}${grid ? '' : 'g0'}${labels.isEmpty ? '' : 'L$labels'}',
      ElemGeoFigure(:final points, :final polygon, :final segments, :final dashed, :final ticks, :final sideLabels, :final angles, :final rightAngles, :final circles) =>
        'Ge${[for (final (n, x, y) in points) '$n${x.toStringAsFixed(2)}:${y.toStringAsFixed(2)}'].join(',')}$polygon$segments$dashed$ticks$sideLabels$angles$rightAngles$circles',
      ElemIneqLineFigure(:final min, :final max, :final from, :final to, :final fromClosed, :final toClosed) =>
        'Iq$min/$max/$from$fromClosed/$to$toClosed',
      ElemVerticalCalcFigure(:final op, :final a, :final b, :final step) =>
        'Vc$op/$a/$b/$step',
      ElemScatterFigure(:final points, :final xMin, :final xMax, :final xStep, :final yMin, :final yMax, :final yStep, :final xLabel, :final yLabel, :final diagonal) =>
        'Sc$points$xMin/$xMax/$xStep/$yMin/$yMax/$yStep$xLabel/$yLabel$diagonal',
      ElemBoxPlotFigure(:final boxes, :final min, :final max, :final step, :final unit, :final values) =>
        'Bx$boxes$min/$max/$step$unit$values',
      ElemExternalFigure(:final name, :final args) => 'Ex$name$args',
      ElemVennFigure(:final sets, :final universe, :final regions, :final shaded) =>
        'Vn$sets$universe${[for (final k in (regions.keys.toList()..sort())) '$k:${regions[k]}'].join(';')}'
            '${(shaded.toList()..sort()).join(',')}',
    };
