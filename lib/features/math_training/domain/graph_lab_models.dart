import 'dart:math' as math;
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';
import 'package:morpheusmath/features/math_training/domain/polynomial_graph_lab.dart';

/// 그래프 연구소 — 함수 시뮬레이터 모델.
enum GraphLabKind {
  linear,
  quadratic,
  cubic,
  quartic,
  absolute,
  rational,
  radical,
  exponential,
  log,
  trig,
  circle,
}

enum QuadraticShape { standard, vertex }

/// 유리함수: 기본 y=a/x, 점근선 y=a/(x−p)+q.
enum RationalShape { basic, general, asymptote }

/// 무리함수: 시작점 y=a√(x−p)+q, 풀어쓴 y=a√(bx+c)+q.
enum RadicalShape { start, expanded }

/// 지수·로그: 기본 y=aˣ / logₐ x, 평행이동 y=a^(x−p)+q / logₐ(x−p)+q.
enum ExpLogShape { basic, shifted }

enum TrigKind { sin, cos, tan }

/// 삼각함수: 위상식 a f(b(x−p))+q, 풀어쓴 a f(bx+c)+q.
enum TrigShape { phase, expanded }

/// 원: 표준형 (x−p)²+(y−q)²=r², 일반형 x²+y²+ax+by+c=0.
enum CircleShape { standard, general }

enum GraphLabPlayMode { explore, predict }

extension GraphLabKindX on GraphLabKind {
  String get titleKo => switch (this) {
    GraphLabKind.linear => '일차함수 연구소',
    GraphLabKind.quadratic => '이차함수 연구소',
    GraphLabKind.cubic => '삼차함수 연구소',
    GraphLabKind.quartic => '사차함수 연구소',
    GraphLabKind.absolute => '절댓값 연구소',
    GraphLabKind.rational => '유리함수 연구소',
    GraphLabKind.radical => '무리함수 연구소',
    GraphLabKind.exponential => '지수함수 연구소',
    GraphLabKind.log => '로그함수 연구소',
    GraphLabKind.trig => '삼각함수 연구소',
    GraphLabKind.circle => '원의 방정식 연구소',
  };

  String get equationKo => switch (this) {
    GraphLabKind.linear => 'y = ax + b',
    GraphLabKind.quadratic => 'y = ax² + bx + c  ·  y = a(x − p)² + q',
    GraphLabKind.cubic => 'y = ax³ + bx² + cx + d',
    GraphLabKind.quartic => 'y = ax⁴ + bx³ + cx² + dx + e',
    GraphLabKind.absolute => 'y = a|x − p| + q',
    GraphLabKind.rational => 'y = (ax + b)/(cx + d)  ·  y = a/(x − p) + q',
    GraphLabKind.radical => 'y = a√(x − p) + q  ·  y = a√(bx + c) + q',
    GraphLabKind.exponential => 'y = aˣ  ·  y = a⁽ˣ⁻ᵖ⁾ + q',
    GraphLabKind.log => 'y = logₐ x  ·  y = logₐ(x − p) + q',
    GraphLabKind.trig => 'y = a sin(b(x − p)) + q  ·  y = a sin(bx + c) + q',
    GraphLabKind.circle =>
      '(x − p)² + (y − q)² = r²  ·  x² + y² + ax + by + c = 0',
  };

  String get blurbKo => switch (this) {
    GraphLabKind.linear => '기울기 a와 y절편 b가 직선을 어떻게 움직이는지',
    GraphLabKind.quadratic => '일반식과 꼭짓점식, 상수가 포물선을 어떻게 바꾸는지',
    GraphLabKind.cubic => 'a가 양끝을 뒤집고, b가 굽이를 밀며, d가 높이를 바꿉니다',
    GraphLabKind.quartic => 'a가 양끝을 위아래로 정하고, c가 W꼴 굽이를 만들며, e가 높이를 바꿉니다',
    GraphLabKind.absolute => '꼭짓점 (p, q)에서 기울기 a와 −a인 두 직선이 만나는지',
    GraphLabKind.rational => 'a, b, c, d를 조작해 분자·분모와 점근선의 변화를 이해하는지',
    GraphLabKind.radical => '시작점식과 풀어쓴 식, 상수가 반 포물선을 어떻게 옮기는지',
    GraphLabKind.exponential => '밑과 평행이동이 증가·감소와 점근선을 어떻게 바꾸는지',
    GraphLabKind.log => '밑과 평행이동이 정의역·점근선·증가 방향을 어떻게 바꾸는지',
    GraphLabKind.trig => '진폭·주기·위상·상하가 물결을 어떻게 바꾸는지',
    GraphLabKind.circle => '중심과 반지름, 일반형의 문자가 원을 어떻게 옮기는지',
  };

  static const polynomials = <GraphLabKind>[
    GraphLabKind.linear,
    GraphLabKind.quadratic,
    GraphLabKind.cubic,
    GraphLabKind.quartic,
  ];

  static const extraLabs = <GraphLabKind>[
    GraphLabKind.rational,
    GraphLabKind.radical,
  ];

  static const expLogLabs = <GraphLabKind>[
    GraphLabKind.exponential,
    GraphLabKind.log,
  ];

  static const trigLabs = <GraphLabKind>[GraphLabKind.trig];
}

/// 연구소에 들어갔을 때의 처음 식. 허브 미리보기와 실험 화면이 같이 쓴다.
GraphLabParams graphLabOpening(GraphLabKind kind) {
  return switch (kind) {
    GraphLabKind.linear => const GraphLabParams(a: 1, b: 1),
    GraphLabKind.quadratic => const GraphLabParams(
      a: 1,
      p: 0,
      q: 0,
      quadShape: QuadraticShape.vertex,
    ),
    GraphLabKind.cubic => const GraphLabParams(a: 1),
    GraphLabKind.quartic => const GraphLabParams(a: 1, c: -2),
    GraphLabKind.absolute => const GraphLabParams(a: 1, p: 0, q: 0),
    // 유리함수 연구소는 기본형 y = a/x 로 연다. 평행이동 · 일반형은 모양 버튼으로 바꿔 본다.
    GraphLabKind.rational => const GraphLabParams(
      a: 1,
      rationalShape: RationalShape.basic,
    ),
    GraphLabKind.radical => const GraphLabParams(
      a: 1,
      p: 0,
      q: 0,
      radicalShape: RadicalShape.start,
    ),
    GraphLabKind.exponential => const GraphLabParams(
      a: 2,
      shiftShape: ExpLogShape.basic,
    ),
    GraphLabKind.log => const GraphLabParams(
      a: 2,
      shiftShape: ExpLogShape.basic,
    ),
    GraphLabKind.trig => const GraphLabParams(
      a: 1,
      b: 1,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.phase,
    ),
    GraphLabKind.circle => const GraphLabParams(
      a: 2,
      circleShape: CircleShape.standard,
    ),
  };
}

/// 예측 화면에 먼저 보여주는 기본형. 수를 넣은 식이 아니라 문자의 구조다.
String graphLabForm(GraphLabKind kind, GraphLabParams params) {
  final fn = switch (params.trigKind) {
    TrigKind.sin => 'sin',
    TrigKind.cos => 'cos',
    TrigKind.tan => 'tan',
  };
  return switch (kind) {
    GraphLabKind.linear => 'y = ax + b',
    GraphLabKind.quadratic =>
      params.quadShape == QuadraticShape.vertex
          ? 'y = a(x − p)² + q'
          : 'y = ax² + bx + c',
    GraphLabKind.cubic => 'y = ax³ + bx² + cx + d',
    GraphLabKind.quartic => 'y = ax⁴ + bx³ + cx² + dx + e',
    GraphLabKind.absolute => 'y = a|x − p| + q',
    GraphLabKind.rational =>
      params.rationalShape == RationalShape.general
          ? 'y = (ax + b)/(cx + d)'
          : params.rationalShape == RationalShape.basic
          ? 'y = a/x'
          : 'y = a/(x − p) + q',
    GraphLabKind.radical =>
      params.radicalShape == RadicalShape.start
          ? 'y = a√(x − p) + q'
          : 'y = a√(bx + c) + q',
    GraphLabKind.exponential =>
      params.shiftShape == ExpLogShape.basic ? 'y = aˣ' : 'y = a⁽ˣ⁻ᵖ⁾ + q',
    GraphLabKind.log =>
      params.shiftShape == ExpLogShape.basic
          ? 'y = logₐ x'
          : 'y = logₐ(x − p) + q',
    GraphLabKind.trig =>
      params.trigShape == TrigShape.phase
          ? 'y = a $fn(b(x − p)) + q'
          : 'y = a $fn(bx + c) + q',
    GraphLabKind.circle =>
      params.circleShape == CircleShape.standard
          ? '(x − p)² + (y − q)² = r²'
          : 'x² + y² + ax + by + c = 0',
  };
}

/// 기본형 바로 아래에 붙는 한 줄. 각 문자가 그래프의 어디인지.
String graphLabFormNote(GraphLabKind kind, GraphLabParams params) {
  return switch (kind) {
    GraphLabKind.linear => 'a는 기울기, b는 y절편입니다.',
    GraphLabKind.quadratic =>
      params.quadShape == QuadraticShape.vertex
          ? 'a는 볼록 방향과 폭, (p, q)는 꼭짓점입니다.'
          : 'a는 볼록 방향과 폭, b는 축, c는 y절편입니다.',
    GraphLabKind.cubic => 'a는 양끝, b는 굽이, c는 원점 기울기, d는 높이입니다.',
    GraphLabKind.quartic =>
      'a는 양끝, b는 좌우 쏠림, c는 가운데 굽이, d는 원점 기울기, e는 높이입니다.',
    GraphLabKind.absolute => 'a와 −a는 두 기울기, (p, q)는 꼭짓점입니다.',
    GraphLabKind.rational =>
      params.rationalShape == RationalShape.general
          ? 'a, b는 분자, c, d는 분모를 정합니다. c가 0이 아니면 점근선이 생깁니다.'
          : params.rationalShape == RationalShape.basic
          ? 'a는 가지가 축에서 얼마나 떨어지는지입니다.'
          : 'p는 세로 점근선, q는 가로 점근선, a는 가지입니다.',
    GraphLabKind.radical =>
      params.radicalShape == RadicalShape.start
          ? 'a는 방향과 가파름, (p, q)는 시작점입니다.'
          : 'a는 방향, b는 열리는 쪽, c는 시작의 가로 위치입니다.',
    GraphLabKind.exponential =>
      params.shiftShape == ExpLogShape.basic
          ? '밑 a가 1보다 크면 증가, 0과 1 사이면 감소입니다.'
          : 'p는 좌우, q는 가로 점근선입니다.',
    GraphLabKind.log =>
      params.shiftShape == ExpLogShape.basic
          ? '밑 a가 1보다 크면 증가, 0과 1 사이면 감소입니다.'
          : 'p는 세로 점근선, q는 상하입니다.',
    GraphLabKind.trig =>
      params.trigShape == TrigShape.phase
          ? 'a는 진폭, b는 주기, p는 좌우, q는 중심선입니다.'
          : 'a는 진폭, b는 주기, c는 좌우, q는 중심선입니다.',
    GraphLabKind.circle =>
      params.circleShape == CircleShape.standard
          ? 'r은 반지름, (p, q)는 중심입니다.'
          : '중심은 (−a/2, −b/2)이고, a² + b² − 4c 가 반지름을 정합니다.',
  };
}

class GraphCircle {
  const GraphCircle(this.cx, this.cy, this.r);

  final double cx;
  final double cy;
  final double r;
}

class GraphLabParams {
  const GraphLabParams({
    this.a = 1,
    this.b = 0,
    this.c = 0,
    this.d = 0,
    this.e = 0,
    this.p = 0,
    this.q = 0,
    this.quadShape = QuadraticShape.vertex,
    this.rationalShape = RationalShape.basic,
    this.radicalShape = RadicalShape.start,
    this.shiftShape = ExpLogShape.basic,
    this.trigKind = TrigKind.sin,
    this.trigShape = TrigShape.phase,
    this.circleShape = CircleShape.standard,
  });

  final double a;
  final double b;
  final double c;
  final double d;
  final double e;
  final double p;
  final double q;
  final QuadraticShape quadShape;
  final RationalShape rationalShape;
  final RadicalShape radicalShape;
  final ExpLogShape shiftShape;
  final TrigKind trigKind;
  final TrigShape trigShape;
  final CircleShape circleShape;

  @override
  bool operator ==(Object other) =>
      other is GraphLabParams &&
      a == other.a &&
      b == other.b &&
      c == other.c &&
      d == other.d &&
      e == other.e &&
      p == other.p &&
      q == other.q &&
      quadShape == other.quadShape &&
      rationalShape == other.rationalShape &&
      radicalShape == other.radicalShape &&
      shiftShape == other.shiftShape &&
      trigKind == other.trigKind &&
      trigShape == other.trigShape &&
      circleShape == other.circleShape;

  @override
  int get hashCode => Object.hash(
    a,
    b,
    c,
    d,
    e,
    p,
    q,
    quadShape,
    rationalShape,
    radicalShape,
    shiftShape,
    trigKind,
    trigShape,
    circleShape,
  );

  GraphLabParams copyWith({
    double? a,
    double? b,
    double? c,
    double? d,
    double? e,
    double? p,
    double? q,
    QuadraticShape? quadShape,
    RationalShape? rationalShape,
    RadicalShape? radicalShape,
    ExpLogShape? shiftShape,
    TrigKind? trigKind,
    TrigShape? trigShape,
    CircleShape? circleShape,
  }) {
    return GraphLabParams(
      a: a ?? this.a,
      b: b ?? this.b,
      c: c ?? this.c,
      d: d ?? this.d,
      e: e ?? this.e,
      p: p ?? this.p,
      q: q ?? this.q,
      quadShape: quadShape ?? this.quadShape,
      rationalShape: rationalShape ?? this.rationalShape,
      radicalShape: radicalShape ?? this.radicalShape,
      shiftShape: shiftShape ?? this.shiftShape,
      trigKind: trigKind ?? this.trigKind,
      trigShape: trigShape ?? this.trigShape,
      circleShape: circleShape ?? this.circleShape,
    );
  }

  /// 표준형에서 r은 a, 중심은 (p, q). 일반형 x²+y²+ax+by+c=0.
  GraphCircle? get circleGeometry {
    if (circleShape == CircleShape.standard) {
      if (a <= 1e-9) return null;
      return GraphCircle(p, q, a);
    }
    final r2 = (a * a + b * b) / 4 - c;
    if (r2 < -1e-9) return null;
    final radius = r2 <= 1e-9 ? 0.0 : math.sqrt(r2);
    return GraphCircle(-a / 2, -b / 2, radius);
  }

  GraphLabParams get asCircleGeneralFromStandard {
    if (circleShape == CircleShape.general) return this;
    final radius = a <= 1e-9 ? 1.0 : a;
    return copyWith(
      a: -2 * p,
      b: -2 * q,
      c: p * p + q * q - radius * radius,
      circleShape: CircleShape.general,
    );
  }

  GraphLabParams get asCircleStandardFromGeneral {
    if (circleShape == CircleShape.standard) return this;
    final g = circleGeometry;
    if (g == null || g.r < 1e-9) {
      return const GraphLabParams(a: 2, circleShape: CircleShape.standard);
    }
    return copyWith(
      a: g.r,
      p: g.cx,
      q: g.cy,
      circleShape: CircleShape.standard,
    );
  }

  GraphLabParams get asVertexFromStandard {
    if (a.abs() < 1e-9) {
      return copyWith(quadShape: QuadraticShape.vertex, p: 0, q: c);
    }
    final pVal = snapHalf(-b / (2 * a));
    final qVal = snapHalf(a * pVal * pVal + b * pVal + c);
    return GraphLabParams(
      a: a,
      p: pVal,
      q: qVal,
      d: d,
      quadShape: QuadraticShape.vertex,
    ).syncedStandardFromVertex;
  }

  GraphLabParams get syncedStandardFromVertex {
    final nb = -2 * a * p;
    final nc = a * p * p + q;
    return copyWith(b: nb, c: nc, quadShape: QuadraticShape.vertex);
  }

  GraphLabParams get asStandardFromVertex {
    return syncedStandardFromVertex.copyWith(
      quadShape: QuadraticShape.standard,
    );
  }

  GraphLabParams get asRationalBasic =>
      copyWith(rationalShape: RationalShape.basic);

  GraphLabParams get asRationalGeneral =>
      copyWith(rationalShape: RationalShape.general);

  GraphLabParams get asRationalAsymptote =>
      copyWith(rationalShape: RationalShape.asymptote);

  GraphLabParams get asRadicalStartFromExpanded {
    if (b.abs() < 1e-9) {
      return copyWith(radicalShape: RadicalShape.start, p: 0);
    }
    if (b < 0) {
      return copyWith(radicalShape: RadicalShape.expanded);
    }
    final pVal = snapHalf(-c / b);
    final aVal = snapHalf(a * math.sqrt(b));
    return copyWith(
      a: aVal == 0 ? a : aVal,
      p: pVal,
      radicalShape: RadicalShape.start,
    );
  }

  GraphLabParams get asRadicalExpandedFromStart =>
      copyWith(b: 1, c: snapHalf(-p), radicalShape: RadicalShape.expanded);

  GraphLabParams get asExpLogBasic => copyWith(shiftShape: ExpLogShape.basic);

  GraphLabParams get asExpLogShifted =>
      copyWith(shiftShape: ExpLogShape.shifted);

  GraphLabParams get asTrigPhaseFromExpanded {
    if (b.abs() < 1e-9) return copyWith(trigShape: TrigShape.expanded);
    return copyWith(p: snapHalf(-c / b), trigShape: TrigShape.phase);
  }

  GraphLabParams get asTrigExpandedFromPhase =>
      copyWith(c: snapHalf(-b * p), trigShape: TrigShape.expanded);

  double trigArg(double x) {
    if (trigShape == TrigShape.phase) return b * (x - p);
    return b * x + c;
  }

  double? get trigStartX {
    if (trigShape == TrigShape.phase) return p;
    if (b.abs() < 1e-9) return null;
    return -c / b;
  }

  List<double> tanPoles(double lo, double hi) {
    if (trigKind != TrigKind.tan || b.abs() < 1e-9) return const [];
    final poles = <double>[];
    for (var k = -12; k <= 12; k++) {
      final arg = math.pi / 2 + k * math.pi;
      final x = trigShape == TrigShape.phase ? p + arg / b : (arg - c) / b;
      if (x > lo && x < hi) poles.add(x);
    }
    poles.sort();
    return poles;
  }

  bool get validBase => a > 0 && (a - 1).abs() > 1e-9;

  double get expLogP => shiftShape == ExpLogShape.basic ? 0 : p;

  double get expLogQ => shiftShape == ExpLogShape.basic ? 0 : q;

  double get rationalPole {
    if (rationalShape == RationalShape.basic) return 0;
    if (rationalShape == RationalShape.asymptote) return p;
    if (c.abs() < 1e-9) return double.nan;
    return -d / c;
  }

  double get rationalLevel {
    if (rationalShape == RationalShape.basic) return 0;
    if (rationalShape == RationalShape.asymptote) return q;
    if (c.abs() < 1e-9) return double.nan;
    return a / c;
  }

  /// 지수 ↔ 로그. 평행이동이면 p와 q가 서로 바뀐다.
  GraphLabInverse? inverseCurve(GraphLabKind kind) {
    if (!validBase) return null;
    if (kind == GraphLabKind.exponential) {
      return GraphLabInverse._swapped(GraphLabKind.log, this);
    }
    if (kind == GraphLabKind.log) {
      return GraphLabInverse._swapped(GraphLabKind.exponential, this);
    }
    return null;
  }

  double radicalInside(double x) {
    if (radicalShape == RadicalShape.start) return x - p;
    return b * x + c;
  }

  double? get radicalStartX {
    if (radicalShape == RadicalShape.start) return p;
    if (b.abs() < 1e-9) return null;
    return -c / b;
  }

  double eval(GraphLabKind kind, double x) {
    switch (kind) {
      case GraphLabKind.linear:
        return a * x + b;
      case GraphLabKind.quadratic:
        if (quadShape == QuadraticShape.vertex) {
          final dx = x - p;
          return a * dx * dx + q;
        }
        return a * x * x + b * x + c;
      case GraphLabKind.cubic:
        return a * x * x * x + b * x * x + c * x + d;
      case GraphLabKind.quartic:
        return ((((a * x + b) * x) + c) * x + d) * x + e;
      case GraphLabKind.absolute:
        return a * (x - p).abs() + q;
      case GraphLabKind.rational:
        if (rationalShape == RationalShape.general) {
          final den = c * x + d;
          if (den.abs() < 1e-6) return double.nan;
          return (a * x + b) / den;
        }
        final den = x - rationalPole;
        if (den.abs() < 1e-6) return double.nan;
        return a / den + rationalLevel;
      case GraphLabKind.radical:
        final inside = radicalInside(x);
        if (inside < -1e-12) return double.nan;
        final u = inside < 0 ? 0.0 : inside;
        return a * math.sqrt(u) + q;
      case GraphLabKind.exponential:
        if (!validBase) return double.nan;
        final t = x - expLogP;
        final y = math.pow(a, t).toDouble();
        if (y.isNaN || y.isInfinite) return double.nan;
        return y + expLogQ;
      case GraphLabKind.log:
        if (!validBase) return double.nan;
        final arg = x - expLogP;
        if (arg <= 1e-9) return double.nan;
        return math.log(arg) / math.log(a) + expLogQ;
      case GraphLabKind.trig:
        final arg = trigArg(x);
        switch (trigKind) {
          case TrigKind.sin:
            return a * math.sin(arg) + q;
          case TrigKind.cos:
            return a * math.cos(arg) + q;
          case TrigKind.tan:
            if (math.cos(arg).abs() < 1e-6) return double.nan;
            return a * math.tan(arg) + q;
        }
      case GraphLabKind.circle:
        final g = circleGeometry;
        if (g == null) return double.nan;
        final inside = g.r * g.r - (x - g.cx) * (x - g.cx);
        if (inside < -1e-8) return double.nan;
        return g.cy + math.sqrt(inside < 0 ? 0 : inside);
    }
  }

  String equation(GraphLabKind kind) {
    switch (kind) {
      case GraphLabKind.linear:
        return 'y = ${_linearBody()}';
      case GraphLabKind.quadratic:
        if (quadShape == QuadraticShape.vertex) {
          return 'y = ${_vertexBody()}';
        }
        return 'y = ${_standardQuadBody()}';
      case GraphLabKind.cubic:
        return 'y = ${_cubicBody()}';
      case GraphLabKind.quartic:
        return 'y = ${graphLabPolyBody([a, b, c, d, e])}';
      case GraphLabKind.absolute:
        return 'y = ${_absoluteBody()}';
      case GraphLabKind.rational:
        return 'y = ${_rationalBody()}';
      case GraphLabKind.radical:
        return 'y = ${_radicalBody()}';
      case GraphLabKind.exponential:
        return 'y = ${_expBody()}';
      case GraphLabKind.log:
        return 'y = ${_logBody()}';
      case GraphLabKind.trig:
        return 'y = ${_trigBody()}';
      case GraphLabKind.circle:
        return _circleBody();
    }
  }

  String _circleBody() {
    if (circleShape == CircleShape.general) {
      var body = 'x² + y²';
      if (a.abs() >= 1e-9) body += ' ${_signedTerm(a, 'x')}';
      if (b.abs() >= 1e-9) body += ' ${_signedTerm(b, 'y')}';
      if (c.abs() >= 1e-9) body += ' ${_signed(c)}';
      return '$body = 0';
    }
    final xPart = p.abs() < 1e-9 ? 'x²' : '(x ${_signed(-p)})²';
    final yPart = q.abs() < 1e-9 ? 'y²' : '(y ${_signed(-q)})²';
    final r2 = a * a;
    final nearest = r2.roundToDouble();
    final shown = (r2 - nearest).abs() < 1e-6
        ? graphNum(nearest)
        : graphNum(r2);
    return '$xPart + $yPart = $shown';
  }

  String _linearBody() {
    if (a.abs() < 1e-9) return graphNum(b);
    final slope = _coeffTerm(a, 'x');
    if (b == 0) return slope;
    return '$slope ${_signed(b)}';
  }

  String _standardQuadBody() {
    final parts = <String>[];
    if (a.abs() >= 1e-9) parts.add(_coeffTerm(a, 'x²'));
    if (b.abs() >= 1e-9) {
      parts.add(parts.isEmpty ? _coeffTerm(b, 'x') : _signedTerm(b, 'x'));
    }
    if (c.abs() >= 1e-9) {
      parts.add(parts.isEmpty ? graphNum(c) : _signed(c));
    }
    if (parts.isEmpty) return '0';
    return parts.join(' ');
  }

  String _vertexBody() {
    final inner = p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})';
    final sq = a.abs() < 1e-9
        ? graphNum(q)
        : '${_coeffTerm(a, '$inner²')}${q.abs() < 1e-9 ? '' : ' ${_signed(q)}'}';
    return sq;
  }

  String _absoluteBody() {
    final inner = p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})';
    final head = _coeffTerm(a, '|$inner|');
    if (q.abs() < 1e-9) return a.abs() < 1e-9 ? graphNum(q) : head;
    if (a.abs() < 1e-9) return graphNum(q);
    return '$head ${_signed(q)}';
  }

  /// 삼차·사차에서 도함수·극값 계산에 쓰는 계수(높은 차수부터). 그 밖의 종류는 빈 목록.
  List<double> polyCoeffs(GraphLabKind kind) => switch (kind) {
    GraphLabKind.cubic => [a, b, c, d],
    GraphLabKind.quartic => [a, b, c, d, e],
    _ => const <double>[],
  };

  String _cubicBody() => graphLabPolyBody([a, b, c, d]);

  String _rationalBody() {
    if (rationalShape == RationalShape.general) {
      return '(${_linInner(a, b)})/(${_linInner(c, d)})';
    }
    if (rationalShape == RationalShape.basic) {
      if (a.abs() < 1e-9) return '0';
      if ((a - 1).abs() < 1e-9) return '1/x';
      if ((a + 1).abs() < 1e-9) return '−1/x';
      return '${_parenIfFrac(graphNum(a))}/x';
    }
    final inner = p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})';
    final head = (a - 1).abs() < 1e-9
        ? '1/$inner'
        : (a + 1).abs() < 1e-9
        ? '−1/$inner'
        : '${_parenIfFrac(graphNum(a))}/$inner';
    if (q.abs() < 1e-9) return head;
    return '$head ${_signed(q)}';
  }

  String _linInner(double bb, double cc) {
    if (bb.abs() < 1e-9) return graphNum(cc);
    final t = _coeffTerm(bb, 'x');
    if (cc.abs() < 1e-9) return t;
    return '$t ${_signed(cc)}';
  }

  String _radicalBody() {
    final inner = radicalShape == RadicalShape.start
        ? (p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})')
        : '(${_linInner(b, c)})';
    final root = '√$inner';
    final head = _coeffTerm(a, root);
    if (q.abs() < 1e-9) return a.abs() < 1e-9 ? graphNum(q) : head;
    if (a.abs() < 1e-9) return graphNum(q);
    return '$head ${_signed(q)}';
  }

  String _baseLabel() {
    if ((a - 0.5).abs() < 1e-9) return '½';
    return graphNum(a);
  }

  String _expBody() {
    final base = _baseLabel();
    if (shiftShape == ExpLogShape.basic) return '$baseˣ';
    final inner = p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})';
    final head = '$base${mmSup(inner)}';
    if (q.abs() < 1e-9) return head;
    return '$head ${_signed(q)}';
  }

  String _logBody() {
    // 밑은 아래 첨자로(log₂ · log₃ · log₁⁄₂). 밑 글자를 날 글자 그대로 두지 않는다.
    final tag = 'log${graphSubscript((a - 0.5).abs() < 1e-9 ? '1/2' : graphNum(a))}';
    if (shiftShape == ExpLogShape.basic) return '$tag x';
    final arg = p.abs() < 1e-9 ? 'x' : '(x ${_signed(-p)})';
    final head = '$tag $arg';
    if (q.abs() < 1e-9) return head;
    return '$head ${_signed(q)}';
  }

  String _trigFnName() => switch (trigKind) {
    TrigKind.sin => 'sin',
    TrigKind.cos => 'cos',
    TrigKind.tan => 'tan',
  };

  String _trigArgBody() {
    if (trigShape == TrigShape.phase) {
      if ((b - 1).abs() < 1e-9 && p.abs() < 1e-9) return 'x';
      if ((b - 1).abs() < 1e-9) return '(x ${_signed(-p)})';
      if (p.abs() < 1e-9) return '${graphNum(b)}x';
      return '${graphNum(b)}(x ${_signed(-p)})';
    }
    final inner = _linInner(b, c);
    if (inner == 'x') return 'x';
    return '($inner)';
  }

  String _trigBody() {
    final call = '${_trigFnName()} ${_trigArgBody()}';
    final head = _coeffTerm(a, call);
    if (q.abs() < 1e-9) return a.abs() < 1e-9 ? graphNum(q) : head;
    if (a.abs() < 1e-9) return graphNum(q);
    return '$head ${_signed(q)}';
  }

  String get trigPeriodKo {
    if (b.abs() < 1e-9) return '?';
    final n = trigKind == TrigKind.tan ? 1 : 2;
    final f = graphFrac(n, b.abs());
    if (f == '1') return 'π';
    if (f == '−1') return '−π';
    return '$fπ';
  }

  List<String> insights(GraphLabKind kind) {
    switch (kind) {
      case GraphLabKind.linear:
        return _linearInsights();
      case GraphLabKind.quadratic:
        return _quadraticInsights();
      case GraphLabKind.cubic:
        return _cubicInsights();
      case GraphLabKind.quartic:
        return _quarticInsights();
      case GraphLabKind.absolute:
        return _absoluteInsights();
      case GraphLabKind.rational:
        return _rationalInsights();
      case GraphLabKind.radical:
        return _radicalInsights();
      case GraphLabKind.exponential:
        return _expInsights();
      case GraphLabKind.log:
        return _logInsights();
      case GraphLabKind.trig:
        return _trigInsights();
      case GraphLabKind.circle:
        return _circleInsights();
    }
  }

  List<String> _linearInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 y = ${graphNum(b)} 가로선입니다. 일차함수가 아닙니다.',
        'b는 높이입니다. 그래프가 y = ${graphNum(b)} 에서 멈춥니다.',
      ];
    }
    final dir = a > 0 ? '오른쪽 위로' : '오른쪽 아래로';
    final steep = (a.abs() - 1).abs() < 1e-9
        ? 'x가 1 늘면 y가 ${graphNum(a.abs())}만큼'
        : 'x가 1 늘면 y가 ${graphNum(a.abs())}만큼 — 기울기가 더 ${a.abs() >= 2 ? '가파릅니다' : '완만합니다'}';
    return [
      'a = ${graphNum(a)} 는 기울기입니다. 직선이 $dir 갑니다.',
      steep,
      b.abs() < 1e-9
          ? 'b = 0 이면 y절편이 원점입니다. 원점을 지납니다.'
          : 'b = ${graphNum(b)} 는 y절편입니다. (0, ${graphNum(b)})에서 y축과 만납니다.',
      a != 0 ? 'x절편은 x = ${graphFrac(-b, a)} 입니다. (y=0을 대입)' : '',
    ].where((s) => s.isNotEmpty).toList();
  }

  List<String> _quadraticInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 x² 항이 사라집니다. 이차함수가 아닙니다.',
        '지금은 일차(또는 상수) 그래프입니다. a를 0이 아니게 두세요.',
      ];
    }
    final open = a > 0 ? '아래로 볼록(미소)' : '위로 볼록(찡그림)';
    final wide = (a.abs() - 1).abs() < 1e-9
        ? '기준 폭 y = ±x² 와 비슷합니다.'
        : a.abs() >= 2
        ? '|a|가 커서 폭이 좁습니다.'
        : '|a|가 작아 폭이 넓습니다.';
    if (quadShape == QuadraticShape.vertex) {
      return [
        '꼭짓점은 (${graphNum(p)}, ${graphNum(q)}) 입니다. p는 좌우, q는 상하입니다.',
        'a = ${graphNum(a)} → $open. $wide',
        '축은 x = ${graphNum(p)} 인 세로 점선입니다.',
        q == 0
            ? '꼭짓점이 x축 위에 있습니다. x축과 접합니다.'
            : (a > 0 && q > 0) || (a < 0 && q < 0)
            ? '꼭짓점이 x축과 같은 쪽으로 떨어져 x축과 만나지 않습니다.'
            : '꼭짓점이 x축 반대쪽에 있어 x축과 두 점에서 만납니다.',
      ];
    }
    final axisNum = -b;
    final axisDen = 2 * a;
    return [
      '축은 x = ${graphFrac(axisNum, axisDen)} 입니다. (−b / 2a)',
      'a = ${graphNum(a)} → $open. $wide',
      'c = ${graphNum(c)} 는 y절편입니다. (0, ${graphNum(c)})을 지납니다.',
      'b는 축의 위치를 밀어 줍니다. b=0이면 축이 y축입니다.',
    ];
  }

  List<String> _cubicInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 x³ 항이 사라집니다. 삼차함수가 아닙니다.',
        '지금은 이차 이하입니다. a를 0이 아니게 두세요.',
      ];
    }
    final ends = a > 0
        ? '오른쪽은 +∞, 왼쪽은 −∞ 로 갑니다. (증가형 S)'
        : '오른쪽은 −∞, 왼쪽은 +∞ 로 갑니다. (감소형 S)';
    return [
      'a = ${graphLabExactNum(a)} 가 양끝을 정합니다. $ends',
      '|a|가 클수록 S자가 가파르게 일어섭니다.',
      d.abs() < 1e-9
          ? 'd = 0 이면 원점을 지납니다.'
          : 'd = ${graphLabExactNum(d)} 는 y절편입니다. 위아래로 ${d > 0 ? '올립니다' : '내립니다'}.',
      '변곡점의 x좌표는 ${graphLabExactNum(-b / (3 * a))} 입니다. b가 굽이를 좌우로 밉니다.',
      'c = ${graphLabExactNum(c)} 는 원점 근처의 기울기입니다. c가 크면 원점을 더 가파르게 지나갑니다.',
    ];
  }

  List<String> _quarticInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 x⁴ 항이 사라집니다. 사차함수가 아닙니다.',
        '지금은 삼차 이하입니다. a를 0이 아니게 두세요.',
      ];
    }
    final ends = a > 0
        ? '양쪽 끝이 모두 +∞ 로 갑니다. (위로 열린 꼴)'
        : '양쪽 끝이 모두 −∞ 로 갑니다. (아래로 열린 꼴)';
    final symmetric = b.abs() < 1e-9 && d.abs() < 1e-9;
    return [
      'a = ${graphLabExactNum(a)} 가 양끝을 정합니다. $ends',
      '|a|가 클수록 양끝이 가파르게 일어섭니다.',
      e.abs() < 1e-9
          ? 'e = 0 이면 원점을 지납니다.'
          : 'e = ${graphLabExactNum(e)} 는 y절편입니다. 위아래로 ${e > 0 ? '올립니다' : '내립니다'}.',
      'd = ${graphLabExactNum(d)} 는 원점에서의 기울기입니다. (f′(0) = d)',
      symmetric
          ? 'b = 0, d = 0 이라 y축에 대해 좌우 대칭입니다. c의 부호가 가운데 굽이(W꼴)를 정합니다.'
          : 'b나 d가 0이 아니면 좌우 대칭이 깨지고, 한쪽 봉우리가 더 깊거나 높아집니다.',
    ];
  }

  List<String> _absoluteInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 y = ${graphNum(q)} 가로선입니다. 절댓값 그래프가 아닙니다.',
        'a를 0이 아니게 두면 꼭짓점에서 두 직선이 만납니다.',
      ];
    }
    final open = a > 0 ? '위로 열립니다 (V).' : '아래로 열립니다 (∧).';
    return [
      '꼭짓점은 (${graphNum(p)}, ${graphNum(q)}) 입니다. p는 좌우, q는 상하입니다.',
      'a = ${graphNum(a)} → $open',
      'x ≥ ${graphNum(p)} 에서는 기울기 ${graphNum(a)}, x < ${graphNum(p)} 에서는 기울기 ${graphNum(-a)} 입니다.',
      '한 식 y = a|x − p| + q 가 두 직선 조각을 꼭짓점에서 이어 줍니다.',
    ];
  }

  List<String> _rationalInsights() {
    if (rationalShape == RationalShape.general) {
      if (c.abs() < 1e-9 && d.abs() < 1e-9) {
        return ['분모 cx+d가 0이어서 식이 정의되지 않습니다.', 'c와 d를 동시에 0으로 만들지 마세요.'];
      }
      if (c.abs() < 1e-9) {
        return [
          'c = 0이면 y = (ax+b)/d 꼴의 일차함수가 됩니다.',
          '분모가 상수이므로 세로 점근선이 생기지 않습니다.',
        ];
      }
      final determinant = a * d - b * c;
      if (determinant.abs() < 1e-9) {
        return [
          'ad − bc = 0이면 분자와 분모가 같은 일차식의 배수입니다.',
          '약분하면 상수함수가 되고, 분모가 0인 곳에는 빠진 점이 생깁니다.',
        ];
      }
      return [
        '세로 점근선은 x = ${graphNum(-d / c)}, 가로 점근선은 y = ${graphNum(a / c)}입니다.',
        'a, b, c, d가 점근선과 가지의 위치를 함께 정합니다.',
        'ad − bc의 부호가 점근선 중심에서 가지가 놓이는 방향을 정합니다.',
        '분모 cx+d가 0이 되는 x에서는 정의되지 않습니다.',
      ];
    }
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 y = ${graphNum(rationalLevel)} 가로선입니다. 유리함수가 아닙니다.',
        '분자가 0이면 점근선도 가지도 사라집니다. a를 0이 아니게 두세요.',
      ];
    }
    final quad = a > 0 ? '1·3사분면 쪽(원점 기준)' : '2·4사분면 쪽(원점 기준)';
    if (rationalShape == RationalShape.basic) {
      return [
        '기본식 y = a/x 입니다. 세로 점근선 x=0, 가로 점근선 y=0.',
        'a = ${graphNum(a)} → 가지가 $quad 에 있습니다.',
        '|a|가 클수록 원점에서 더 멀리 떨어집니다.',
        'x=0에서는 정의되지 않습니다. 그래프가 y축을 건너지 않습니다.',
      ];
    }
    return [
      '점근선식입니다. 세로 점근선 x = ${graphNum(p)}, 가로 점근선 y = ${graphNum(q)}.',
      'p는 좌우, q는 상하로 기본 쌍곡선 y = a/x 를 민 것입니다.',
      'a = ${graphNum(a)} 가 가지가 점근선에서 얼마나 떨어지는지를 정합니다.',
      'x = ${graphNum(p)} 에서는 정의되지 않습니다. 점근선은 건너지 않습니다.',
    ];
  }

  List<String> _radicalInsights() {
    if (a.abs() < 1e-9) {
      return [
        'a = 0 이면 y = ${graphNum(q)} 가로선입니다. 무리함수가 아닙니다.',
        '루트 앞 계수가 0이면 시작점도 의미가 없습니다.',
      ];
    }
    final dir = a > 0 ? '위로' : '아래로';
    if (radicalShape == RadicalShape.start) {
      return [
        '시작점식입니다. 그래프는 (${graphNum(p)}, ${graphNum(q)})에서 시작해 $dir 갑니다.',
        '정의역은 x ≥ ${graphNum(p)} 입니다. 루트 안이 0 이상이어야 합니다.',
        'p는 좌우, q는 상하입니다. y = √x 를 그 점까지 민 모습입니다.',
        '|a|가 클수록 같은 가로 이동에 더 가파르게 일어섭니다.',
      ];
    }
    final start = radicalStartX;
    final domain = b.abs() < 1e-9
        ? (c >= 0 ? '모든 실수(안이 상수)' : '정의되지 않음')
        : (b > 0 ? 'x ≥ ${graphNum(-c / b)}' : 'x ≤ ${graphNum(-c / b)}');
    return [
      '풀어쓴 식입니다. 루트 안 bx + c ≥ 0 인 곳만 그립니다.',
      '정의역은 $domain 입니다.',
      if (start != null)
        '시작점은 (${graphNum(start)}, ${graphNum(q)}) 입니다. 여기서 그래프가 출발합니다.',
      'b의 부호가 오른쪽(b>0) 또는 왼쪽(b<0)으로 열리는지를 정합니다.',
    ];
  }

  List<String> _expInsights() {
    if (!validBase) {
      return [
        '밑 a는 0보다 크고 1이 아니어야 합니다. 지금은 지수함수가 아닙니다.',
        '밑을 ½, 2, 3처럼 바꿔 보세요.',
      ];
    }
    final grow = a > 1 ? '증가(오른쪽 위로)' : '감소(오른쪽 아래로, 0<a<1)';
    if (shiftShape == ExpLogShape.basic) {
      return [
        '기본식 y = aˣ 입니다. 항상 (0, 1)을 지나고 y>0 입니다.',
        '밑 a = ${_baseLabel()} → $grow 함수입니다.',
        '가로 점근선은 y = 0 (x축)입니다. x축을 건너지 않습니다.',
        '역함수는 같은 밑의 로그입니다. y = x 에 대해 대칭입니다.',
        '밑이 1에 가까울수록 완만하고, 클수록 가파르게 커집니다.',
      ];
    }
    return [
      '평행이동식입니다. y = aˣ 를 오른쪽 ${graphNum(p)}, 위 ${graphNum(q)} 만큼 민 모습입니다.',
      '가로 점근선은 y = ${graphNum(q)} 입니다.',
      '(${graphNum(p)}, ${graphNum(1 + q)}) 을 지납니다. (원래 (0,1)이 옮겨진 점)',
      '밑 a = ${_baseLabel()} → $grow 방향은 그대로입니다.',
    ];
  }

  List<String> _logInsights() {
    if (!validBase) {
      return [
        '밑 a는 0보다 크고 1이 아니어야 합니다. 지금은 로그함수가 아닙니다.',
        '밑을 ½, 2, 3처럼 바꿔 보세요.',
      ];
    }
    final grow = a > 1 ? '증가' : '감소(0<a<1)';
    if (shiftShape == ExpLogShape.basic) {
      return [
        '기본식 y = logₐ x 입니다. 정의역은 x > 0, 세로 점근선은 x = 0.',
        '(1, 0)을 지납니다. logₐ 1 = 0 이기 때문입니다.',
        '밑 a = ${_baseLabel()} → $grow 함수입니다.',
        'y = aˣ 와 y = x 대칭입니다. 지수와 로그는 역함수입니다.',
      ];
    }
    return [
      '평행이동식입니다. 정의역은 x > ${graphNum(p)}, 세로 점근선은 x = ${graphNum(p)}.',
      '(${graphNum(p + 1)}, ${graphNum(q)}) 을 지납니다. (원래 (1,0)이 옮겨진 점)',
      'q는 상하 이동입니다. 점근선은 세로로만 움직입니다.',
      '밑 a = ${_baseLabel()} → $grow 방향은 그대로입니다.',
    ];
  }

  List<String> _trigInsights() {
    final fn = _trigFnName();
    if (b.abs() < 1e-9) {
      return ['b = 0 이면 각이 상수라 물결이 멈춥니다. b를 0이 아니게 두세요.'];
    }
    final amp = a.abs() < 1e-9
        ? 'a = 0 이면 y = ${graphNum(q)} 가로선입니다.'
        : '|a| = ${graphNum(a.abs())} 이 진폭입니다. 중심선에서 위아래로 그 만큼입니다.';
    if (trigKind == TrigKind.tan) {
      return [
        'y = $fn 의 주기는 $trigPeriodKo 입니다. (π / |b|)',
        amp,
        '세로 점근선이 주기마다 나타납니다. 점근선을 건너지 않습니다.',
        trigShape == TrigShape.phase
            ? 'p는 좌우, q는 상하입니다. x = ${graphNum(p)} 에서 y = ${graphNum(q)} 입니다.'
            : '풀어쓴 식 bx + c 에서 각이 π/2 + kπ 일 때 점근선입니다.',
      ];
    }
    return [
      'y = $fn 의 주기는 $trigPeriodKo 입니다. (2π / |b|)',
      amp,
      'q = ${graphNum(q)} 는 중심선(가로 점근이 아니라 가운데 높이)입니다.',
      trigShape == TrigShape.phase
          ? 'p는 위상을 좌우로 밉니다. x = ${graphNum(p)} 에서 ${fn == 'sin' ? '중심선을 지나 올라갑니다' : '꼭대기에 가깝습니다'}.'
          : '풀어쓴 식의 c는 −b·p 와 같습니다. 시작점식과 같은 그래프입니다.',
    ];
  }

  List<String> _circleInsights() {
    final g = circleGeometry;
    if (circleShape == CircleShape.standard) {
      if (g == null) {
        return ['r은 0보다 커야 원입니다. 반지름을 키워 보세요.'];
      }
      return [
        '중심은 (${graphNum(p)}, ${graphNum(q)}), 반지름은 ${graphNum(a)} 입니다.',
        'r만 키우면 중심은 그대로 두고 원이 커집니다.',
        'p는 중심을 좌우로, q는 위아래로 옮깁니다.',
      ];
    }
    if (g == null) {
      return [
        'a² + b² − 4c 가 음수입니다. 이 식을 만족하는 점이 없어 원을 그리지 않습니다.',
        'c를 낮추거나 a, b의 절댓값을 키우면 원이 나타납니다.',
      ];
    }
    if (g.r < 1e-9) {
      return [
        'a² + b² − 4c = 0 이라 원이 아니라 점 (${graphNum(g.cx)}, ${graphNum(g.cy)}) 입니다.',
      ];
    }
    return [
      '중심은 (${graphNum(g.cx)}, ${graphNum(g.cy)}) 입니다. (−a/2, −b/2)',
      '반지름은 ${graphNum(g.r)} 입니다. √(a² + b² − 4c) / 2',
      'a는 중심을 좌우로, b는 위아래로 밀고, c는 반지름을 줄입니다.',
    ];
  }
}

class GraphLabInverse {
  const GraphLabInverse(this.kind, this.params);

  final GraphLabKind kind;
  final GraphLabParams params;

  /// y = a^(x−p)+q 의 역함수는 y = logₐ(x−q)+p. p와 q가 바뀐다.
  factory GraphLabInverse._swapped(GraphLabKind kind, GraphLabParams src) {
    final horizontal = src.expLogQ;
    final vertical = src.expLogP;
    final basic = horizontal.abs() < 1e-9 && vertical.abs() < 1e-9;
    return GraphLabInverse(
      kind,
      GraphLabParams(
        a: src.a,
        p: horizontal,
        q: vertical,
        shiftShape: basic ? ExpLogShape.basic : ExpLogShape.shifted,
      ),
    );
  }
}

class GraphPredictChallenge {
  const GraphPredictChallenge({
    required this.id,
    required this.kind,
    required this.before,
    required this.after,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.because,
  });

  final String id;
  final GraphLabKind kind;
  final GraphLabParams before;
  final GraphLabParams after;
  final String prompt;
  final List<String> choices;
  final int answerIndex;
  final String because;
}

List<GraphPredictChallenge> graphPredictBank(GraphLabKind kind) {
  switch (kind) {
    case GraphLabKind.linear:
      return _linearPredict;
    case GraphLabKind.quadratic:
      return _quadraticPredict;
    case GraphLabKind.cubic:
      return _cubicPredict;
    case GraphLabKind.quartic:
      return _quarticPredict;
    case GraphLabKind.absolute:
      return _absolutePredict;
    case GraphLabKind.rational:
      return _rationalPredict;
    case GraphLabKind.radical:
      return _radicalPredict;
    case GraphLabKind.exponential:
      return _expPredict;
    case GraphLabKind.log:
      return _logPredict;
    case GraphLabKind.trig:
      return _trigPredict;
    case GraphLabKind.circle:
      return _circlePredict;
  }
}

const _linearPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'L1',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 1, b: 1),
    after: GraphLabParams(a: 3, b: 1),
    prompt: '이 기본형에서 a만 1 → 3 으로 바꾸면?',
    choices: [
      '같은 y절편을 지나며 더 가파르게 오른쪽 위로 간다',
      '그래프가 통째로 위로 3만큼 올라가고 기울기도 커진다',
      '기울기는 그대로이고 y절편만 커진다',
    ],
    answerIndex: 0,
    because: 'a는 기울기입니다. y절편 b=1은 그대로라 (0,1)을 지나고, x가 1 늘 때 y가 3 늘도록 가파라집니다.',
  ),
  GraphPredictChallenge(
    id: 'L2',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 2, b: 1),
    after: GraphLabParams(a: -2, b: 1),
    prompt: '이 기본형에서 a만 2 → −2 로 바꾸면?',
    choices: [
      'y절편은 그대로, 기울기만 반대가 되어 오른쪽 아래로 간다',
      '원점을 중심으로 90° 돌고 y절편도 같이 아래로 내려간다',
      'x축 아래로 평행이동한다',
    ],
    answerIndex: 0,
    because: '부호만 바뀐 기울기는 방향을 뒤집습니다. b가 같으므로 여전히 (0,1)을 지납니다.',
  ),
  GraphPredictChallenge(
    id: 'L3',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 2, b: -1),
    after: GraphLabParams(a: 2, b: 3),
    prompt: '이 기본형에서 b만 −1 → 3 으로 바꾸면?',
    choices: [
      '기울기는 그대로, 위쪽으로 4만큼 평행이동한다',
      '기울기가 조금 커져서 오른쪽 위로 더 가파라진다',
      'x축에 대해 대칭이 된다',
    ],
    answerIndex: 0,
    because: 'b는 y절편입니다. 기울기 a=2는 그대로라 평행한 직선이 되고, −1에서 3이므로 위로 4입니다.',
  ),
  GraphPredictChallenge(
    id: 'L4',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 3, b: 2),
    after: GraphLabParams(a: 1, b: 2),
    prompt: '이 기본형에서 a만 3 → 1 로 바꾸면?',
    choices: ['같은 점을 지나되 더 완만해진다', 'y절편이 작아진다', '직선이 세로에 더 가까워져 선다'],
    answerIndex: 0,
    because: '|a|가 작을수록 눕습니다. b=2가 같아 (0,2)는 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'L5',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 2, b: 3),
    after: GraphLabParams(a: 0, b: 3),
    prompt: '이 기본형에서 a를 0으로 두면?',
    choices: [
      'y = 3 인 가로선이 되고, 일차함수가 아니다',
      '원점을 지나는 직선이 된다',
      '기울기가 무한대가 되어 곧은 세로선이 되어 버린다',
    ],
    answerIndex: 0,
    because: 'a=0이면 x항이 사라집니다. 높이는 b=3인 가로선이고, 일차함수 정의(a≠0)를 벗어납니다.',
  ),
  GraphPredictChallenge(
    id: 'L6',
    kind: GraphLabKind.linear,
    before: GraphLabParams(a: 1, b: 4),
    after: GraphLabParams(a: 1, b: 0),
    prompt: '이 기본형에서 b만 0으로 바꾸면?',
    choices: [
      '기울기는 그대로, 원점을 지나도록 내려온다',
      '기울기가 0이 된다',
      'x축과도 만나지 않게 되고 위로만 올라간다',
    ],
    answerIndex: 0,
    because: 'b=0은 y절편이 원점이라는 뜻입니다. a=1은 그대로라 y=x 가 됩니다.',
  ),
];

const _quadraticPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'Q1',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(a: 1, p: 0, q: 0, quadShape: QuadraticShape.vertex),
    after: GraphLabParams(a: -1, p: 0, q: 0, quadShape: QuadraticShape.vertex),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '꼭짓점은 원점 그대로, 위로 볼록으로 뒤집힌다',
      '꼭짓점이 (0,−1)로 내려간다',
      '폭만 조금 좁아지고 볼록 방향은 그대로 유지된다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 볼록 방향을 정합니다. p,q가 0이면 꼭짓점은 원점에 남습니다.',
  ),
  GraphPredictChallenge(
    id: 'Q2',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(a: 1, p: 0, q: 0, quadShape: QuadraticShape.vertex),
    after: GraphLabParams(a: 1, p: 2, q: 0, quadShape: QuadraticShape.vertex),
    prompt: '이 기본형에서 p만 0 → 2 로 바꾸면?',
    choices: [
      '꼭짓점이 오른쪽으로 2만큼 이동한다',
      '꼭짓점이 위로 2만큼 올라가고 축도 움직인다',
      '폭이 두 배로 넓어진다',
    ],
    answerIndex: 0,
    because: 'p는 꼭짓점의 x좌표입니다. y = (x−2)² 는 기준 포물선을 오른쪽으로 2 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'Q3',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(a: 1, p: 1, q: 0, quadShape: QuadraticShape.vertex),
    after: GraphLabParams(a: 1, p: 1, q: -3, quadShape: QuadraticShape.vertex),
    prompt: '이 기본형에서 q만 0 → −3 으로 바꾸면?',
    choices: [
      '꼭짓점이 아래로 3만큼 내려가고, x축과 두 점에서 만난다',
      '축이 왼쪽으로 3만큼 이동하고 포물선의 폭도 함께 좁아진다',
      '위로 볼록으로 뒤집힌다',
    ],
    answerIndex: 0,
    because: 'q는 꼭짓점의 y좌표입니다. (1,−3)으로 내려가면 x축 아래에 있어 두 교점이 생깁니다.',
  ),
  GraphPredictChallenge(
    id: 'Q4',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(a: 1, p: 0, q: 1, quadShape: QuadraticShape.vertex),
    after: GraphLabParams(a: 2, p: 0, q: 1, quadShape: QuadraticShape.vertex),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '꼭짓점은 (0,1) 그대로, 폭만 좁아진다',
      '꼭짓점이 (0,2)로 올라가고 폭은 그대로다',
      '좌우로 2만큼 벌어진다',
    ],
    answerIndex: 0,
    because: '|a|가 클수록 같은 x에서 y가 더 빨리 커져 폭이 좁아 보입니다. p,q는 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'Q5',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(
      a: 1,
      b: 0,
      c: 0,
      quadShape: QuadraticShape.standard,
    ),
    after: GraphLabParams(a: 1, b: 0, c: 3, quadShape: QuadraticShape.standard),
    prompt: '이 기본형에서 c만 0 → 3 으로 바꾸면?',
    choices: [
      'y절편이 3이 되어 통째로 위로 3 이동한다',
      '축이 x=3으로 이동한다',
      '아래로 볼록이 위로 볼록으로 완전히 뒤집힌다',
    ],
    answerIndex: 0,
    because: 'c는 (0,c) — y절편입니다. b=0, a=1이면 모양은 같고 위아래만 움직입니다.',
  ),
  GraphPredictChallenge(
    id: 'Q6',
    kind: GraphLabKind.quadratic,
    before: GraphLabParams(
      a: 1,
      b: 0,
      c: 1,
      quadShape: QuadraticShape.standard,
    ),
    after: GraphLabParams(
      a: 1,
      b: -4,
      c: 1,
      quadShape: QuadraticShape.standard,
    ),
    prompt: '이 기본형에서 b만 0 → −4 로 바꾸면?',
    choices: [
      '축이 x=0에서 x=2로 이동한다 (−b/2a)',
      'y절편이 −4가 되어 그래프가 아래로만 내려간다',
      '폭이 4배로 넓어진다',
    ],
    answerIndex: 0,
    because: '축은 x = −b/(2a) = 4/2 = 2 입니다. c는 y절편이라 (0,1)은 그대로입니다.',
  ),
];

const _cubicPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'C1',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0),
    after: GraphLabParams(a: -1, b: 0, c: 0, d: 0),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '원점은 그대로, 양끝 방향이 뒤집혀 감소형 S가 된다',
      '그래프가 아래로 1만큼 평행이동하고 원점까지 내려간다',
      '이차함수처럼 포물선이 된다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 양끝을 정합니다. a<0이면 x→∞ 일 때 y→−∞ 입니다. 원점은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'C2',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0),
    after: GraphLabParams(a: 1, b: 0, c: 0, d: 3),
    prompt: '이 기본형에서 d만 0 → 3 으로 바꾸면?',
    choices: [
      '모양은 같고 통째로 위로 3 이동한다',
      '기울기가 3배가 된다',
      '원점 대칭이 깨지며 그래프가 좌우로 이동한다',
    ],
    answerIndex: 0,
    because: 'd는 상수항·y절편입니다. 모든 y값에 3을 더하므로 위아래 평행이동입니다.',
  ),
  GraphPredictChallenge(
    id: 'C3',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0),
    after: GraphLabParams(a: 2, b: 0, c: 0, d: 0),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '양끝 방향은 같고, S자가 더 가파르게 일어선다',
      '꼭짓점이 생긴다',
      '왼쪽만 올라가고 오른쪽 끝은 아주 그대로 남는다',
    ],
    answerIndex: 0,
    because: '|a|가 클수록 같은 x에서 |y|가 더 큽니다. 부호가 같아 양끝 방향은 유지됩니다.',
  ),
  GraphPredictChallenge(
    id: 'C4',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0),
    after: GraphLabParams(a: 1, b: 0, c: 2, d: 0),
    prompt: '이 기본형에서 c만 0 → 2 로 바꾸면?',
    choices: [
      '원점 근처가 더 가파른 증가가 된다 (원점 기울기 = c)',
      'y절편이 2가 된다',
      '그래프가 통째로 왼쪽으로 2만큼 이동하고 높이도 함께 바뀐다',
    ],
    answerIndex: 0,
    because: '원점에서의 접선 기울기는 c입니다. c=2이면 원점을 지나가되 더 가파르게 통과합니다.',
  ),
  GraphPredictChallenge(
    id: 'C5',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: -2),
    after: GraphLabParams(a: 1, b: 0, c: 0, d: 2),
    prompt: '이 기본형에서 d만 −2 → 2 로 바꾸면?',
    choices: [
      '아래로 내려가 있던 S자가 위로 4만큼 올라간다',
      'a의 부호가 바뀐다',
      'x축과 더 이상 만나지 않게 되고 위로만 올라간다',
    ],
    answerIndex: 0,
    because: '상수항만 바뀌면 평행이동합니다. −2에서 2이므로 위로 4입니다. 삼차는 항상 어딘가에서 x축과 만납니다.',
  ),
  GraphPredictChallenge(
    id: 'C6',
    kind: GraphLabKind.cubic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0),
    after: GraphLabParams(a: 1, b: -3, c: 0, d: 0),
    prompt: '이 기본형에서 b만 0 → −3 으로 바꾸면?',
    choices: [
      '양끝 방향은 같고, 굽이(변곡점)가 오른쪽으로 움직인다',
      '그래프가 통째로 아래로 3만큼 평행이동하고 높이만 바뀐다',
      '양끝이 뒤집혀 감소형 S가 된다',
    ],
    answerIndex: 0,
    because:
        'b는 x² 계수입니다. a=1일 때 변곡점은 x = −b/3 입니다. b=−3이면 x=1이라 굽이가 오른쪽으로 갑니다. 양끝은 a가 정합니다.',
  ),
];

const _quarticPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'F1',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0, e: 0),
    after: GraphLabParams(a: -1, b: 0, c: 0, d: 0, e: 0),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '양끝이 모두 아래로 향한다 (원점이 가장 높다)',
      '한쪽 끝은 위로, 다른 쪽 끝은 아래로 향하는 S꼴이 된다',
      '그래프가 통째로 아래로 1만큼 내려가고 양끝은 그대로 위를 향한다',
    ],
    answerIndex: 0,
    because: 'x⁴ 은 짝수 차수라 양끝이 같은 쪽을 봅니다. a의 부호가 그 방향을 정해서, a<0이면 양끝이 모두 −∞ 로 갑니다.',
  ),
  GraphPredictChallenge(
    id: 'F2',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: 0, d: 0, e: 0),
    after: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 0),
    prompt: '이 기본형에서 c만 0 → −2 로 바꾸면?',
    choices: [
      '가운데가 눌려 W꼴이 된다 (극소 둘, 극대 하나)',
      '그래프가 통째로 아래로 2만큼 내려가고 모양은 그대로다',
      '원점 근처의 기울기만 바뀌고 W꼴은 생기지 않는다',
    ],
    answerIndex: 0,
    because:
        'f′(x) = 4x³ − 4x = 4x(x − 1)(x + 1) 이라 x = −1, 0, 1 에서 기울기가 0입니다. 극소는 x = ±1, 극대는 x = 0 이고 y축 대칭입니다.',
  ),
  GraphPredictChallenge(
    id: 'F3',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 0),
    after: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 3),
    prompt: '이 기본형에서 e만 0 → 3 으로 바꾸면?',
    choices: [
      '모양은 그대로, 위로 3만큼 평행이동한다',
      '극대·극소의 x좌표가 오른쪽으로 3만큼 움직인다',
      '가운데 봉우리가 사라져서 U꼴이 된다',
    ],
    answerIndex: 0,
    because: 'e는 상수항이라 모든 y값에 3을 더합니다. 도함수는 그대로라 극대·극소의 x좌표는 −1, 0, 1 로 같고 높이만 3 올라갑니다.',
  ),
  GraphPredictChallenge(
    id: 'F4',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 0),
    after: GraphLabParams(a: 1, b: 0, c: -2, d: 1, e: 0),
    prompt: '이 기본형에서 d만 0 → 1 로 바꾸면?',
    choices: [
      '좌우 대칭이 깨져 왼쪽 극소가 오른쪽보다 더 깊어진다',
      '통째로 위로 1만큼 올라가고 모양은 그대로다',
      '원점에서 접선이 x축과 평행한 채 가운데 극대가 사라져 U꼴이 된다',
    ],
    answerIndex: 0,
    because:
        'd는 원점에서의 기울기 f′(0) 입니다. d=1 이면 원점에서 오른쪽 위로 기울어, y축 대칭이 깨지고 왼쪽 극소가 더 낮아집니다. 극대·극소의 개수는 그대로 3개입니다.',
  ),
  GraphPredictChallenge(
    id: 'F5',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 0),
    after: GraphLabParams(a: 1, b: 0, c: 2, d: 0, e: 0),
    prompt: '이 기본형에서 c만 −2 → 2 로 바꾸면?',
    choices: [
      'W꼴이 사라지고 원점이 최저점인 U꼴이 된다',
      '위아래가 뒤집혀 양끝이 아래로 향한다',
      '극소가 세 개로 늘어나 가운데가 더 깊게 눌린 W꼴이 된다',
    ],
    answerIndex: 0,
    because:
        'f′(x) = 4x³ + 4x = 4x(x² + 1) 이라 f′(x) = 0 인 실수는 x = 0 뿐입니다. 부호가 − 에서 + 로 한 번 바뀌어 극소 하나(원점)만 남습니다.',
  ),
  GraphPredictChallenge(
    id: 'F6',
    kind: GraphLabKind.quartic,
    before: GraphLabParams(a: 1, b: 0, c: -2, d: 0, e: 0),
    after: GraphLabParams(a: 0, b: 0, c: -2, d: 0, e: 0),
    prompt: '이 기본형에서 a를 0으로 두면?',
    choices: [
      'x⁴ 항이 사라져 포물선이 되고, 사차함수가 아니다',
      'W꼴이 더 뚜렷해지고 극소가 세 개가 된다',
      '그래프가 통째로 y축 위쪽으로 평행이동하고 모양은 그대로 남는다',
    ],
    answerIndex: 0,
    because: 'a=0이면 x⁴ 항이 없어져 y = −2x² 이 됩니다. 사차함수의 정의(a≠0)를 벗어납니다.',
  ),
];

const _rationalPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'R1',
    kind: GraphLabKind.rational,
    before: GraphLabParams(a: 1, rationalShape: RationalShape.basic),
    after: GraphLabParams(a: -1, rationalShape: RationalShape.basic),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '점근선은 그대로, 가지가 2·4사분면 쪽으로 뒤집힌다',
      '그래프가 아래로 1만큼 이동하고 점근선도 같이 내려간다',
      '세로 점근선이 x=−1이 된다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 사분면을 정합니다. 점근선은 여전히 x=0, y=0 입니다.',
  ),
  GraphPredictChallenge(
    id: 'R2',
    kind: GraphLabKind.rational,
    before: GraphLabParams(a: 1, rationalShape: RationalShape.basic),
    after: GraphLabParams(a: 2, rationalShape: RationalShape.basic),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '점근선은 그대로, 가지가 원점에서 더 멀리 떨어진다',
      '가로 점근선이 y=2가 되고 가지도 위로 더 올라간다',
      '원점을 지나게 된다',
    ],
    answerIndex: 0,
    because: '|a|가 클수록 같은 x에서 |y|가 커져, 가지가 축에서 더 멉니다. 점근선은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'R3',
    kind: GraphLabKind.rational,
    before: GraphLabParams(
      a: 1,
      p: 0,
      q: 0,
      rationalShape: RationalShape.asymptote,
    ),
    after: GraphLabParams(
      a: 1,
      p: 2,
      q: 0,
      rationalShape: RationalShape.asymptote,
    ),
    prompt: '이 기본형에서 p만 0 → 2 로 바꾸면?',
    choices: [
      '세로 점근선이 x=2로 이동하고, 그래프가 통째로 오른쪽 2만큼 간다',
      '가로 점근선이 y=2가 되어 그래프가 통째로 위로 2만큼 더 올라간다',
      '가지의 사분면이 바뀐다',
    ],
    answerIndex: 0,
    because: 'p는 세로 점근선 x=p 입니다. y = 1/(x−2) 는 기본 쌍곡선을 오른쪽으로 2 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'R4',
    kind: GraphLabKind.rational,
    before: GraphLabParams(
      a: 1,
      p: 1,
      q: 0,
      rationalShape: RationalShape.asymptote,
    ),
    after: GraphLabParams(
      a: 1,
      p: 1,
      q: 3,
      rationalShape: RationalShape.asymptote,
    ),
    prompt: '이 기본형에서 q만 0 → 3 으로 바꾸면?',
    choices: [
      '가로 점근선이 y=3이 되어 통째로 위로 3 이동한다',
      '세로 점근선이 x=3이 되어 통째로 오른쪽 3만큼 간다',
      '원점을 지나게 된다',
    ],
    answerIndex: 0,
    because: 'q는 가로 점근선 y=q 입니다. 세로 점근선 x=1은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'R5',
    kind: GraphLabKind.rational,
    before: GraphLabParams(a: 1, rationalShape: RationalShape.basic),
    after: GraphLabParams(
      a: 1,
      p: 0,
      q: -2,
      rationalShape: RationalShape.asymptote,
    ),
    prompt: '이 기본형에서 점근선식 y = a/(x − p) + q 로 바꾸고 q만 −2로 두면?',
    choices: [
      '가로 점근선이 y=−2로 내려가고, 세로는 그대로 x=0',
      '정의역이 x≥−2가 되어 왼쪽 끝이 잘리고 가지도 내려간다',
      '직선 y=−2가 된다',
    ],
    answerIndex: 0,
    because: '점근선식 y = 1/x − 2 는 기본 쌍곡선을 아래로 2 민 것입니다. x=0은 여전히 그리지 않습니다.',
  ),
];

const _radicalPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'I1',
    kind: GraphLabKind.radical,
    before: GraphLabParams(a: 1, p: 0, q: 0, radicalShape: RadicalShape.start),
    after: GraphLabParams(a: 1, p: 3, q: 0, radicalShape: RadicalShape.start),
    prompt: '이 기본형에서 p만 0 → 3 으로 바꾸면?',
    choices: [
      '시작점이 (3, 0)으로 이동하고, x≥3 만 그린다',
      '시작점이 (0, 3)으로 올라가고 정의역은 그대로이다',
      '그래프가 아래로 뒤집힌다',
    ],
    answerIndex: 0,
    because: 'p는 시작점의 x좌표입니다. 루트 안 x−3 ≥ 0 이어야 하므로 정의역이 x≥3 입니다.',
  ),
  GraphPredictChallenge(
    id: 'I2',
    kind: GraphLabKind.radical,
    before: GraphLabParams(a: 1, p: 1, q: 0, radicalShape: RadicalShape.start),
    after: GraphLabParams(a: 1, p: 1, q: -2, radicalShape: RadicalShape.start),
    prompt: '이 기본형에서 q만 0 → −2 로 바꾸면?',
    choices: ['시작점이 (1, −2)로 내려간다', '정의역만 x≥−2가 된다고 본다', '가파름만 달라진다'],
    answerIndex: 0,
    because: 'q는 시작점의 y좌표입니다. 정의역 x≥1은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'I3',
    kind: GraphLabKind.radical,
    before: GraphLabParams(a: 1, p: 0, q: 1, radicalShape: RadicalShape.start),
    after: GraphLabParams(a: -1, p: 0, q: 1, radicalShape: RadicalShape.start),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '시작점 (0,1)은 그대로, 그래프가 아래로 열린다',
      '시작점이 (0,−1)로 옮겨서 가고 아래로 뒤집힌다',
      '정의역이 왼쪽으로 열린다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 위·아래를 정합니다. 시작점은 루트가 0인 점이라 q만 보고 (0,1)에 남습니다.',
  ),
  GraphPredictChallenge(
    id: 'I4',
    kind: GraphLabKind.radical,
    before: GraphLabParams(a: 1, p: 0, q: 0, radicalShape: RadicalShape.start),
    after: GraphLabParams(a: 2, p: 0, q: 0, radicalShape: RadicalShape.start),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '시작점은 원점 그대로, 같은 x에서 더 가파르게 올라간다',
      '시작점이 (2, 0)으로 옮겨 가고 정의역도 x≥2가 된다',
      '정의역이 x≥2가 된다',
    ],
    answerIndex: 0,
    because: '|a|가 클수록 루트 값이 더 크게 곱해져 가파릅니다. 시작점은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'I5',
    kind: GraphLabKind.radical,
    before: GraphLabParams(a: 1, p: 0, q: 0, radicalShape: RadicalShape.start),
    after: GraphLabParams(
      a: 1,
      b: 1,
      c: 4,
      q: 0,
      radicalShape: RadicalShape.expanded,
    ),
    prompt: '이 기본형에서 풀어쓴 식 y = a√(bx + c) + q 로 바꾸면 시작점은?',
    choices: [
      '(−4, 0) — 루트 안이 0이 되는 x에서 출발한다',
      '(4, 0) — 상수 c를 시작점의 x좌표로 그대로 읽는다',
      '(0, 4) — 상수 c를 시작점의 y좌표로 그대로 읽는다',
    ],
    answerIndex: 0,
    because: 'bx+c=0 → x=−4. 그때 y=0입니다. 정의역은 x≥−4 입니다.',
  ),
  GraphPredictChallenge(
    id: 'I6',
    kind: GraphLabKind.radical,
    before: GraphLabParams(
      a: 1,
      b: 1,
      c: 0,
      q: 0,
      radicalShape: RadicalShape.expanded,
    ),
    after: GraphLabParams(
      a: 1,
      b: -1,
      c: 0,
      q: 0,
      radicalShape: RadicalShape.expanded,
    ),
    prompt: '이 기본형에서 b만 1 → −1 로 바꾸면?',
    choices: [
      '시작점은 원점 그대로, 왼쪽으로 열린다 (정의역 x ≤ 0)',
      '시작점이 (−1, 0)으로 가고 정의역도 왼쪽으로 함께 밀린다',
      '위로 1만큼 평행이동한다',
    ],
    answerIndex: 0,
    because:
        'b의 부호가 열리는 방향입니다. b<0이면 루트 안 −x ≥ 0 이라 x ≤ 0 입니다. 시작점은 루트가 0인 x=0 입니다.',
  ),
];

const _expPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'E1',
    kind: GraphLabKind.exponential,
    before: GraphLabParams(a: 2, shiftShape: ExpLogShape.basic),
    after: GraphLabParams(a: 0.5, shiftShape: ExpLogShape.basic),
    prompt: '이 기본형에서 밑만 2 → ½ 로 바꾸면?',
    choices: [
      '(0,1)은 그대로, 증가가 감소로 바뀐다',
      '가로 점근선이 y=½이 되고 그래프가 아래로 내려간다',
      '원점을 지나게 된다',
    ],
    answerIndex: 0,
    because: '0<a<1이면 감소함수입니다. aˣ는 언제나 (0,1)을 지나고 y>0 입니다.',
  ),
  GraphPredictChallenge(
    id: 'E2',
    kind: GraphLabKind.exponential,
    before: GraphLabParams(a: 2, shiftShape: ExpLogShape.basic),
    after: GraphLabParams(a: 3, shiftShape: ExpLogShape.basic),
    prompt: '이 기본형에서 밑만 2 → 3 으로 바꾸면?',
    choices: [
      '(0,1)은 그대로, 오른쪽에서 더 가파르게 커진다',
      '그래프가 위로 1만큼 이동하고 점근선도 같이 올라간다',
      '감소함수가 된다',
    ],
    answerIndex: 0,
    because: '밑이 클수록 같은 x에서 값이 더 큽니다. (0,1)과 y>0, 점근선 y=0은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'E3',
    kind: GraphLabKind.exponential,
    before: GraphLabParams(a: 2, p: 0, q: 0, shiftShape: ExpLogShape.shifted),
    after: GraphLabParams(a: 2, p: 2, q: 0, shiftShape: ExpLogShape.shifted),
    prompt: '이 기본형에서 p만 0 → 2 로 바꾸면?',
    choices: [
      '그래프가 오른쪽으로 2만큼 이동한다. (2,1)을 지난다',
      '가로 점근선이 y=2가 되고 그래프가 위로 2만큼 올라간다',
      '밑이 4가 된다',
    ],
    answerIndex: 0,
    because: 'p는 좌우 이동입니다. y = 2⁽ˣ⁻²⁾ 는 2ˣ 를 오른쪽으로 2 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'E4',
    kind: GraphLabKind.exponential,
    before: GraphLabParams(a: 2, p: 0, q: 0, shiftShape: ExpLogShape.shifted),
    after: GraphLabParams(a: 2, p: 0, q: 3, shiftShape: ExpLogShape.shifted),
    prompt: '이 기본형에서 q만 0 → 3 으로 바꾸면?',
    choices: [
      '가로 점근선이 y=3이 되고, 통째로 위로 3 이동한다',
      '세로 점근선이 x=3이 되어 그래프가 오른쪽으로 3 이동한다',
      '(0,1)을 그대로 지난다',
    ],
    answerIndex: 0,
    because: 'q는 상하 이동이자 가로 점근선입니다. (0,1)은 (0,4)로 올라갑니다.',
  ),
];

const _logPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'G1',
    kind: GraphLabKind.log,
    before: GraphLabParams(a: 2, shiftShape: ExpLogShape.basic),
    after: GraphLabParams(a: 0.5, shiftShape: ExpLogShape.basic),
    prompt: '이 기본형에서 밑만 2 → ½ 로 바꾸면?',
    choices: [
      '(1,0)은 그대로, 증가가 감소로 바뀐다',
      '정의역이 x<0이 된다',
      '세로 점근선이 x=½로 오른쪽으로 이동한다',
    ],
    answerIndex: 0,
    because: '0<a<1이면 감소 로그입니다. (1,0)과 정의역 x>0, 점근선 x=0은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'G2',
    kind: GraphLabKind.log,
    before: GraphLabParams(a: 2, p: 0, q: 0, shiftShape: ExpLogShape.shifted),
    after: GraphLabParams(a: 2, p: 3, q: 0, shiftShape: ExpLogShape.shifted),
    prompt: '이 기본형에서 p만 0 → 3 으로 바꾸면?',
    choices: [
      '세로 점근선이 x=3, 정의역이 x>3, (4,0)을 지난다',
      '가로 점근선이 y=3이 되어 그래프가 위로 3만큼 더 올라간다',
      '원점을 지나게 된다',
    ],
    answerIndex: 0,
    because: 'p는 좌우 이동입니다. 점근선·정의역·(1,0)이 함께 오른쪽으로 3 갑니다.',
  ),
  GraphPredictChallenge(
    id: 'G3',
    kind: GraphLabKind.log,
    before: GraphLabParams(a: 2, p: 1, q: 0, shiftShape: ExpLogShape.shifted),
    after: GraphLabParams(a: 2, p: 1, q: 2, shiftShape: ExpLogShape.shifted),
    prompt: '이 기본형에서 q만 0 → 2 로 바꾸면?',
    choices: [
      '정의역과 세로 점근선은 그대로, 통째로 위로 2 이동한다',
      '정의역이 x>2가 되고 세로 점근선도 x=2로 옮겨 간다',
      '밑이 4가 된다',
    ],
    answerIndex: 0,
    because: 'q는 상하 이동입니다. x=1 점근선과 x>1 정의역은 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'G4',
    kind: GraphLabKind.log,
    before: GraphLabParams(a: 2, shiftShape: ExpLogShape.basic),
    after: GraphLabParams(a: 2, shiftShape: ExpLogShape.basic),
    prompt: '이 기본형에서 그래프가 반드시 지나는 점은?',
    choices: [
      '(1, 0) — 어떤 밑이든 logₐ 1 = 0',
      '(0, 1) — 지수함수의 (0, 1)을 로그에도 쓴다',
      '(2, 2) — 밑이 2라서 (2, 2)를 지난다',
    ],
    answerIndex: 0,
    because: '1의 로그는 0입니다. 지수는 (0,1), 로그는 (1,0) — 서로 y=x 대칭입니다.',
  ),
];

const _trigPredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'T1',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.sin),
    after: GraphLabParams(a: 2, b: 1, trigKind: TrigKind.sin),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '주기는 그대로, 진폭이 2가 되어 위아래로 더 크게 흔들린다',
      '주기가 반으로 줄어든다',
      '그래프가 오른쪽으로 2만큼 이동하고 주기도 함께 더 길어진다',
    ],
    answerIndex: 0,
    because: '|a|가 진폭입니다. 주기는 b가 정하고, b=1이면 여전히 2π입니다.',
  ),
  GraphPredictChallenge(
    id: 'T2',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.sin),
    after: GraphLabParams(a: -1, b: 1, trigKind: TrigKind.sin),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      'x축에 대해 뒤집힌다 (아래로 시작했다가 올라간다)',
      '주기가 음수가 된다',
      '중심선이 y=−1이 되어 물결 전체가 아래로 내려간다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 위아래를 뒤집습니다. 주기는 같고 중심선은 그대로 y=0입니다.',
  ),
  GraphPredictChallenge(
    id: 'T3',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.sin),
    after: GraphLabParams(a: 1, b: 2, trigKind: TrigKind.sin),
    prompt: '이 기본형에서 b만 1 → 2 로 바꾸면?',
    choices: [
      '주기가 2π에서 π로 줄어 더 자주 흔들린다',
      '진폭이 2가 된다',
      '그래프가 위로 2 이동하고 중심선도 y=2가 된다',
    ],
    answerIndex: 0,
    because: '주기는 2π/|b| 입니다. b=2이면 한 번 흔들리는 폭이 반이 됩니다.',
  ),
  GraphPredictChallenge(
    id: 'T4',
    kind: GraphLabKind.trig,
    before: GraphLabParams(
      a: 1,
      b: 1,
      p: 0,
      q: 0,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.phase,
    ),
    after: GraphLabParams(
      a: 1,
      b: 1,
      p: 1,
      q: 0,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.phase,
    ),
    prompt: '이 기본형에서 p만 0 → 1 로 바꾸면?',
    choices: ['물결이 오른쪽으로 1만큼 이동한다', '진폭이 1 커진다', '물결의 주기가 1만큼 더 길어진다'],
    answerIndex: 0,
    because: 'p는 위상(좌우)입니다. sin(x−1)은 sin x 를 오른쪽으로 1 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'T5',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, q: 0, trigKind: TrigKind.cos),
    after: GraphLabParams(a: 1, b: 1, q: 2, trigKind: TrigKind.cos),
    prompt: '이 기본형에서 q만 0 → 2 로 바꾸면?',
    choices: [
      '중심선이 y=2가 되어 통째로 위로 2 이동한다',
      '주기가 2배가 된다',
      '꼭대기가 (0,1)에 남고 진폭만 위로 늘어난다',
    ],
    answerIndex: 0,
    because: 'q는 상하 이동이자 중심선입니다. 진폭·주기는 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'T6',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.sin),
    after: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.cos),
    prompt: '이 기본형에서 sin을 cos로 바꾸면?',
    choices: [
      '같은 물결이 왼쪽으로 π/2 만큼 밀린 모습이다',
      '진폭이 달라진다',
      '점근선이 생기고 물결이 아니라 끊긴 그래프가 된다',
    ],
    answerIndex: 0,
    because: 'cos x = sin(x + π/2) 입니다. 모양은 같고 위상만 다릅니다.',
  ),
  GraphPredictChallenge(
    id: 'T7',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.tan),
    after: GraphLabParams(a: 2, b: 1, trigKind: TrigKind.tan),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '점근선 위치는 그대로, 그 사이에서 더 가파르게 올라간다',
      '주기가 2배가 된다',
      '세로 점근선이 x = 2 로 이동하고 주기도 함께 길어진다',
    ],
    answerIndex: 0,
    because: 'tan의 점근선은 각이 π/2 + kπ 인 곳입니다. a는 그 사이 기울기만 키우고, 주기는 b가 정합니다.',
  ),
  GraphPredictChallenge(
    id: 'T8',
    kind: GraphLabKind.trig,
    before: GraphLabParams(a: 1, b: 1, trigKind: TrigKind.tan),
    after: GraphLabParams(a: 1, b: 2, trigKind: TrigKind.tan),
    prompt: '이 기본형에서 b만 1 → 2 로 바꾸면?',
    choices: [
      '주기가 π에서 π/2로 줄고, 세로 점근선이 더 촘촘해진다',
      '그래프가 위로 2만큼 이동한다',
      '세로 점근선이 다 사라지고 사인처럼 끊기지 않은 물결이 된다',
    ],
    answerIndex: 0,
    because: 'tan의 주기는 π/|b| 입니다. b=2이면 점근선 사이가 절반으로 줄어 더 촘촘해집니다.',
  ),
  GraphPredictChallenge(
    id: 'T9',
    kind: GraphLabKind.trig,
    before: GraphLabParams(
      a: 1,
      b: 1,
      c: 0,
      q: 0,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.expanded,
    ),
    after: GraphLabParams(
      a: 1,
      b: 1,
      c: 1,
      q: 0,
      trigKind: TrigKind.sin,
      trigShape: TrigShape.expanded,
    ),
    prompt: '이 기본형에서 c만 0 → 1 로 바꾸면?',
    choices: ['물결이 왼쪽으로 1만큼 이동한다', '주기가 1 짧아진다', '진폭이 1 커지고 주기도 함께 늘어난다'],
    answerIndex: 0,
    because: 'sin(x+1)은 sin(x−(−1))과 같습니다. 물결이 왼쪽으로 1 이동합니다. 진폭과 주기는 그대로입니다.',
  ),
];

const _absolutePredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'A1',
    kind: GraphLabKind.absolute,
    before: GraphLabParams(a: 1, p: 0, q: 0),
    after: GraphLabParams(a: -1, p: 0, q: 0),
    prompt: '이 기본형에서 a만 1 → −1 로 바꾸면?',
    choices: [
      '꼭짓점은 원점 그대로, 아래로 열린다',
      '꼭짓점이 (0, −1)로 내려가고 아래로 열린다',
      '그래프가 왼쪽으로 1 이동한다',
    ],
    answerIndex: 0,
    because: 'a의 부호가 열리는 방향입니다. 꼭짓점 (p, q)는 a가 바뀌어도 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'A2',
    kind: GraphLabKind.absolute,
    before: GraphLabParams(a: 1, p: 0, q: 0),
    after: GraphLabParams(a: 1, p: 2, q: 0),
    prompt: '이 기본형에서 p만 0 → 2 로 바꾸면?',
    choices: [
      '꼭짓점이 (2, 0)으로 가서 통째로 오른쪽 2 이동한다',
      '기울기의 절댓값이 2가 되어 양쪽 직선이 훨씬 더 가파라진다',
      '아래로 열린다',
    ],
    answerIndex: 0,
    because: 'p는 꼭짓점의 x좌표입니다. y = |x−2| 는 y = |x| 를 오른쪽으로 2 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'A3',
    kind: GraphLabKind.absolute,
    before: GraphLabParams(a: 1, p: 0, q: 0),
    after: GraphLabParams(a: 1, p: 0, q: -1),
    prompt: '이 기본형에서 q만 0 → −1 로 바꾸면?',
    choices: [
      '모양은 그대로, 꼭짓점이 (0, −1)로 내려간다',
      '오른쪽으로 1 이동한다',
      '두 직선의 기울기 부호가 바뀌고 아래로 향해 열린다',
    ],
    answerIndex: 0,
    because: 'q는 꼭짓점의 y좌표입니다. 기울기 a와 −a 는 그대로입니다.',
  ),
  GraphPredictChallenge(
    id: 'A4',
    kind: GraphLabKind.absolute,
    before: GraphLabParams(a: 1, p: 0, q: 0),
    after: GraphLabParams(a: 2, p: 0, q: 0),
    prompt: '이 기본형에서 a만 1 → 2 로 바꾸면?',
    choices: [
      '꼭짓점은 원점 그대로, 양쪽 직선이 더 가파라진다',
      '꼭짓점이 (2, 0)으로 간다',
      '한쪽으로만 가파라지고 반대쪽 기울기는 그대로 남는다',
    ],
    answerIndex: 0,
    because: '|a|가 크면 꼭짓점 양쪽의 기울기 절댓값이 함께 커집니다. 오른쪽 기울기는 a, 왼쪽은 −a 입니다.',
  ),
];

const _circlePredict = <GraphPredictChallenge>[
  GraphPredictChallenge(
    id: 'O1',
    kind: GraphLabKind.circle,
    before: GraphLabParams(a: 2, circleShape: CircleShape.standard),
    after: GraphLabParams(a: 3, circleShape: CircleShape.standard),
    prompt: '이 기본형에서 r만 2 → 3 으로 바꾸면?',
    choices: ['중심은 원점 그대로, 원이 더 커진다', '중심이 (3, 0)으로 이동하고 커진다', '원이 직선이 된다'],
    answerIndex: 0,
    because: 'r은 반지름입니다. (p, q)가 원점이면 중심은 그대로이고 원만 커집니다.',
  ),
  GraphPredictChallenge(
    id: 'O2',
    kind: GraphLabKind.circle,
    before: GraphLabParams(a: 2, circleShape: CircleShape.standard),
    after: GraphLabParams(a: 2, p: 3, circleShape: CircleShape.standard),
    prompt: '이 기본형에서 p만 0 → 3 으로 바꾸면?',
    choices: [
      '반지름은 그대로, 중심이 (3, 0)으로 가서 오른쪽으로 3 이동한다',
      '반지름이 3이 된다',
      '중심이 (0, 3)으로 올라가고 반지름은 그대로 같은 원 위에 남는다',
    ],
    answerIndex: 0,
    because: 'p는 중심의 x좌표입니다. (x−3)² + y² = 4 는 같은 원을 오른쪽으로 3 민 모습입니다.',
  ),
  GraphPredictChallenge(
    id: 'O3',
    kind: GraphLabKind.circle,
    before: GraphLabParams(a: 2, circleShape: CircleShape.standard),
    after: GraphLabParams(a: 2, q: -2, circleShape: CircleShape.standard),
    prompt: '이 기본형에서 q만 0 → −2 로 바꾸면?',
    choices: [
      '반지름은 그대로, 중심이 (0, −2)로 내려간다',
      '반지름이 2 줄어든다',
      '원이 사라져 점을 그리지 않고 반지름도 함께 줄어든다',
    ],
    answerIndex: 0,
    because: 'q는 중심의 y좌표입니다. 반지름 r=2는 그대로라 원점이 원 위에 있습니다.',
  ),
  GraphPredictChallenge(
    id: 'O4',
    kind: GraphLabKind.circle,
    before: GraphLabParams(a: 0, b: 0, c: -4, circleShape: CircleShape.general),
    after: GraphLabParams(a: -2, b: 0, c: -4, circleShape: CircleShape.general),
    prompt: '이 기본형에서 a만 0 → −2 로 바꾸면?',
    choices: [
      '중심이 (1, 0)으로 움직이고, 반지름도 커진다',
      '중심은 그대로 원점에만 남고, 반지름만 2가 된다',
      '그래프가 직선이 된다',
    ],
    answerIndex: 0,
    because:
        '중심의 x좌표는 −a/2 입니다. a=−2이면 x=1. r² = (a/2)² − c = 1+4 = 5 라 반지름도 커집니다.',
  ),
  GraphPredictChallenge(
    id: 'O5',
    kind: GraphLabKind.circle,
    before: GraphLabParams(a: 0, b: 0, c: -1, circleShape: CircleShape.general),
    after: GraphLabParams(a: 0, b: 0, c: 2, circleShape: CircleShape.general),
    prompt: '이 기본형에서 c만 −1 → 2 로 바꾸면?',
    choices: [
      '만족하는 점이 없어 원을 그리지 않는다',
      '반지름이 2인 원이 된다',
      '중심이 (0, 2)로 올라가고 반지름도 더 커진다',
    ],
    answerIndex: 0,
    because: 'a=b=0이면 r² = −c 입니다. c=2이면 r²가 음수라 이 식을 만족하는 점이 없습니다.',
  ),
];

double snapHalf(double v) => (v * 2).round() / 2;

/// 계수 a의 칸. 0.5 간격에 ±1/4만 끼워 넣는다.
const List<double> graphLabAStops = <double>[
  -3,
  -2.5,
  -2,
  -1.5,
  -1,
  -0.5,
  -0.25,
  0,
  0.25,
  0.5,
  1,
  1.5,
  2,
  2.5,
  3,
];

double stepGraphLabA(double value, int direction) {
  final dir = direction < 0 ? -1 : 1;
  var nearest = 0;
  var nearestDist = double.infinity;
  for (var i = 0; i < graphLabAStops.length; i++) {
    final dist = (graphLabAStops[i] - value).abs();
    if (dist < nearestDist) {
      nearest = i;
      nearestDist = dist;
    }
  }
  var index = nearest + dir;
  if (index < 0) index = 0;
  if (index >= graphLabAStops.length) index = graphLabAStops.length - 1;
  return graphLabAStops[index];
}

/// 아래 첨자 글: graphSubscript('2') → ₂, '1/2' → ₁⁄₂, '−3' → ₋₃ (로그의 밑).
String graphSubscript(String s) {
  const digits = '₀₁₂₃₄₅₆₇₈₉';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    if (d != null) {
      b.write(digits[d]);
    } else if (ch == '/') {
      b.write('⁄');
    } else if (ch == '−' || ch == '-') {
      b.write('₋');
    } else if (ch == '.') {
      b.write('.');
    } else {
      b.write(ch);
    }
  }
  return b.toString();
}

String graphNum(num n) {
  final v = n.toDouble();
  if (v < 0) return '−${graphNum(-v)}';
  if ((v - v.round()).abs() < 1e-9) return '${v.round()}';
  final quarters = v * 4;
  final q = quarters.round();
  if ((quarters - q).abs() < 1e-8 && q.isOdd) return graphFrac(v, 1);
  return v.toStringAsFixed(1);
}

String _parenIfFrac(String shown) {
  if (!shown.contains('/')) return shown;
  if (shown.startsWith('−')) return '−(${shown.substring(1)})';
  return '($shown)';
}

String graphInt(num n) => graphNum(n);

String _signed(num n) {
  final v = n.toDouble();
  if (v < 0) return '− ${graphNum(-v)}';
  return '+ ${graphNum(v)}';
}

String _coeffTerm(num n, String variable) {
  final v = n.toDouble();
  if ((v - 1).abs() < 1e-9) return variable;
  if ((v + 1).abs() < 1e-9) return '−$variable';
  return '${_parenIfFrac(graphNum(v))}$variable';
}

String _signedTerm(num n, String variable) {
  final v = n.toDouble();
  if ((v - 1).abs() < 1e-9) return '+ $variable';
  if ((v + 1).abs() < 1e-9) return '− $variable';
  if (v > 0) return '+ ${graphNum(v)}$variable';
  return '− ${graphNum(-v)}$variable';
}

String graphFrac(num num_, num den) {
  if (den == 0) return '?';
  final n0 = num_.toDouble();
  final d0 = den.toDouble();
  var scale = 1;
  for (var s = 1; s <= 16; s *= 2) {
    final ns = n0 * s;
    final ds = d0 * s;
    if ((ns - ns.round()).abs() < 1e-8 && (ds - ds.round()).abs() < 1e-8) {
      scale = s;
      break;
    }
  }
  var n = (n0 * scale).round();
  var d = (d0 * scale).round();
  if (d == 0) return '?';
  if (d < 0) {
    n = -n;
    d = -d;
  }
  final g = n.gcd(d);
  if (g != 0) {
    n ~/= g;
    d ~/= g;
  }
  if (d == 1) return graphNum(n);
  final sign = n < 0 ? '−' : '';
  return '$sign${n.abs()}/$d';
}
