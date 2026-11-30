/// 초등 개념·연산 화면에서 쓰는 그림 사양(데이터만).
///
/// 이미지 파일 대신 Flutter 위젯·CustomPainter 로 그린다. 그리는 쪽은
/// `presentation/elem_figure_view.dart` 의 `ElemFigureView`.
/// 숫자(개수)만 바꾸면 그림이 따라 바뀐다.
library;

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

/// 직선·선분·반직선. [kind] 는 'line' · 'segment' · 'ray' · 'perpendicular' · 'parallel'.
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
class ElemPlaneFigure extends ElemFigure {
  const ElemPlaneFigure({
    this.range = 5,
    this.points = const [],
    this.slopes = const [],
    this.hyperbolas = const [],
    this.lines = const [],
    this.verticals = const [],
    super.caption,
  });

  final int range;
  final List<(String, int, int)> points;
  final List<double> slopes;
  final List<double> hyperbolas;
  final List<(double, double)> lines;
  final List<double> verticals;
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
      ElemPlaneFigure(:final range, :final points, :final slopes, :final hyperbolas, :final lines, :final verticals) =>
        'Pl$range$points$slopes$hyperbolas$lines${verticals.isEmpty ? '' : 'v$verticals'}',
      ElemGeoFigure(:final points, :final polygon, :final segments, :final dashed, :final ticks, :final sideLabels, :final angles, :final rightAngles, :final circles) =>
        'Ge${[for (final (n, x, y) in points) '$n${x.toStringAsFixed(2)}:${y.toStringAsFixed(2)}'].join(',')}$polygon$segments$dashed$ticks$sideLabels$angles$rightAngles$circles',
      ElemIneqLineFigure(:final min, :final max, :final from, :final to, :final fromClosed, :final toClosed) =>
        'Iq$min/$max/$from$fromClosed/$to$toClosed',
      ElemVerticalCalcFigure(:final op, :final a, :final b, :final step) =>
        'Vc$op/$a/$b/$step',
    };
