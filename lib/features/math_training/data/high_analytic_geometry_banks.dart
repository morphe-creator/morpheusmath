import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 고등 해석기하(거리·내분·직선·원) 조합형 문항 뱅크.
///
/// 깨끗한 수: 정수 좌표(대략 −8..8), 정돈된 분수, 교과서형 근호(√2, √5, 2√3).
/// 더러운 소수·미정리 근호·완전제곱 근호(√4, √9…)는 후보에서 버린다.
class HighAnalyticGeometryBanks {
  HighAnalyticGeometryBanks._();

  static const handledIds = {
    'H-GEO-22',
    'H-GEO-23',
    'H-GEO-24',
    'H-GEO-25',
    'H-GEO-26',
    'H-GEO-27',
    'H-GEO-66',
    'H-GEO-28',
    'H-GEO-29',
    'H-GEO-30',
    'H-GEO-31',
    'H-GEO-34',
    'H-GEO-32',
    'H-GEO-33',
    'H-GEO-35',
    'H-GEO-38',
    'H-GEO-40',
    'H-GEO-41',
    'H-GEO-42',
    'H-GEO-43',
    'H-GEO-44',
    'H-GEO-45',
    'H-GEO-46',
    'H-GEO-47',
    'H-GEO-48',
    'H-GEO-49',
    'H-GEO-72',
    'H-GEO-73',
    'H-GEO-74',
    'H-GEO-50',
    'H-GEO-51',
    'H-GEO-60',
    'H-GEO-55',
    'H-GEO-56',
    'H-GEO-57',
    'H-GEO-36',
    'H-GEO-37',
    'H-GEO-58',
    'H-GEO-59',
    'H-GEO-39',
    'H-GEO-71',
  };

  static bool handles(String levelId) => handledIds.contains(levelId);

  static const niceR2 = [
    1,
    2,
    4,
    5,
    8,
    9,
    10,
    13,
    16,
    18,
    20,
    25,
    29,
    32,
    36,
    40,
    45,
    50,
  ];

  static const triples = <(int, int, int)>[
    (3, 4, 5),
    (5, 12, 13),
    (6, 8, 10),
    (8, 15, 17),
    (9, 12, 15),
    (7, 24, 25),
    (20, 21, 29),
    (4, 3, 5),
    (12, 5, 13),
    (8, 6, 10),
  ];

  static const slopes = <(int, int)>[
    (1, 1),
    (2, 1),
    (1, 2),
    (3, 1),
    (1, 3),
    (3, 2),
    (2, 3),
    (-1, 1),
    (-2, 1),
    (-1, 2),
    (3, -1),
    (-3, 2),
    (4, 1),
    (1, 4),
    (-3, 1),
    (5, 2),
  ];

  static List<MathProblem> generate(String levelId, int count, Random random) {
    final seed = levelId.codeUnits.fold(0, (a, b) => a + b);
    final rng = Random(seed + random.nextInt(9999));
    final makers = _makers(levelId);
    if (makers.isEmpty) return const [];

    final seeds = _seedProblems(levelId);
    final used = <String>{for (final p in seeds) p.question};
    final out = <MathProblem>[...seeds];
    var i = 0;
    while (out.length < count && i < count * 90) {
      final p = makers[i % makers.length](rng, i);
      i++;
      if (p == null || !used.add(p.question)) continue;
      out.add(p);
    }
    if (out.length > count) return out.sublist(0, count);
    return out;
  }

  static List<MathProblem? Function(Random, int)> _makers(String id) {
    return switch (id) {
      'H-GEO-22' => [_d22Compute, _d22Find, _d22Mc, _d22Interpret],
      'H-GEO-23' => [_d23Compute, _d23Axis, _d23Mc, _d23Reverse],
      'H-GEO-24' => [_d24UnknownY, _d24UnknownX, _d24Both, _d24ChooseEq],
      'H-GEO-25' => [_d25XAxis, _d25YAxis, _d25Reverse, _d25Choose],
      'H-GEO-26' => [_d26FindP, _d26MinLen, _d26FindImage, _d26Reflect],
      'H-GEO-27' => [_d27FindP, _d27MinValue, _d27Reverse, _d27WhyMid],
      'H-GEO-66' => [_d66FindP, _d66Reverse, _d66Other, _d66Mid],
      'H-GEO-28' => [_d28FindX, _d28FindY, _d28OneOne, _d28Reverse],
      'H-GEO-29' => [_d29Unknown, _d29FindRatio, _d29FindEnd],
      'H-GEO-30' => [_d30FindP, _d30Reverse, _d30ASide, _d30NoOneOne],
      'H-GEO-31' => [_d31Unknown, _d31FindRatio, _d31FindEnd],
      'H-GEO-34' => [_d34FindG, _d34Reverse, _d34Median],
      'H-GEO-32' => [_d32Coord, _d32Both, _d32Axis, _d32Mc],
      'H-GEO-33' => [_d33Unknown, _d33Sum, _d33FindB, _d33Mc],
      'H-GEO-35' => [_d35Unknown, _d35FindY, _d35Median],
      'H-GEO-38' => [_d38MedianSq, _d38FindSide, _d38Right, _d38Sum],
      'H-GEO-40' => [_d40Center, _d40Radius, _d40Pair, _d40CenterX],
      'H-GEO-41' => [
        _d41Write,
        _d41ThroughOrigin,
        _d41ThroughAxis,
        _d41ReverseR,
      ],
      'H-GEO-42' => [_d42Center, _d42Radius, _d42Origin],
      'H-GEO-43' => [_d43K, _d43Radius, _d43Area, _d43ReverseK],
      'H-GEO-44' => [_d44Count, _d44Axis, _d44Reverse, _d44Two],
      'H-GEO-45' => [_d45Axis, _d45Line, _d45Touch, _d45Reverse],
      'H-GEO-46' => [_d46Judge, _d46Reverse, _d46Two, _d46Inner],
      'H-GEO-47' => [_d47X, _d47Pts, _d47Reverse],
      'H-GEO-48' => [_d48Axis, _d48Eq, _d48Reverse, _d48Exp],
      'H-GEO-49' => [
        _d49OnCircle,
        _d49OnCircleOff,
        _d49External,
        _d49ExternalOff,
        _d49SlopeM,
        _d49App1,
        _d49App2,
        _d49App3,
      ],
      'H-GEO-72' => [_d72Len, _d72Rev, _d72Off, _d72Sq],
      'H-GEO-73' => [_d73Count, _d73Name, _d73RevPos, _d73RevDelta],
      'H-GEO-74' => [_d74Axis, _d74Eq, _d74Reverse, _d74On],
      'H-GEO-50' => [_d50Coord, _d50Reverse, _d50Circ, _d50Eq],
      'H-GEO-51' => [_d51Coord, _d51Reverse, _d51Eq, _d51R],
      'H-GEO-60' => [_d60Compose, _d60Order, _d60Circ, _d60Mc],
      'H-GEO-55' => [_d55Write, _d55Horiz, _d55Vert, _d55Frac, _d55On],
      'H-GEO-56' => [_d56Eq, _d56Slope, _d56Special],
      'H-GEO-57' => [
        _d57ToSlope,
        _d57ToGeneral,
        _d57Read,
        _d57FracToGen,
        _d57Vert,
        _d57Same,
        _d57XInt,
        _d57InterceptForm,
      ],
      'H-GEO-36' => [
        _d36Slope,
        _d36FromEq,
        _d36Reverse,
        _d36Horiz,
        _d36Mc,
        _d36Vert,
      ],
      'H-GEO-37' => [_d37Write, _d37Intercept, _d37Horiz, _d37Vert],
      'H-GEO-58' => [_d58Intersect, _d58Parallel, _d58Missing, _d58Coincide],
      'H-GEO-59' => [
        _d59Judge,
        _d59WritePara,
        _d59WritePerp,
        _d59HorizVert,
        _d59GenJudge,
      ],
      'H-GEO-39' => [
        _d39General,
        _d39Slope,
        _d39Zero,
        _d39Unknown,
        _d39Axis,
        _d39ParaDist,
        _d39Foot,
      ],
      'H-GEO-71' => [_d71Shoelace, _d71BaseH, _d71Zero],
      _ => const [],
    };
  }

  static int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a == 0 ? 1 : a;
  }

  static bool _isSq(int n) {
    if (n < 0) return false;
    var i = 0;
    while (i * i < n) {
      i++;
    }
    return i * i == n;
  }

  static String _sqrt(int n) {
    if (n <= 0) return '0';
    var coeff = 1;
    var rest = n;
    for (var i = 2; i * i <= rest; i++) {
      while (rest % (i * i) == 0) {
        rest ~/= i * i;
        coeff *= i;
      }
    }
    if (rest == 1) return '$coeff';
    if (coeff == 1) return '√$rest';
    return '$coeff√$rest';
  }

  /// |n|/√dSq 를 교과서형으로: √2, 2√3, √5/5, 3√2/2. 1/√k·√4 금지.
  static String _distOverSqrt(int n, int dSq) {
    n = n.abs();
    if (dSq <= 0) return '$n';
    var coeff = 1;
    var rest = dSq;
    for (var i = 2; i * i <= rest; i++) {
      while (rest % (i * i) == 0) {
        rest ~/= i * i;
        coeff *= i;
      }
    }
    if (rest == 1) return _frac(n, coeff);
    final den = coeff * rest;
    final g = _gcd(n, den);
    final nn = n ~/ g;
    final dd = den ~/ g;
    final rad = nn == 1 ? '√$rest' : '${nn}√$rest';
    if (dd == 1) return rad;
    return '$rad/$dd';
  }

  static String _frac(int n, int d) {
    if (d == 0) return '?';
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n, d);
    n ~/= g;
    d ~/= g;
    if (d == 1) return '$n';
    if (n < 0) return '-${-n}/$d';
    return '$n/$d';
  }

  static String _pt(int x, int y) => '($x, $y)';

  static String _lineY(int mn, int md, int b) {
    final g = _gcd(mn, md);
    mn ~/= g;
    md ~/= g;
    if (md < 0) {
      mn = -mn;
      md = -md;
    }
    String mPart;
    if (md == 1) {
      mPart = mn == 1
          ? ''
          : mn == -1
          ? '-'
          : '$mn';
    } else {
      mPart = '(${_frac(mn, md)})';
    }
    final mx = '${mPart}x';
    if (b == 0) return 'y=$mx';
    if (b > 0) return 'y=$mx+$b';
    return 'y=$mx$b';
  }

  static String _circle(int a, int b, int r2) {
    final xs = a == 0
        ? 'x²'
        : a > 0
        ? '(x-$a)²'
        : '(x+${-a})²';
    final ys = b == 0
        ? 'y²'
        : b > 0
        ? '(y-$b)²'
        : '(y+${-b})²';
    return '$xs+$ys=$r2';
  }

  static String _genLine(int a, int b, int c) {
    final parts = <String>[];
    if (a != 0)
      parts.add(
        a == 1
            ? 'x'
            : a == -1
            ? '-x'
            : '${a}x',
      );
    if (b != 0) {
      final t = b == 1
          ? 'y'
          : b == -1
          ? '-y'
          : '${b}y';
      if (parts.isEmpty) {
        parts.add(t);
      } else {
        parts.add(b > 0 ? '+$t' : t);
      }
    }
    if (c != 0) {
      parts.add(c > 0 ? '+$c' : '$c');
    }
    return '${parts.join(' ')} = 0';
  }

  /// Integer-slope term: x, -x, 2x (never 1x / 0x).
  static String _mx(int m) {
    if (m == 1) return 'x';
    if (m == -1) return '-x';
    return '${m}x';
  }

  static String _intLineY(int m, int b) => _lineY(m, 1, b);

  /// ax+by+c=0 with a>0 (a=0이면 b>0), gcd 1.
  static (int, int, int) _normAbc(int a, int b, int c) {
    if (a < 0 || (a == 0 && b < 0)) {
      a = -a;
      b = -b;
      c = -c;
    }
    final g = _gcd(_gcd(a.abs(), b.abs()), c.abs());
    if (g > 1) {
      a ~/= g;
      b ~/= g;
      c ~/= g;
    }
    return (a, b, c);
  }

  static String _genLineNorm(int a, int b, int c) {
    final n = _normAbc(a, b, c);
    return _genLine(n.$1, n.$2, n.$3);
  }

  /// 절편형 x/p + y/q = 1 (p,q ≠ 0, ±1은 호출측에서 피함).
  static String _interceptForm(int p, int q) {
    String term(int n, String v) {
      if (n < 0) return '$v/($n)';
      return '$v/$n';
    }

    return '${term(p, 'x')} + ${term(q, 'y')} = 1';
  }

  static const _fs22 = [
    '① 두 점의 좌표를 적어.',
    '② AB = |b−a| 를 써.',
    '③ 음수는 괄호를 치고 절댓값을 계산해.',
    '④ 답이 0 이상인지 확인해.',
  ];

  static const _fs23 = [
    '① Δx, Δy를 구해.',
    '② 한쪽이 0이면 |차|만 써.',
    '③ 아니면 제곱합의 제곱근을 구해.',
    '④ 완전제곱이면 정수로 고쳐.',
  ];

  static const _fs24 = [
    '① Δx, Δy를 미지수를 포함해 적어.',
    '② 양변을 제곱해 Δx²+Δy²=k² 로 바꿔.',
    '③ ± 해를 구한 뒤 조건(k>0 등)에 맞는 값을 골라.',
    '④ 거리 공식에 다시 넣어 검산해.',
  ];

  static const _fs25 = [
    '① 축 위 점을 P(a, 0) 또는 P(0, b)로 둬.',
    '② PA²=PB² 로 제곱근을 없애.',
    '③ 전개해 a²(또는 b²)을 지우고 일차식을 풀어.',
    '④ 중점을 P로 쓰지 않았는지 확인해.',
  ];

  static const _fs26 = [
    '① A, B가 축의 같은 쪽인지 봐.',
    '② 한 점을 축에 대칭해. (x, y)→(x, −y)',
    '③ 대칭점과 다른 점을 곧은 선으로 잇고 축과의 교점을 구해.',
    '④ ²가 있으면 이 방법이 아님을 확인해.',
  ];

  static const _fs27 = [
    '① 식을 보고 ²가 있는지 확인해.',
    '② P의 x는 두 x의 평균이야.',
    '③ 최솟값을 물으면 그 x를 대입해.',
    '④ 가운데 점의 y를 그대로 쓰지 않았는지 봐.',
  ];

  static const _fs32 = [
    '① 두 점의 x를 더해 2로 나눠.',
    '② 두 점의 y를 더해 2로 나눠.',
    '③ 합만 적고 나누기를 빠뜨리지 않아.',
    '④ 거리의 절반과 혼동하지 않아.',
  ];

  static const _fs33 = [
    '① 중점 공식의 양변에 2를 곱해.',
    '② 아는 좌표를 대입해.',
    '③ 한 좌표씩 일차로 풀어.',
    '④ 구한 점으로 다시 중점을 검산해.',
  ];

  static const _fs29 = [
    '① 비 m:n과 미지 좌표를 확인해.',
    '② 그 좌표의 내분 공식만 써.',
    '③ 분모 m+n을 양변에 곱해.',
    '④ 구한 점으로 다시 내분해 검산해.',
  ];

  static const _fs30 = [
    '① 외분인지, m≠n인지 확인해.',
    '② 분모 m−n 공식을 써.',
    '③ 맞은편에 마이너스를 붙여.',
    '④ P가 선분 밖인지 그려.',
  ];

  static const _fs31 = [
    '① 외분인지, m≠n인지 확인해.',
    '② 분모 m−n인 공식을 써.',
    '③ 부호를 끝까지 가져가.',
    '④ 답이 선분 밖인지 그려.',
  ];

  static const _fs34 = [
    '① 세 꼭짓점의 좌표를 적어.',
    '② 각 좌표를 더해 3으로 나눠.',
    '③ 중점(÷2)과 섞지 않아.',
    '④ G가 삼각형 안인지 봐.',
  ];

  static const _fs35 = [
    '① 3G = A+B+C 를 적어.',
    '② 아는 점을 빼고 나머지를 구해.',
    '③ 한 좌표씩 계산해.',
    '④ 세 점의 평균이 G인지 검산해.',
  ];

  static String _expl({
    required String formula,
    required List<String> steps,
    required String solution,
    required List<String> follow,
    List<String>? tips,
    String? note,
  }) {
    var sol = solution.trim();
    if (!sol.contains('※ 주의')) {
      final caution = _cautionFromFormula(formula);
      if (caution != null) sol = '$sol\n$caution';
    }
    return HighGeometryExplanation.build(
      formula: formula,
      steps: steps,
      solutionSteps: sol,
      followSteps: follow,
      tips: tips ?? _tipsFromFormula(formula),
      note: note,
    );
  }

  static String? _cautionFromFormula(String f) {
    if (f.contains('외분') || f.contains('m−n') || f.contains('m-n')) {
      return '※ 주의: 구한 P가 선분 안에 있으면 내분(분모 m+n)을 쓴 것이다. 외분은 분모 m−n, 점은 연장선 위.';
    }
    if (f.contains('내분') ||
        f.contains('m+n') ||
        f.contains('n·A') ||
        f.contains('n x₁') ||
        f.contains('n y₁') ||
        f.contains('n·x') ||
        f.contains('n·k') ||
        f.contains('n·0') ||
        f.contains('n·k +')) {
      return '※ 주의: A에는 맞은편 비 n을 곱한다. A에 m을 곱하면 비가 뒤집힌다. P는 A와 B 사이여야 한다.';
    }
    return null;
  }

  static List<String>? _tipsFromFormula(String f) {
    if (f.contains('외분') || f.contains('m−n') || f.contains('m-n')) {
      return const [
        '예: A(1,2), B(7,8), 3:1을 내분(분모 4)하면 선분 안. 외분은 분모 2, P(10,11)로 B 밖.',
        '1:1 외분은 분모 0이라 구하지 않는다. 중점은 1:1 내분이다.',
      ];
    }
    if (f.contains('내분') ||
        f.contains('m+n') ||
        f.contains('n·A') ||
        f.contains('n x₁') ||
        f.contains('n y₁') ||
        f.contains('n·x') ||
        f.contains('n·k') ||
        f.contains('n·0')) {
      return const [
        '예: A=2, B=8, 1:2에서 A에 1·B에 2를 곱하면 P=6(2:1). 올바른 식은 A에 2, B에 1 → P=4.',
        '칸으로 검산한다. 2──4──────8 은 1:2, 2──6──8 은 2:1.',
      ];
    }
    return null;
  }

  /// v5 예제 A=−6,B=12 / 개념 예제 A=−7,B=4 는 Lv1 퀴즈에서 제외.
  static bool _bannedLv1Pair(int a, int b) {
    final lo = a < b ? a : b;
    final hi = a < b ? b : a;
    return (lo == -6 && hi == 12) || (lo == -7 && hi == 4);
  }

  static MathProblem _fill({
    required String q,
    required String a,
    required String expl,
    GeometryDiagramExtras? extras,
    List<String> symbols = const [],
    String? hint,
  }) {
    return MathProblem(
      question: q,
      answer: a,
      explanation: expl,
      hint: hint,
      symbols: symbols,
      horizontalLayout: true,
      geometryExtras: extras,
    );
  }

  static MathProblem _mc({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String expl,
    GeometryDiagramExtras? extras,
    Random? rng,
  }) {
    final seen = <String>{correct};
    final opts = <String>[correct];
    for (final d in distractors) {
      if (seen.add(d)) opts.add(d);
      if (opts.length == 4) break;
    }
    var n = 1;
    while (opts.length < 4) {
      final s = '$n';
      n++;
      if (seen.add(s)) opts.add(s);
    }
    opts.shuffle(rng ?? Random(correct.hashCode ^ stem.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer(stem);
    for (var i = 0; i < opts.length; i++) {
      buf.writeln();
      buf.write('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString(),
      answer: '$idx',
      explanation: expl,
      geometryExtras: extras,
    );
  }

  static const _fs66 = [
    '① 비 m:n을 확인해.',
    '② A에 n, B에 m을 곱해.',
    '③ 분모 m+n으로 나눠.',
    '④ 칸 비 AP:PB로 검산해.',
  ];

  static GeometryDiagramExtras _nlDiv({
    required int a,
    required int b,
    required int m,
    required int n,
    required int p,
    String t = '',
  }) {
    final lo = (a < b ? a : b) - 1;
    final hi = (a > b ? a : b) + 1;
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.numberLineInternalDivision,
      labels: t.isEmpty
          ? ['internal', 'P', 'AP:PB = $m:$n']
          : ['internal', 'P', 'AP:PB = $m:$n', t],
      markedSides: ['$a', '$b', '$m', '$n', '$p', '$lo', '$hi'],
      role: GeometryDiagramRole.essential,
    );
  }

  static GeometryDiagramExtras _nl(
    int a,
    int? b, {
    String t = '',
    String dir = '',
    GeometryDiagramRole role = GeometryDiagramRole.scaffold,
  }) {
    final labels = <String>['$a'];
    if (b != null) {
      labels.add('$b');
    } else if (dir.isNotEmpty) {
      labels.add(dir);
    }
    if (t.isNotEmpty) labels.add(t);
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.numberLineDistance,
      labels: labels,
      role: role,
    );
  }

  static List<String> _uniqueDistractors(String correct, List<String> cands) {
    final seen = <String>{correct};
    final out = <String>[];
    for (final c in cands) {
      if (c.isEmpty) continue;
      if (seen.add(c)) out.add(c);
      if (out.length >= 3) break;
    }
    var n = 1;
    while (out.length < 3) {
      final s = '$n';
      n++;
      if (seen.add(s)) out.add(s);
    }
    return out;
  }

  static GeometryDiagramExtras _coord({
    required String type,
    required String hi,
    required String caption,
    required List<String> coords,
    String t = '',
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.coordinateDivision,
    labels: t.isEmpty ? [type, hi, caption] : [type, hi, caption, t],
    markedSides: coords,
    role: GeometryDiagramRole.scaffold,
  );

  static GeometryDiagramExtras _lineEx({
    required String type,
    required String caption,
    required String m1,
    required int b1,
    int? px,
    int? py,
    String m2 = '',
    int? b2,
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.perpendicularLines,
    labels: [type, caption],
    markedSides: [
      m1,
      '$b1',
      px?.toString() ?? '',
      py?.toString() ?? '',
      m2,
      b2?.toString() ?? '',
    ],
    role: GeometryDiagramRole.scaffold,
  );

  static GeometryDiagramExtras _circ({
    required String type,
    required String caption,
    required num cx,
    required num cy,
    required num r,
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleEquation,
      labels: [type, caption],
      markedSides: [n(cx), n(cy), n(r)],
      role: GeometryDiagramRole.scaffold,
    );
  }

  static int _pickCoord(Random rng, {int min = -8, int max = 8}) {
    var v = min + rng.nextInt(max - min + 1);
    if (v == 0 && rng.nextBool()) v = rng.nextBool() ? 1 : -1;
    return v;
  }

  static (int, int) _twoDistinct(Random rng, {int min = -10, int max = 10}) {
    final a = min + rng.nextInt(max - min + 1);
    var b = min + rng.nextInt(max - min + 1);
    if (b == a) b = a + (a < max ? 1 + rng.nextInt(3) : -1 - rng.nextInt(3));
    return (a, b);
  }

  static List<MathProblem> _seedProblems(String id) {
    return switch (id) {
      'H-GEO-22' => [
        _fill(
          q: '수직선상에서 점 A의 좌표가 −5이고 점 B의 좌표가 3일 때, 선분 AB의 길이는?',
          a: '8',
          expl: _expl(
            formula: 'AB = |b − a|',
            steps: ['두 좌표를 적어', '차를 구하고 절댓값을 붙여', '칸 수로 검산해'],
            follow: _fs22,
            solution:
                '① A=−5, B=3 을 적어.\n'
                '② |3 − (−5)| = |3+5| = 8.\n'
                '③ 원점을 건너므로 |−5|+|3|=8과 같아.',
            tips: ['빼기 앞 음수는 괄호를 쳐.', '답이 음수이면 절댓값을 빠뜨린 것이야.'],
            note: 'A와 B를 바꿔도 거리는 같아.',
          ),
          extras: _nl(-5, 3, t: 't0'),
          hint: '거리 = |좌표 차이|',
        ),
        _fill(
          q: '수직선 위 점 A의 좌표가 4이고 AB=6 이다. 점 B가 A의 오른쪽에 있을 때 B의 좌표는?',
          a: '10',
          expl: _expl(
            formula: '오른쪽이면 B = A+거리, 왼쪽이면 B = A−거리',
            steps: ['출발 좌표를 적어', '방향을 보고 ±거리를 해', '|B−A|로 검산해'],
            follow: _fs22,
            solution:
                '① 출발 A=4.\n'
                '② 오른쪽으로 6칸 → B=4+6=10.\n'
                '③ 검산 |10−4|=6.',
            tips: ['거리가 주어지고 방향이 있으면 좌표를 거꾸로 찾아.'],
          ),
          extras: _nl(4, null, t: 't1', dir: 'R'),
        ),
      ],
      'H-GEO-23' => [
        _fill(
          q: '두 점 A(2, −1), B(2, 6) 사이의 거리는?',
          a: '7',
          expl: _expl(
            formula: '같은 x → d = |y₂−y₁|',
            steps: [
              '어느 축이 변하는지 봐',
              '변하지 않은 축은 버리고 |차|를 구해',
              '일반 공식으로 검산해',
            ],
            follow: _fs23,
            solution:
                '① x좌표가 같아 수직선 위의 두 점이야.\n'
                '② 세로만 |6−(−1)|=7.\n'
                '③ √(0²+7²)=7로도 같아.',
            tips: ['가로 3·세로 4를 더하면 7이지만, 곧은 거리는 5야.'],
          ),
          extras: _coord(
            type: 'distance',
            hi: 'AB',
            caption: '수직',
            coords: ['2', '-1', '2', '6', '', '', '', ''],
            t: 't1',
          ),
        ),
        _fill(
          q: '점 A(3, 4)와 같은 높이에서 오른쪽으로 거리 5인 점 B의 x좌표는?',
          a: '8',
          expl: _expl(
            formula: '같은 y이면 x만 움직여. 오른쪽 +거리',
            steps: ['고정된 축을 확인해', '움직이는 축에 ±거리를 해', '거리로 검산해'],
            follow: _fs23,
            solution:
                '① y=4가 그대로야.\n'
                '② x=3에서 오른쪽으로 5 → 8.\n'
                '③ 검산 |8−3|=5, y는 그대로 4.',
          ),
          extras: _coord(
            type: 'distance',
            hi: 'A',
            caption: '수평 역산',
            coords: ['3', '4', '', '', '', '', '', ''],
            t: 't3',
          ),
        ),
      ],
      'H-GEO-24' => [
        _fill(
          q: '두 점 A(−1, 0), B(3, k) 사이의 거리가 5일 때 k>0인 k의 값은?',
          a: '3',
          expl: _expl(
            formula: '√(Δx²+Δy²)=k  →  Δx²+Δy²=k²',
            steps: ['Δx, Δy를 적어', '양변을 제곱해', '± 해 중 k>0만 골라'],
            follow: _fs24,
            solution:
                '① 가로 3−(−1)=4, 세로 k−0=k.\n'
                '② 4²+k²=5² → k²=9 → k=±3.\n'
                '③ k>0 이므로 k=3.',
            tips: ['6+k=10처럼 일차로 풀면 안 돼.', '조건이 없으면 ± 둘 다 답이야.'],
          ),
          extras: _coord(
            type: 'locus_v',
            hi: 'A',
            caption: 'B는 직선 x=3 위',
            coords: ['3', '-1', '0'],
            t: 't0',
          ),
        ),
      ],
      'H-GEO-25' => [
        _fill(
          q: 'x축 위의 점 P가 A(−4, 2), B(2, −4)에서 같은 거리에 있다. P의 x좌표는?',
          a: '0',
          expl: _expl(
            formula: 'P(a, 0), PA²=PB²',
            steps: ['P(a, 0)으로 둬', '제곱을 같게 두고 전개해', 'a²을 지우고 일차식을 풀어'],
            follow: _fs25,
            solution:
                '① PA²=(a+4)²+4, PB²=(a−2)²+16.\n'
                '② (a+4)²+4=(a−2)²+16.\n'
                '③ a²+8a+16+4=a²−4a+4+16 → 12a=0 → a=0.',
            tips: ['중점을 바로 P로 쓰지 않아. 중점은 축 위가 아닐 수 있어.'],
          ),
          extras: _coord(
            type: 'distance',
            hi: 'AB',
            caption: 'x축 등거리',
            coords: ['-4', '2', '2', '-4', '', '', '', ''],
            t: 't0',
          ),
        ),
      ],
      'H-GEO-26' => [
        _fill(
          q: '점 B(5, 3)을 x축에 대칭한 점 B′의 y좌표는?',
          a: '-3',
          expl: _expl(
            formula: 'x축 대칭 (x, y) → (x, −y)',
            steps: ['x는 그대로 둬', 'y의 부호만 바꿔', '축까지 거리가 같은지 확인해'],
            follow: _fs26,
            solution:
                '① x=5 유지.\n'
                '② y=3 → −3.\n'
                '③ B′(5, −3). 축까지 거리가 둘 다 3이야.',
            tips: ['²가 없는 합의 최소는 거울, 제곱합의 최소는 평균이야.'],
          ),
          extras: _coord(
            type: 'reflect',
            hi: 'B',
            caption: 'x축 대칭',
            coords: ['5', '3', '', '', '', '', '', ''],
            t: 't2',
          ),
        ),
      ],
      'H-GEO-29' => [
        _fill(
          q:
              '두 점 A(2, k)와 B(8, 10)을 1:2로 내분하는 점 P의 y좌표가 8일 때 '
              '정수 k는?',
          a: '7',
          expl:
              '내분 1:2 → P_y = (2·k + 1·10)/(1+2) = 8\n'
              '2k + 10 = 24 → k = 7\n'
              '검증: A(2,7), B(8,10) → P(4, 8)',
          extras: _coord(
            type: 'internal',
            hi: 'P',
            caption: '',
            coords: ['2', 'k', '8', '10', '1', '2', '4', '8'],
          ),
        ),
      ],
      'H-GEO-30' => [
        _fill(
          q: '두 점 A(0, 0), B(6, 3)을 2:1로 외분하는 점 P의 x좌표는?',
          a: '12',
          expl: _expl(
            formula: '외분 P = (−n A + m B)/(m−n)',
            steps: ['m≠n인지 확인해', 'x 공식에 넣어', '선분 밖인지 봐'],
            follow: _fs30,
            solution:
                '① (−1·0+2·6)/(2−1)=12.\n'
                '② P는 B보다 오른쪽이야.',
          ),
          extras: _coord(
            type: 'external',
            hi: 'P',
            caption: '2:1 외분',
            coords: ['0', '0', '6', '3', '2', '1', '12', '6'],
          ),
        ),
        _fill(
          q: 'A(2, 0)와 B(x, 0)를 3:1로 외분하는 점의 x좌표가 8일 때 x는?',
          a: '6',
          expl: _expl(
            formula: 'P_x = (−n x₁ + m x₂)/(m−n)',
            steps: ['x 공식에 미지 B를 넣어', '분모 2를 곱해', '검산해'],
            follow: _fs30,
            solution: '① (−1·2+3·x)/2=8 → −2+3x=16 → x=6.',
          ),
        ),
      ],
      'H-GEO-31' => [
        _fill(
          q:
              '두 점 A(2, k)와 B(8, 4)를 3:1로 외분하는 점 P의 y좌표가 2일 때 '
              '정수 k는?',
          a: '8',
          expl:
              '외분 3:1 → P_y = (-1·k + 3·4)/(3-1) = (12-k)/2 = 2\n'
              '12 - k = 4 → k = 8',
          extras: _coord(
            type: 'external',
            hi: 'P',
            caption: '',
            coords: ['2', 'k', '8', '4', '3', '1', '11', '2'],
          ),
        ),
      ],
      'H-GEO-66' => [
        _fill(
          q:
              '수직선 위 서로 다른 두 점 A(2), B(8)를 '
              '1:2 으로 내분하는 점 P의 위치를 골라.\n'
              '(수직선에서 P를 터치해. AP:PB = 1:2)',
          a: '4',
          expl: _expl(
            formula: 'P = (n·A + m·B)/(m+n)',
            steps: ['맞은편 비를 곱해', '분모 3으로 나눠', '칸 비로 검산해'],
            follow: _fs66,
            solution:
                '① A에 2, B에 1. (2·2+1·8)/3=4.\n'
                '② AP=2, PB=4 → 1:2.',
          ),
          extras: _nlDiv(a: 2, b: 8, m: 1, n: 2, p: 4, t: 't0'),
        ),
        _fill(
          q: '수직선 위 A(2), B(8), 내분점 P(4)일 때 AP:PB에서 앞의 수는?',
          a: '1',
          expl: _expl(
            formula: 'AP:PB = |P−A|:|B−P|',
            steps: ['칸을 세', '약분해', '앞의 수를 적어'],
            follow: _fs66,
            solution:
                '① AP=2, PB=4.\n'
                '② 2:4=1:2. 앞의 수는 1.',
          ),
          extras: _nl(2, 8, t: 't1', role: GeometryDiagramRole.essential),
        ),
      ],
      'H-GEO-33' => [
        _fill(
          q: '두 점 A(a, 2)와 B(6, b)의 중점이 M(4, 5)일 때 a+b의 값은?',
          a: '10',
          expl: '(a+6)/2 = 4 → a = 2. (2+b)/2 = 5 → b = 8. a+b = 10.',
          extras: _coord(
            type: 'midpoint',
            hi: 'M',
            caption: '중점',
            coords: ['a', '2', '6', 'b', '', '', '4', '5'],
            t: 't1',
          ),
        ),
      ],
      'H-GEO-34' => [
        _fill(
          q: '△ABC의 꼭짓점이 A(0, 0), B(9, 0), C(0, 6)일 때 무게중심 G의 x좌표는?',
          a: '3',
          expl: _expl(
            formula: 'G = ((x₁+x₂+x₃)/3, (y₁+y₂+y₃)/3)',
            steps: ['세 x를 더해', '3으로 나눠', '중점(÷2)과 구분해'],
            follow: _fs34,
            solution:
                '① (0+9+0)/3=3.\n'
                '② y는 (0+0+6)/3=2, G(3, 2).',
          ),
          extras: _coord(
            type: 'centroid',
            hi: 'G',
            caption: 'G(3, 2)',
            coords: ['0', '0', '9', '0', '0', '6', '3', '2'],
          ),
        ),
      ],
      'H-GEO-40' => [
        _mc(
          stem: '원 (x-2)²+(y+3)²=16 의 중심 좌표는?',
          correct: '(2, -3)',
          distractors: const ['(2, 3)', '(-2, -3)', '(-2, 3)'],
          expl:
              '표준형 (x-a)²+(y-b)²=r² → 중심 (a,b).\n'
              '(x-2)²+(y-(-3))²=16 → 중심 (2, -3).',
          extras: _circ(
            type: 'standard',
            caption: '표준형 → 중심',
            cx: 2,
            cy: -3,
            r: 4,
          ),
        ),
      ],
      'H-GEO-41' => [
        _mc(
          stem: '중심 (1, -2), 반지름 5인 원의 방정식은?',
          correct: '(x-1)²+(y+2)²=25',
          distractors: const [
            '(x+1)²+(y-2)²=25',
            '(x-1)²+(y-2)²=25',
            '(x-1)²+(y+2)²=5',
          ],
          expl:
              '(x-a)²+(y-b)²=r², a=1, b=-2, r=5\n'
              '→ (x-1)²+(y+2)²=25.',
          extras: _circ(
            type: 'reverse',
            caption: '중심·r → 방정식',
            cx: 1,
            cy: -2,
            r: 5,
          ),
        ),
        _mc(
          stem: '중심 (3, 4)이고 원점을 지나는 원의 방정식은?',
          correct: '(x-3)²+(y-4)²=25',
          distractors: const [
            '(x-3)²+(y-4)²=7',
            '(x+3)²+(y+4)²=25',
            '(x-3)²+(y-4)²=5',
          ],
          expl: '원점 통과 → r² = 3²+4² = 25.',
          extras: _circ(
            type: 'origin',
            caption: '원점 통과 · r²=a²+b²',
            cx: 3,
            cy: 4,
            r: 5,
          ),
        ),
        _mc(
          stem: '중심 (4, 0)이고 x축 위의 점 (1, 0)을 지나는 원의 방정식은?',
          correct: '(x-4)²+y²=9',
          distractors: const ['(x-4)²+y²=1', '(x-4)²+y²=16', 'x²+(y-4)²=9'],
          expl: 'r = |4−1| = 3 → (x-4)²+y²=9.',
          extras: _circ(type: 'axis_x', caption: 'x축 점 통과', cx: 4, cy: 0, r: 3),
        ),
      ],
      'H-GEO-42' => [
        _mc(
          stem: 'x²+y²-4x+6y-3=0 을 표준형으로 고친 뒤 중심은?',
          correct: '(2, -3)',
          distractors: const ['(-2, 3)', '(4, -6)', '(2, 3)'],
          expl: '(x-2)²+(y+3)²=4+9+3=16 → 중심 (2, -3), r=4.',
          extras: _circ(
            type: 'expanded',
            caption: '전개형 → 중심',
            cx: 2,
            cy: -3,
            r: 4,
          ),
        ),
        _mc(
          stem: '원 x²+y²-6x-8y=0 이 원점을 지남을 이용하여 반지름을 구하면?',
          correct: '5',
          distractors: const ['6', '8', '10'],
          expl: '원점 대입 성립. 완전제곱: (x-3)²+(y-4)²=9+16=25 → r=5.',
          extras: _circ(
            type: 'origin',
            caption: '전개형 · 원점',
            cx: 3,
            cy: 4,
            r: 5,
          ),
        ),
      ],
      'H-GEO-43' => [
        _mc(
          stem: 'x²+y²-6x+4y+k=0 이 원이 되기 위한 k의 조건은?',
          correct: 'k < 13',
          distractors: const ['k > 13', 'k = 13', 'k ≤ 13'],
          expl: '(x-3)²+(y+2)²=13-k. 원이 되려면 r²>0 → 13-k>0 → k<13.',
          extras: _circ(
            type: 'condition',
            caption: 'k 조건 · 원 판별',
            cx: 3,
            cy: -2,
            r: 3,
          ),
        ),
      ],
      _ => const [],
    };
  }

  // ── H-GEO-22 수직선 거리 ────────────────────────────────
  static MathProblem? _d22Compute(Random rng, int i) {
    final (a, b) = _twoDistinct(rng, min: -12, max: 12);
    final d = (b - a).abs();
    if (d == 0 || d > 20) return null;
    if (_bannedLv1Pair(a, b)) return null;
    final styles = [
      '수직선상에서 점 A의 좌표가 $a이고 점 B의 좌표가 $b일 때, 선분 AB의 길이는?',
      '수직선에서 좌표 $a인 점 A와 좌표 $b인 점 B 사이의 거리 AB는?',
      '수직선 위에 점 A, B가 있다. A의 좌표는 $a, B의 좌표는 $b일 때, 두 점 A, B 사이의 거리는?',
    ];
    return _fill(
      q: styles[i % styles.length],
      a: '$d',
      expl: _expl(
        formula: 'AB = |b − a|',
        steps: ['두 좌표를 적어', '차를 구하고 절댓값을 붙여', '칸 수로 검산해'],
        follow: _fs22,
        solution:
            '① A=$a, B=$b 를 적어.\n'
            '② |$b − ($a)| = $d.\n'
            '③ 거리는 항상 0 이상이므로 답은 $d 이야.',
        tips: ['빼기 앞 음수는 괄호를 쳐.', '답이 음수이면 절댓값을 빠뜨린 것이야.'],
        note: 'A와 B를 바꿔도 거리는 같아.',
      ),
      extras: _nl(a, b, t: 't0'),
      hint: '거리 = |좌표 차이|',
    );
  }

  static MathProblem? _d22Find(Random rng, int i) {
    final a = _pickCoord(rng, min: -8, max: 8);
    final d = 2 + rng.nextInt(8);
    final right = rng.nextBool();
    final b = right ? a + d : a - d;
    if (b.abs() > 14) return null;
    if (_bannedLv1Pair(a, b)) return null;
    return _fill(
      q:
          '수직선 위 점 A의 좌표가 $a이고 AB=$d 이다. '
          '점 B가 A의 ${right ? '오른쪽' : '왼쪽'}에 있을 때 B의 좌표는?',
      a: '$b',
      expl: _expl(
        formula: '오른쪽이면 B = A+거리, 왼쪽이면 B = A−거리',
        steps: ['출발 좌표를 적어', '방향을 보고 ±거리를 해', '|B−A|로 검산해'],
        follow: _fs22,
        solution:
            '① 출발 A=$a.\n'
            '② ${right ? '오른쪽' : '왼쪽'}으로 $d 칸 → B=$a${right ? '+' : '−'}$d=$b.\n'
            '③ 검산 |$b−($a)|=$d.',
        tips: ['거리가 주어지고 방향이 있으면 좌표를 거꾸로 찾아.'],
      ),
      extras: _nl(a, null, t: 't1', dir: right ? 'R' : 'L'),
    );
  }

  static MathProblem? _d22Mc(Random rng, int i) {
    final (a, b) = _twoDistinct(rng, min: -10, max: 10);
    final d = (b - a).abs();
    if (d == 0) return null;
    if (_bannedLv1Pair(a, b)) return null;
    return _mc(
      stem: '수직선 위 A($a), B($b) 사이 거리는?',
      correct: '$d',
      distractors: _uniqueDistractors('$d', [
        '${d + 1}',
        '${d + 2}',
        '${a.abs() + b.abs()}',
        '${b - a}',
        '${-d}',
      ]),
      expl: _expl(
        formula: 'AB = |b − a|',
        steps: ['두 좌표를 적어', '절댓값을 계산해', '보기에서 같은 수를 골라'],
        follow: _fs22,
        solution:
            '① A=$a, B=$b.\n'
            '② |$b − ($a)| = $d.',
        tips: ['부호가 붙은 ${b - a} 는 변위이지 거리가 아니야.'],
      ),
      extras: _nl(a, b, t: 't2'),
      rng: rng,
    );
  }

  static MathProblem? _d22Interpret(Random rng, int i) {
    final (a, b) = _twoDistinct(rng, min: -6, max: 8);
    if (_bannedLv1Pair(a, b)) return null;
    final d = (b - a).abs();
    return _mc(
      stem: '수직선 위 두 점 A($a), B($b)에 대한 설명으로 옳은 것은?',
      correct: '거리 AB는 $d 이다',
      distractors: _uniqueDistractors('거리 AB는 $d 이다', [
        '거리 AB는 ${-d} 이다',
        '변위 AB는 $d 이다',
        'A에서 B로 가는 방향과 거리는 항상 같다',
        '좌표가 음수이면 거리를 구할 수 없다',
      ]),
      expl: _expl(
        formula: '거리 = |b−a|  (항상 0 이상)\n변위 = b−a  (방향 포함)',
        steps: ['거리를 절댓값으로 구해', '부호가 붙은 차는 변위임을 구분해', '옳은 설명을 골라'],
        follow: _fs22,
        solution:
            '① |$b − ($a)| = $d.\n'
            '② b−a=${b - a} 는 방향이 있는 차이야.\n'
            '③ 거리 AB는 $d 이다 가 옳아.',
      ),
      extras: _nl(a, b, t: 't3'),
      rng: rng,
    );
  }

  // ── H-GEO-23 좌표평면 거리 ─────────────────────────────
  static MathProblem? _d23Compute(Random rng, int i) {
    final t = triples[rng.nextInt(triples.length)];
    final sx = rng.nextBool() ? 1 : -1;
    final sy = rng.nextBool() ? 1 : -1;
    final ax = _pickCoord(rng, min: -4, max: 4);
    final ay = _pickCoord(rng, min: -4, max: 4);
    final bx = ax + sx * t.$1;
    final by = ay + sy * t.$2;
    if (bx.abs() > 16 || by.abs() > 16) return null;
    final d = t.$3;
    return _fill(
      q: '좌표평면 위 두 점 A(${ax}, ${ay}), B(${bx}, ${by}) 사이의 거리는?',
      a: '$d',
      expl: _expl(
        formula: 'd = √(Δx²+Δy²)',
        steps: ['Δx, Δy를 구해', '제곱해 더해', '제곱근을 구해'],
        follow: _fs23,
        solution:
            '① Δx=${bx}-${ax}=${sx * t.$1}, Δy=${by}-${ay}=${sy * t.$2}.\n'
            '② ${t.$1}²+${t.$2}²=${t.$1 * t.$1 + t.$2 * t.$2}.\n'
            '③ √${t.$1 * t.$1 + t.$2 * t.$2}=$d.',
        tips: ['가로·세로를 더하면 격자길이야. 곧은 거리는 빗변이야.'],
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: '곧은 거리',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't0',
      ),
      hint: '피타고라스 · 3-4-5 등',
    );
  }

  static MathProblem? _d23Axis(Random rng, int i) {
    final a = _pickCoord(rng, min: -8, max: 8);
    final b = _pickCoord(rng, min: -8, max: 8);
    if (a == b) return null;
    final horiz = rng.nextBool();
    late final int ax, ay, bx, by, d;
    if (horiz) {
      ax = a;
      ay = b;
      bx = a + (rng.nextBool() ? 1 : -1) * (2 + rng.nextInt(7));
      by = b;
      d = (bx - ax).abs();
    } else {
      ax = a;
      ay = b;
      bx = a;
      by = b + (rng.nextBool() ? 1 : -1) * (2 + rng.nextInt(7));
      d = (by - ay).abs();
    }
    return _fill(
      q: '두 점 A(${ax}, ${ay}), B(${bx}, ${by}) 사이의 거리는?',
      a: '$d',
      expl: _expl(
        formula: horiz ? '같은 y → d = |x₂−x₁|' : '같은 x → d = |y₂−y₁|',
        steps: ['어느 축이 변하는지 봐', '변하지 않은 축은 버리고 |차|를 구해', '일반 공식으로 검산해'],
        follow: _fs23,
        solution: horiz
            ? '① y좌표가 같아 수평이야.\n② |${bx}−(${ax})|=$d.\n③ √($d²+0²)=$d.'
            : '① x좌표가 같아 수직이야.\n② |${by}−(${ay})|=$d.\n③ √(0²+$d²)=$d.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: horiz ? '수평' : '수직',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d23Mc(Random rng, int i) {
    final nice = [
      ((0, 0), (1, 1), '√2'),
      ((0, 0), (2, 1), '√5'),
      ((0, 0), (2, 3), '√13'),
      ((1, 2), (3, 5), '√13'),
      ((0, 0), (1, 2), '√5'),
      ((-1, 0), (1, 2), '2√2'),
      ((0, 0), (3, 1), '√10'),
      ((0, 0), (1, 3), '√10'),
      ((2, 3), (5, 7), '5'),
      ((-2, 1), (1, 5), '5'),
      ((0, 0), (2, 2), '2√2'),
      ((-3, 0), (0, 4), '5'),
      ((1, 1), (4, 5), '5'),
      ((0, 0), (4, 2), '2√5'),
    ];
    final item = nice[rng.nextInt(nice.length)];
    final a = item.$1;
    final b = item.$2;
    final ans = item.$3;
    return _mc(
      stem: '두 점 A${_pt(a.$1, a.$2)}, B${_pt(b.$1, b.$2)} 사이의 거리는?',
      correct: ans,
      distractors: _uniqueDistractors(ans, [
        '√3',
        '√10',
        '3',
        '2√3',
        '√17',
        '√5',
        '2√2',
      ]),
      expl: _expl(
        formula: 'd = √(Δx²+Δy²)',
        steps: ['Δx, Δy를 구해', '제곱합의 제곱근을 구해', '보기에서 같은 식을 골라'],
        follow: _fs23,
        solution:
            '① Δx=${b.$1 - a.$1}, Δy=${b.$2 - a.$2}.\n'
            '② d = √(Δx²+Δy²) = $ans.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: '곧은 거리',
        coords: ['${a.$1}', '${a.$2}', '${b.$1}', '${b.$2}', '', '', '', ''],
        t: 't2',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d23Reverse(Random rng, int i) {
    final ax = _pickCoord(rng, min: -6, max: 4);
    final ay = _pickCoord(rng, min: -6, max: 6);
    final d = 2 + rng.nextInt(7);
    final horiz = rng.nextBool();
    final positive = rng.nextBool();
    late final int bx, by, ask;
    late final String q;
    if (horiz) {
      bx = ax + (positive ? d : -d);
      by = ay;
      if (bx.abs() > 14) return null;
      ask = bx;
      q =
          '점 A(${ax}, ${ay})와 같은 높이에서 '
          '${positive ? '오른쪽' : '왼쪽'}으로 거리 $d인 점 B의 x좌표는?';
    } else {
      bx = ax;
      by = ay + (positive ? d : -d);
      if (by.abs() > 14) return null;
      ask = by;
      q =
          '점 A(${ax}, ${ay})와 같은 x좌표에서 '
          '${positive ? '위쪽' : '아래쪽'}으로 거리 $d인 점 B의 y좌표는?';
    }
    return _fill(
      q: q,
      a: '$ask',
      expl: _expl(
        formula: horiz
            ? '같은 y이면 x만 움직여. 오른쪽 +, 왼쪽 −'
            : '같은 x이면 y만 움직여. 위쪽 +, 아래쪽 −',
        steps: ['고정된 축을 확인해', '움직이는 축에 ±거리를 해', '거리로 검산해'],
        follow: _fs23,
        solution: horiz
            ? '① y=${ay}가 그대로야.\n'
                  '② x=$ax에서 ${positive ? '오른쪽' : '왼쪽'}으로 $d → $ask.\n'
                  '③ 검산 |$ask−($ax)|=$d.'
            : '① x=${ax}가 그대로야.\n'
                  '② y=$ay에서 ${positive ? '위쪽' : '아래쪽'}으로 $d → $ask.\n'
                  '③ 검산 |$ask−($ay)|=$d.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'A',
        caption: horiz ? '수평 역산' : '수직 역산',
        coords: ['$ax', '$ay', '', '', '', '', '', ''],
        t: 't3',
      ),
    );
  }

  // ── H-GEO-24 거리·미지 좌표 (이차) ─────────────────────
  static MathProblem? _d24UnknownY(Random rng, int i) {
    final t = triples[rng.nextInt(4)];
    final ax = _pickCoord(rng, min: -4, max: 4);
    final ay = _pickCoord(rng, min: -3, max: 3);
    final bx = ax + t.$1;
    final plus = ay + t.$2;
    final minus = ay - t.$2;
    final positives = [plus, minus].where((v) => v > 0).toList();
    if (positives.length != 1) return null;
    final k = positives.first;
    return _fill(
      q:
          '두 점 A(${ax}, ${ay}), B(${bx}, k) 사이의 거리가 ${t.$3}일 때 '
          'k>0인 k의 값은?',
      a: '$k',
      expl: _expl(
        formula: '√(Δx²+Δy²)=d  →  Δx²+Δy²=d²',
        steps: ['Δx, Δy를 적어', '양변을 제곱해', '± 해 중 k>0만 골라'],
        follow: _fs24,
        solution:
            '① 가로 ${bx}−(${ax})=${t.$1}, 세로 k−(${ay}).\n'
            '② ${t.$1}²+(k−(${ay}))²=${t.$3}².\n'
            '③ (k−(${ay}))²=${t.$2 * t.$2} → k=${ay}+(±${t.$2}) → $plus 또는 $minus.\n'
            '④ k>0 이므로 k=$k.',
        tips: ['거리 조건을 일차식 6+k=10 으로 바꾸면 안 돼.'],
      ),
      extras: _coord(
        type: 'locus_v',
        hi: 'A',
        caption: 'B는 직선 x=$bx 위',
        coords: ['$bx', '$ax', '$ay'],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d24UnknownX(Random rng, int i) {
    final t = triples[rng.nextInt(3)];
    final ay = _pickCoord(rng, min: -3, max: 4);
    final by = ay + t.$2;
    final ax = _pickCoord(rng, min: -3, max: 3);
    final x = ax + t.$1;
    return _fill(
      q:
          'A(${ax}, ${ay}), B(x, ${by}) 이고 AB=${t.$3} 이다. '
          'x>${ax}일 때 x의 값은?',
      a: '$x',
      expl: _expl(
        formula: 'Δx²+Δy²=d²',
        steps: ['주어진 좌표를 대입해', '양변을 제곱해', 'x>${ax}인 해를 골라'],
        follow: _fs24,
        solution:
            '① (x−(${ax}))²+(${t.$2})²=${t.$3 * t.$3}.\n'
            '② (x−(${ax}))²=${t.$1 * t.$1} → x−(${ax})=±${t.$1}.\n'
            '③ x>${ax} 이므로 x=${ax + t.$1}.',
      ),
      extras: _coord(
        type: 'locus_h',
        hi: 'A',
        caption: 'B는 직선 y=$by 위',
        coords: ['$by', '$ax', '$ay'],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d24Both(Random rng, int i) {
    final t = triples[rng.nextInt(4)];
    final ax = rng.nextBool() ? 0 : _pickCoord(rng, min: -3, max: 3);
    final ay = rng.nextBool() ? 0 : _pickCoord(rng, min: -3, max: 3);
    final x = ax + t.$1;
    final plus = ay + t.$2;
    final minus = ay - t.$2;
    final sum = plus + minus;
    return _fill(
      q:
          '점 A($ax, $ay)에서 거리가 ${t.$3}이고 x좌표가 $x인 점의 '
          '가능한 y좌표의 합은?',
      a: '$sum',
      expl: _expl(
        formula: '조건이 없으면 ± 해를 모두 남긴다',
        steps: ['거리 방정식을 세워', 'y=y₁±Δy 를 구해', '합을 구해'],
        follow: _fs24,
        solution:
            '① ($x−($ax))² + (y−($ay))² = ${t.$3}².\n'
            '② y=$plus 또는 y=$minus.\n'
            '③ 합 = $plus + ($minus) = $sum.',
        tips: ['“위쪽”이 있으면 +만 골라. 이 문제는 합을 물었어.'],
      ),
      extras: _coord(
        type: 'locus_v',
        hi: 'A',
        caption: 'x=$x 위 · ±y 합',
        coords: ['$x', '$ax', '$ay'],
        t: 't2',
      ),
    );
  }

  static MathProblem? _d24ChooseEq(Random rng, int i) {
    final t = triples[rng.nextInt(4)];
    final ax = _pickCoord(rng, min: -3, max: 3);
    final ay = _pickCoord(rng, min: -2, max: 4);
    final bx = ax + t.$1;
    String kMinus(int y) => y >= 0 ? '(k-$y)' : '(k+${-y})';
    final corr = '${kMinus(ay)}² = ${t.$2 * t.$2}';
    return _mc(
      stem: 'A($ax, $ay)와 B($bx, k)의 거리가 ${t.$3}일 때 k가 만족하는 식은?',
      correct: corr,
      distractors: _uniqueDistractors(corr, [
        '${kMinus(ay)}² = ${t.$3 * t.$3}',
        '${kMinus(ay)} = ${t.$3}',
        '${kMinus(ax)}² = ${t.$2 * t.$2}',
        '${kMinus(ay)} = ${t.$2}',
      ]),
      expl: _expl(
        formula: 'Δx²+(k−y₁)²=d²',
        steps: ['Δx를 읽어', '제곱 방정식을 세워', '보기와 비교해'],
        follow: _fs24,
        solution:
            '① Δx=${t.$1}, Δy=k−($ay).\n'
            '② ${t.$1}²+${kMinus(ay)}²=${t.$3}².\n'
            '③ $corr.',
      ),
      extras: _coord(
        type: 'locus_v',
        hi: 'A',
        caption: 'B는 직선 x=$bx 위',
        coords: ['$bx', '$ax', '$ay'],
        t: 't3',
      ),
      rng: rng,
    );
  }

  // ── H-GEO-25 축 위 등거리 점 ──────────────────────────
  static MathProblem? _d25XAxis(Random rng, int i) {
    // P(t, 0) with PA=PB → perpendicular bisector ∩ x-axis
    final ax = _pickCoord(rng, min: -6, max: 2);
    final ay = 2 + rng.nextInt(5);
    final bx = ax + 2 + 2 * rng.nextInt(4); // even gap → integer mid
    final by = -(2 + rng.nextInt(4));
    if (ay == by) return null;
    // |P-A|² = |P-B|²
    // (t-ax)²+ay² = (t-bx)²+by²
    // t²-2ax t +ax² +ay² = t²-2bx t +bx² +by²
    // -2ax t + 2bx t = bx² - ax² + by² - ay²
    // 2(bx-ax)t = (bx-ax)(bx+ax) + (by-ay)(by+ay)
    final dx = bx - ax;
    if (dx == 0) return null;
    final num = dx * (bx + ax) + (by - ay) * (by + ay);
    if (num % (2 * dx) != 0) return null;
    final t = num ~/ (2 * dx);
    if (t.abs() > 16) return null;
    return _fill(
      q:
          'x축 위의 점 P가 A(${ax}, ${ay}), B(${bx}, ${by})에서 '
          '같은 거리에 있다. P의 x좌표는?',
      a: '$t',
      expl: _expl(
        formula: 'P(a, 0), PA²=PB²',
        steps: ['P(a, 0)으로 둬', '제곱을 같게 두고 전개해', 'a²을 지우고 일차식을 풀어'],
        follow: _fs25,
        solution:
            '① PA²=(x−(${ax}))²+${ay}², PB²=(x−(${bx}))²+${by}².\n'
            '② 전개하면 x²이 서로 빠져.\n'
            '③ 정리하면 x=$t.\n'
            '④ 심화: 이 점은 AB의 수직이등분선과 x축의 교점이야.',
        tips: ['중점을 바로 P로 쓰지 않아.'],
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: 'x축 등거리',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d25YAxis(Random rng, int i) {
    final ay = _pickCoord(rng, min: -6, max: 2);
    final ax = 2 + rng.nextInt(5);
    final by = ay + 2 + 2 * rng.nextInt(4);
    final bx = -(2 + rng.nextInt(4));
    final dy = by - ay;
    if (dy == 0) return null;
    final num = dy * (by + ay) + (bx - ax) * (bx + ax);
    if (num % (2 * dy) != 0) return null;
    final t = num ~/ (2 * dy);
    if (t.abs() > 16) return null;
    return _fill(
      q:
          'y축 위의 점 P가 A(${ax}, ${ay}), B(${bx}, ${by})에서 '
          '같은 거리에 있다. P의 y좌표는?',
      a: '$t',
      expl: _expl(
        formula: 'P(0, b), PA²=PB²',
        steps: ['P(0, b)으로 둬', '제곱을 같게 두고 전개해', 'b²을 지우고 일차식을 풀어'],
        follow: _fs25,
        solution:
            '① P(0, y), PA=PB.\n'
            '② 전개·정리하면 y=$t.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: 'y축 등거리',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d25Choose(Random rng, int i) {
    final ax = _pickCoord(rng, min: -6, max: 2);
    final ay = 1 + rng.nextInt(5);
    final bx = ax + 2 + 2 * rng.nextInt(4);
    final by = rng.nextBool() ? (1 + rng.nextInt(4)) : -(1 + rng.nextInt(4));
    final yAxis = rng.nextBool();
    return _mc(
      stem: yAxis
          ? 'y축 위 점 P가 A($ax, $ay), B($bx, $by)에서 등거리일 때 P로 알맞은 것은?'
          : 'x축 위 점 P가 A($ax, $ay), B($bx, $by)에서 등거리일 때 P로 알맞은 것은?',
      correct: yAxis ? 'AB의 수직이등분선과 y축의 교점' : 'AB의 수직이등분선과 x축의 교점',
      distractors: _uniqueDistractors(
        yAxis ? 'AB의 수직이등분선과 y축의 교점' : 'AB의 수직이등분선과 x축의 교점',
        [
          'A와 B의 중점',
          '원점',
          yAxis ? 'A를 y축에 내린 수선의 발' : 'A를 x축에 내린 수선의 발',
          yAxis ? 'AB의 수직이등분선과 x축의 교점' : 'AB의 수직이등분선과 y축의 교점',
        ],
      ),
      expl: _expl(
        formula: 'PA=PB인 점의 자취 = AB의 수직이등분선',
        steps: ['등거리 조건을 읽어', '자취가 직선임을 떠올려', '축과의 교점만 구하면 돼'],
        follow: _fs25,
        solution:
            '① 축 조건이 없으면 등거리 점은 많아.\n'
            '② 그 자취는 AB의 수직이등분선이야.\n'
            '③ ${yAxis ? 'y' : 'x'}축 위라는 조건과 만나면 한 점이 돼.',
        tips: ['중점은 그 직선 위의 한 점일 뿐, 축 위 답은 따로 구해.'],
      ),
      extras: _coord(
        type: 'perp_bisector',
        hi: 'AB',
        caption: '등거리 자취',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't3',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d25Reverse(Random rng, int i) {
    final ax = _pickCoord(rng, min: -6, max: 2);
    final ay = 2 + rng.nextInt(5);
    final bx = ax + 2 + 2 * rng.nextInt(4);
    final by = rng.nextBool() ? (2 + rng.nextInt(4)) : -(2 + rng.nextInt(4));
    if (ay == by) return null;
    final dx = bx - ax;
    if (dx == 0) return null;
    final num = dx * (bx + ax) + (by - ay) * (by + ay);
    if (num % (2 * dx) != 0) return null;
    final t = num ~/ (2 * dx);
    if (t.abs() > 16) return null;
    final k = by.abs();
    if (k == 0) return null;
    return _fill(
      q:
          'x축 위 점 P($t, 0)이 A(${ax}, ${ay}), B(${bx}, k)에서 '
          '같은 거리에 있다. k>0일 때 k의 값은?',
      a: '$k',
      expl: _expl(
        formula: 'PA²=PB² 에서 모르는 좌표를 거꾸로 구한다',
        steps: ['PA²을 계산해', 'PB²을 k로 둬', 'k>0인 해를 골라'],
        follow: _fs25,
        solution:
            '① PA²=($t−(${ax}))²+${ay}².\n'
            '② PB²=($t−(${bx}))²+k².\n'
            '③ 같게 두면 k²=${k * k} → k=±$k.\n'
            '④ k>0 이므로 k=$k.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'P',
        caption: '등거리 역산',
        coords: ['$ax', '$ay', '', '', '', '', '$t', '0'],
        t: 't2',
      ),
    );
  }

  // ── H-GEO-26 최소 AP+BP (대칭) ────────────────────────
  static MathProblem? _d26FindP(Random rng, int i) {
    // A(ax, ay), B(bx, by) 같은 쪽(둘 다 y>0). 반사 B'(bx, -by)
    // 직선 A B' 과 x축 교점.
    final ax = _pickCoord(rng, min: -6, max: 0);
    final ay = 2 + rng.nextInt(5);
    final bx = ax + 2 + 2 * rng.nextInt(5);
    final by = 2 + rng.nextInt(5);
    // AB': y - ay = m(x-ax), m = (-by-ay)/(bx-ax)
    final den = bx - ax;
    if (den == 0) return null;
    // 0 - ay = m(t-ax) → t = ax - ay * den / ( -by-ay)
    final md = -by - ay;
    if (md == 0) return null;
    final num = -ay * den;
    if (num % md != 0) return null;
    final t = ax + num ~/ md;
    if (t <= ax || t >= bx) {
      // still valid but keep P between projections when possible
    }
    if (t.abs() > 16) return null;
    return _fill(
      q:
          'x축 위의 점 P에 대하여 A(${ax}, ${ay}), B(${bx}, ${by})일 때 '
          'AP+BP가 최소가 되는 P의 x좌표는?',
      a: '$t',
      expl: _expl(
        formula: '같은 쪽 → 한 점을 축에 대칭한 뒤 곧은 선과 축의 교점',
        steps: ['B를 x축 대칭해', '직선 AB′의 기울기를 구해', 'y=0을 넣어 P를 구해'],
        follow: _fs26,
        solution:
            '① B′(${bx}, ${-by}).\n'
            '② 기울기 m=(${-by}−(${ay}))/(${bx}−(${ax}))=$md/$den.\n'
            '③ y−($ay)=($md/$den)(x−($ax)), y=0 → x=$t.',
        tips: ['중점이나 AP²+BP² 방법은 다른 점이야.'],
      ),
      extras: _coord(
        type: 'reflect',
        hi: 'P',
        caption: '반사 · 최소경로',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't0',
      ),
      hint: '한 점을 축에 대칭한 뒤 직선으로 잇는다',
    );
  }

  static MathProblem? _d26MinLen(Random rng, int i) {
    final t = triples[rng.nextInt(4)];
    if (t.$2 < 4) return null;
    final ay = 2 + rng.nextInt(t.$2 - 3);
    final by = t.$2 - ay;
    if (by < 2) return null;
    final ax = rng.nextBool() ? 0 : _pickCoord(rng, min: -4, max: 1);
    final bx = ax + t.$1;
    final len = '${t.$3}';
    return _fill(
      q:
          'A(${ax}, ${ay}), B(${bx}, ${by})와 x축 위 P에 대하여 '
          'AP+BP의 최솟값은?',
      a: len,
      expl: _expl(
        formula: '최솟값 = AB′ 길이',
        steps: ['B′를 구해', 'AB′ 거리를 구해', '제곱근을 정리해'],
        follow: _fs26,
        solution:
            '① B′(${bx}, ${-by}).\n'
            '② AB′ = √[(${bx}−(${ax}))²+(${-by}−(${ay}))²] = $len.',
      ),
      extras: _coord(
        type: 'reflect',
        hi: 'AB',
        caption: '최솟값 = AB′',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d26Reflect(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 1);
    final ay = 2 + rng.nextInt(5);
    final bx = ax + 3 + rng.nextInt(6);
    final by = 2 + rng.nextInt(5);
    return _mc(
      stem:
          'A($ax, $ay), B($bx, $by)가 x축 같은 쪽에 있다. '
          'x축 위 점 P에 대해 AP+BP를 최소로 하는 방법으로 옳은 것은?',
      correct: 'B를 x축에 대칭한 뒤 A와 이은 직선이 x축과 만나는 점',
      distractors: const [
        'A와 B의 중점을 x축에 내린 수선의 발',
        '원점',
        'A와 B를 잇는 직선과 x축의 교점',
      ],
      expl: _expl(
        formula: '같은 쪽 AP+BP 최소 → 대칭 후 곧은 선',
        steps: ['같은 쪽인지 확인해', '한 점을 축에 대칭해', '곧은 선과 축의 교점을 구해'],
        follow: _fs26,
        solution:
            '① 같은 쪽이면 그냥 이은 선은 축을 안 지날 수 있어.\n'
            '② B를 x축에 대칭한 뒤 A와 이어.\n'
            '③ 그 직선이 x축과 만나는 점이 최단 경로의 P야.',
        tips: ['²가 있으면 거울이 아니라 두 x의 평균이야.'],
      ),
      extras: _coord(
        type: 'reflect',
        hi: 'AB',
        caption: '거울 작도',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't3',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d26FindImage(Random rng, int i) {
    final bx = _pickCoord(rng, min: -6, max: 8);
    final by = 2 + rng.nextInt(6);
    final askY = rng.nextBool();
    return _fill(
      q: askY
          ? '점 B(${bx}, ${by})를 x축에 대칭한 점 B′의 y좌표는?'
          : '점 B(${bx}, ${by})를 x축에 대칭한 점 B′의 x좌표는?',
      a: askY ? '${-by}' : '$bx',
      expl: _expl(
        formula: 'x축 대칭 (x, y) → (x, −y)',
        steps: ['x는 그대로 둬', 'y의 부호만 바꿔', '축까지 거리가 같은지 확인해'],
        follow: _fs26,
        solution: askY
            ? '① x=$bx 유지.\n② y=$by → ${-by}.\n③ B′($bx, ${-by}).'
            : '① x축 대칭에서 x는 바뀌지 않아.\n② x=$bx 그대로야.\n③ B′($bx, ${-by}).',
      ),
      extras: _coord(
        type: 'reflect',
        hi: 'B',
        caption: 'x축 대칭',
        coords: ['$bx', '$by', '', '', '', '', '', ''],
        t: 't2',
      ),
    );
  }

  // ── H-GEO-27 최소 AP²+BP² ─────────────────────────────
  static MathProblem? _d27FindP(Random rng, int i) {
    final ax = _pickCoord(rng, min: -6, max: 4);
    final ay = 1 + rng.nextInt(6);
    final bx = ax + 2 + 2 * rng.nextInt(5);
    final by = 1 + rng.nextInt(6);
    if ((ax + bx).isOdd) return null;
    final t = (ax + bx) ~/ 2;
    return _fill(
      q:
          'x축 위의 점 P에 대하여 A(${ax}, ${ay}), B(${bx}, ${by})일 때 '
          'AP²+BP²가 최소가 되는 P의 x좌표는?',
      a: '$t',
      expl: _expl(
        formula: 'P(x,0)일 때 꼭짓점 x=(x₁+x₂)/2',
        steps: ['²가 있는지 확인해', '두 x의 평균을 구해', '축 위 점인지 확인해'],
        follow: _fs27,
        solution:
            '① AP²+BP² 이므로 평균이야.\n'
            '② x=($ax+$bx)/2=$t.\n'
            '③ P($t, 0). 가운데 점의 y는 쓰지 않아.',
        tips: ['대칭(거울)은 AP+BP에 쓰는 방법이야.'],
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: '제곱합 최소',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d27MinValue(Random rng, int i) {
    final ax = rng.nextBool() ? 0 : _pickCoord(rng, min: -4, max: 2);
    final ay = 2 + rng.nextInt(5);
    final bx = ax + 2 + 2 * rng.nextInt(4);
    final by = 2 + rng.nextInt(5);
    if ((ax + bx).isOdd) return null;
    final t = (ax + bx) ~/ 2;
    final val = (t - ax) * (t - ax) + ay * ay + (t - bx) * (t - bx) + by * by;
    return _fill(
      q:
          'A(${ax}, ${ay}), B(${bx}, ${by})와 x축 위 P에 대하여 '
          'AP²+BP²의 최솟값은?',
      a: '$val',
      expl: _expl(
        formula: '최솟값 = 평균 x를 대입한 AP²+BP²',
        steps: ['x=(x₁+x₂)/2 를 구해', 'AP², BP²에 대입해', '더해'],
        follow: _fs27,
        solution:
            '① x=($ax+$bx)/2=$t.\n'
            '② ($t−($ax))²+$ay²+($t−($bx))²+$by²=$val.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: '제곱합 대입',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d27Reverse(Random rng, int i) {
    final ax = _pickCoord(rng, min: -6, max: 2);
    final t = ax + 2 + rng.nextInt(5);
    final k = 2 * t - ax;
    final ay = 1 + rng.nextInt(5);
    final by = 2 + rng.nextInt(5);
    return _fill(
      q:
          'P($t, 0)이 A($ax, $ay), B(k, $by)에 대해 AP²+BP²를 최소로 한다. '
          '정수 k는?',
      a: '$k',
      expl: _expl(
        formula: 'P의 x = 두 x의 평균',
        steps: ['평균 식을 세워', 'k를 구해', '검산해'],
        follow: _fs27,
        solution:
            '① ($ax+k)/2=$t.\n'
            '② $ax+k=${2 * t} → k=$k.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'A',
        caption: '제곱합 역산',
        coords: ['$ax', '$ay', '', '', '', '', '$t', '0'],
        t: 't2',
      ),
    );
  }

  static MathProblem? _d27WhyMid(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 2);
    final ay = 2 + rng.nextInt(4);
    final bx = ax + 2 + 2 * rng.nextInt(4);
    final by = 2 + rng.nextInt(4);
    return _mc(
      stem:
          'A($ax, $ay), B($bx, $by)와 x축 위 P에 대해 '
          'AP²+BP²가 최소가 되는 P의 위치로 옳은 것은?',
      correct: 'A, B 중점의 x좌표를 가진 점 (정사영)',
      distractors: const ['AB와 x축의 교점', 'B를 대칭한 뒤 잇는 교점', '원점'],
      expl: _expl(
        formula: 'AP²+BP² 최소 → 두 x의 평균을 가진 축 위 점',
        steps: ['²가 있는지 봐', '평균인지 대칭인지 골라', '축 위인지 확인해'],
        follow: _fs27,
        solution:
            '① 제곱합이므로 꼭짓점은 두 x의 평균이야.\n'
            '② 대칭한 뒤 잇는 교점은 AP+BP(합)의 방법이야.',
      ),
      extras: _coord(
        type: 'distance',
        hi: 'AB',
        caption: '제곱합 · 정사영',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't3',
      ),
      rng: rng,
    );
  }

  // ── H-GEO-66 수직선 내분 ────────────────────────────────
  static MathProblem? _d66FindP(Random rng, int i) {
    final (m, n) = _ratios[rng.nextInt(_ratios.length)];
    if (m == n) return null;
    final den = m + n;
    final a = -6 + rng.nextInt(11);
    final k = 1 + rng.nextInt(4);
    final b = a + den * k;
    final p = (n * a + m * b) ~/ den;
    if (p == a || p == b) return null;
    return _fill(
      q:
          '수직선 위 서로 다른 두 점 A($a), B($b)를 '
          '$m:$n 으로 내분하는 점 P의 위치를 골라.\n'
          '(수직선에서 P를 터치해. AP:PB = $m:$n)',
      a: '$p',
      expl: _expl(
        formula: 'P = (n·A + m·B)/(m+n)',
        steps: ['맞은편 비를 곱해', '분모 m+n으로 나눠', '칸 비로 검산해'],
        follow: _fs66,
        solution:
            '① A에 $n, B에 $m. ($n·$a+$m·$b)/$den=$p.\n'
            '② AP=${(p - a).abs()}, PB=${(b - p).abs()} → $m:$n.',
      ),
      extras: _nlDiv(a: a, b: b, m: m, n: n, p: p, t: 't0'),
    );
  }

  static MathProblem? _d66Reverse(Random rng, int i) {
    final (m0, n0) = [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)][rng.nextInt(6)];
    final den = m0 + n0;
    final a = -5 + rng.nextInt(10);
    final k = 1 + rng.nextInt(4);
    final b = a + den * k;
    final p = (n0 * a + m0 * b) ~/ den;
    if (p <= (a < b ? a : b) || p >= (a > b ? a : b)) return null;
    final ap = (p - a).abs();
    final pb = (b - p).abs();
    final g = _gcd(ap, pb);
    final front = ap ~/ g;
    return _fill(
      q: '수직선 위 A($a), B($b), 내분점 P($p)일 때 AP:PB에서 앞의 수는?',
      a: '$front',
      expl: _expl(
        formula: 'AP:PB = |P−A|:|B−P|',
        steps: ['칸을 세', '약분해', '앞의 수를 적어'],
        follow: _fs66,
        solution:
            '① AP=$ap, PB=$pb.\n'
            '② $ap:$pb=${front}:${pb ~/ g}. 앞의 수는 $front.',
      ),
      extras: _nl(a, b, t: 't1', role: GeometryDiagramRole.essential),
    );
  }

  static MathProblem? _d66Other(Random rng, int i) {
    final (m, n) = [(2, 1), (3, 1), (3, 2), (4, 1), (2, 3)][rng.nextInt(5)];
    final den = m + n;
    final a = -4 + rng.nextInt(8);
    final k = 1 + rng.nextInt(3);
    final b = a + den * k;
    final p = (n * a + m * b) ~/ den;
    if (p == a || p == b) return null;
    return _fill(
      q: '수직선 위 A($a), B($b)를 $m:$n으로 내분하는 점 P의 좌표는?',
      a: '$p',
      expl: _expl(
        formula: 'P = (n·A + m·B)/(m+n)',
        steps: ['맞은편 비를 곱해', '분모로 나눠', '선분 안인지 봐'],
        follow: _fs66,
        solution: '① ($n·$a+$m·$b)/$den=$p.',
      ),
      extras: _nl(a, b, t: 't2', role: GeometryDiagramRole.essential),
    );
  }

  static MathProblem? _d66Mid(Random rng, int i) {
    var a = -6 + rng.nextInt(10);
    var b = a + 2 + 2 * rng.nextInt(6);
    if ((a + b).isOdd) b += 1;
    final p = (a + b) ~/ 2;
    if (p == a || p == b) return null;
    return _fill(
      q: '수직선 위 A($a), B($b)를 1:1로 내분하는 점 P의 좌표는?',
      a: '$p',
      expl: _expl(
        formula: '1:1 내분 = 중점 = (A+B)/2',
        steps: ['비가 1:1인지 봐', '두 좌표를 평균해', '가운데인지 봐'],
        follow: _fs66,
        solution: '① ($a+$b)/2=$p.',
      ),
      extras: _nl(a, b, t: 't3', role: GeometryDiagramRole.essential),
    );
  }

  // ── H-GEO-28 평면 내분 기본 ────────────────────────────
  static MathProblem? _d28FindX(Random rng, int i) {
    final (m, n) = _ratios[rng.nextInt(_ratios.length)];
    final ax = _pickCoord(rng, min: -6, max: 4);
    final ay = _pickCoord(rng, min: -4, max: 6);
    final k = 1 + rng.nextInt(3);
    final bx = ax + (m + n) * k;
    final by = ay + (m + n) * (rng.nextBool() ? 1 : -1) * k;
    final px = (n * ax + m * bx) ~/ (m + n);
    final py = (n * ay + m * by) ~/ (m + n);
    return _fill(
      q:
          '그림과 같이 두 점 A($ax, $ay), B($bx, $by)를 '
          '$m:$n로 내분하는 점 P의 x좌표는?',
      a: '$px',
      expl: _expl(
        formula: 'Pₓ = (n x₁ + m x₂)/(m+n)',
        steps: ['맞은편 비를 곱해', '분모 m+n으로 나눠', '선분 안인지 확인해'],
        follow: const [
          '① 비 m:n을 확인해.',
          '② A에 n, B에 m을 곱해.',
          '③ 분모 m+n으로 나눠.',
          '④ 칸 비로 검산해.',
        ],
        solution:
            '① Pₓ=($n·$ax+$m·$bx)/${m + n}=$px.\n'
            '② (참고 Pᵧ=$py)',
      ),
      extras: _coord(
        type: 'internal',
        hi: 'P',
        caption: '$m:$n 내분',
        coords: ['$ax', '$ay', '$bx', '$by', '$m', '$n', '?', '$py'],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d28FindY(Random rng, int i) {
    final (m, n) = _ratios[rng.nextInt(_ratios.length)];
    final ax = _pickCoord(rng, min: -6, max: 4);
    final ay = _pickCoord(rng, min: -4, max: 6);
    final k = 1 + rng.nextInt(3);
    final bx = ax + (m + n) * k;
    final by = ay + (m + n) * (rng.nextBool() ? 1 : -1) * k;
    final px = (n * ax + m * bx) ~/ (m + n);
    final py = (n * ay + m * by) ~/ (m + n);
    return _fill(
      q:
          '두 점 A($ax, $ay), B($bx, $by)를 '
          '$m:$n로 내분하는 점 P의 y좌표는?',
      a: '$py',
      expl: _expl(
        formula: 'Pᵧ = (n y₁ + m y₂)/(m+n)',
        steps: ['y 공식만 써', '분모 m+n으로 나눠', '검산해'],
        follow: const [
          '① 비 m:n을 확인해.',
          '② A에 n, B에 m을 곱해.',
          '③ 분모 m+n으로 나눠.',
          '④ 칸 비로 검산해.',
        ],
        solution: '① Pᵧ=($n·$ay+$m·$by)/${m + n}=$py.',
      ),
      extras: _coord(
        type: 'internal',
        hi: 'P',
        caption: '$m:$n 내분',
        coords: ['$ax', '$ay', '$bx', '$by', '$m', '$n', '$px', '?'],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d28OneOne(Random rng, int i) {
    var ax = _pickCoord(rng, min: -6, max: 4);
    var ay = _pickCoord(rng, min: -4, max: 6);
    var bx = ax + 2 + 2 * rng.nextInt(5);
    var by = ay + (rng.nextBool() ? 1 : -1) * (2 + 2 * rng.nextInt(3));
    if ((ax + bx).isOdd) bx += 1;
    if ((ay + by).isOdd) by += 1;
    final mx = (ax + bx) ~/ 2;
    final my = (ay + by) ~/ 2;
    return _mc(
      stem: 'A($ax, $ay), B($bx, $by)를 1:1로 내분하는 점은?',
      correct: _pt(mx, my),
      distractors: _uniqueDistractors(_pt(mx, my), [
        _pt(mx + 1, my),
        _pt(mx, my + 1),
        _pt(ax, ay),
        _pt(bx, by),
      ]),
      expl: _expl(
        formula: '1:1 내분 = 중점',
        steps: ['비가 1:1인지 봐', '각 좌표를 평균해', '보기와 비교해'],
        follow: const [
          '① 비 m:n을 확인해.',
          '② A에 n, B에 m을 곱해.',
          '③ 분모 m+n으로 나눠.',
          '④ 칸 비로 검산해.',
        ],
        solution: '① 1:1이므로 M=(($ax+$bx)/2, ($ay+$by)/2)=${_pt(mx, my)}.',
      ),
      extras: _coord(
        type: 'internal',
        hi: 'P',
        caption: '1:1 = 중점',
        coords: ['$ax', '$ay', '$bx', '$by', '1', '1', '$mx', '$my'],
        t: 't2',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d28Reverse(Random rng, int i) {
    final (m, n) = [(1, 2), (2, 1), (1, 3)][rng.nextInt(3)];
    final ax = 0;
    final k = 1 + rng.nextInt(4);
    final bx = (m + n) * k;
    final by = (m + n) * k;
    final px = (n * ax + m * bx) ~/ (m + n);
    return _fill(
      q: 'A(0, 0), P($px, $px)이 $m:$n 내분점일 때 B의 x좌표는?',
      a: '$bx',
      expl: _expl(
        formula: 'Pₓ = (n·0 + m·x)/(m+n)',
        steps: ['x 공식에 P를 넣어', '분모를 곱해', 'B를 구해'],
        follow: const [
          '① 비 m:n을 확인해.',
          '② A에 n, B에 m을 곱해.',
          '③ 분모 m+n으로 나눠.',
          '④ 칸 비로 검산해.',
        ],
        solution:
            '① ($m·x)/${m + n}=$px.\n'
            '② x=$bx.',
      ),
      extras: _coord(
        type: 'internal',
        hi: 'P',
        caption: '내분 역산',
        coords: ['0', '0', 'x', '$by', '$m', '$n', '$px', '$px'],
        t: 't3',
      ),
    );
  }

  // ── 내분·외분·중점 응용 ────────────────────────────────
  static const _ratios = <(int, int)>[
    (1, 1),
    (1, 2),
    (2, 1),
    (1, 3),
    (3, 1),
    (2, 3),
    (3, 2),
    (1, 4),
    (4, 1),
  ];

  static MathProblem? _d29Unknown(Random rng, int i) {
    final (m, n) = _ratios[rng.nextInt(_ratios.length)];
    final ax = _pickCoord(rng, min: -6, max: 6);
    final bx = ax + (m + n) * (1 + rng.nextInt(3));
    final ay = _pickCoord(rng, min: -4, max: 6);
    final by = ay + (m + n) * (rng.nextBool() ? 1 : -1) * (1 + rng.nextInt(3));
    final py = (n * ay + m * by) ~/ (m + n);
    // unknown ay = k, given py
    final k = ay;
    return _fill(
      q:
          '두 점 A(${ax}, k)와 B(${bx}, ${by})를 $m:$n 으로 내분하는 점 P의 '
          'y좌표가 $py일 때 정수 k는?',
      a: '$k',
      expl: _expl(
        formula: 'P_y = (n·k + m·y₂)/(m+n)',
        steps: ['y 공식만 써', '분모 m+n을 곱해', 'k를 구해'],
        follow: _fs29,
        solution:
            '① ($n·k + ${m * by})/${m + n} = $py.\n'
            '② k = $k.',
      ),
      extras: _coord(
        type: 'internal',
        hi: 'P',
        caption: '',
        coords: [
          '$ax',
          'k',
          '$bx',
          '$by',
          '$m',
          '$n',
          '${(n * ax + m * bx) ~/ (m + n)}',
          '$py',
        ],
      ),
    );
  }

  static MathProblem? _d29FindRatio(Random rng, int i) {
    final ax = 0;
    final ay = 0;
    final bx = 6;
    final by = 9;
    final (m, n) = [(1, 2), (2, 1), (1, 1), (1, 3)][rng.nextInt(4)];
    final px = (n * ax + m * bx) ~/ (m + n);
    final py = (n * ay + m * by) ~/ (m + n);
    return _fill(
      q:
          'A(0, 0), B(6, 9)를 내분하는 점 P(${px}, ${py})일 때 '
          'AP:PB 에서 앞의 수(정수, 기약)는?',
      a: '$m',
      expl:
          'P = ((n·0+m·6)/(m+n), (n·0+m·9)/(m+n))\n'
          '주어와 비교하면 m:n = $m:$n.',
    );
  }

  static MathProblem? _d29FindEnd(Random rng, int i) {
    final ax = 2;
    final ay = 1 + rng.nextInt(5);
    final px = 4;
    final py = ay + 2;
    // P = ((n ax + m bx)/(m+n), ...)
    // 4 = (2*2 + 1*bx)/3 → 12 = 4 + bx → bx=8
    final bx = 8;
    final by = 3 * py - 2 * ay;
    return _fill(
      q: 'A(${ax}, ${ay})와 B(x, ${by})를 1:2로 내분하는 점이 P(${px}, ${py})일 때 x는?',
      a: '$bx',
      expl:
          'P_x = (2·${ax} + 1·x)/3 = ${px} → ${2 * ax} + x = ${3 * px} → x=$bx.',
    );
  }

  static MathProblem? _d30FindP(Random rng, int i) {
    final pairs = [(2, 1), (3, 1), (3, 2), (4, 1)];
    final (m, n) = pairs[rng.nextInt(pairs.length)];
    final ax = _pickCoord(rng, min: -4, max: 2);
    final ay = _pickCoord(rng, min: -2, max: 4);
    final k = 1 + rng.nextInt(3);
    final den = m - n;
    final bx = ax + den * k;
    final by = ay + den * k * (rng.nextBool() ? 1 : -1);
    if (bx.abs() > 16 || by.abs() > 16) return null;
    final px = (-n * ax + m * bx) ~/ den;
    final py = (-n * ay + m * by) ~/ den;
    final askX = i.isEven;
    return _fill(
      q:
          '두 점 A(${ax}, ${ay}), B(${bx}, ${by})를 $m:$n 으로 외분하는 점 P의 '
          '${askX ? 'x' : 'y'}좌표는?',
      a: askX ? '$px' : '$py',
      expl: _expl(
        formula: '외분 P = (−n A + m B)/(m−n)',
        steps: ['m≠n인지 확인해', '해당 좌표 공식에 넣어', '선분 밖인지 봐'],
        follow: _fs30,
        solution: askX
            ? '① P_x=(−$n·$ax+$m·$bx)/$den=$px.'
            : '① P_y=(−$n·$ay+$m·$by)/$den=$py.',
      ),
      extras: _coord(
        type: 'external',
        hi: 'P',
        caption: '$m:$n 외분',
        coords: [
          '$ax',
          '$ay',
          '$bx',
          '$by',
          '$m',
          '$n',
          askX ? '?' : '$px',
          askX ? '$py' : '?',
        ],
      ),
    );
  }

  static MathProblem? _d30Reverse(Random rng, int i) {
    final pairs = [(2, 1), (3, 1), (3, 2)];
    final (m, n) = pairs[rng.nextInt(pairs.length)];
    final ax = _pickCoord(rng, min: -3, max: 3);
    final den = m - n;
    final k = 1 + rng.nextInt(3);
    final bx = ax + den * k;
    if (bx.abs() > 14) return null;
    final px = (-n * ax + m * bx) ~/ den;
    return _fill(
      q: 'A(${ax}, 0)와 B(x, 0)를 $m:$n 으로 외분하는 점의 x좌표가 $px일 때 x는?',
      a: '$bx',
      expl: _expl(
        formula: 'P_x = (−n x₁ + m x₂)/(m−n)',
        steps: ['x 공식에 미지 B를 넣어', '분모 m−n을 곱해', '검산해'],
        follow: _fs30,
        solution:
            '① (−$n·$ax+$m·x)/$den=$px.\n'
            '② x=$bx.',
      ),
    );
  }

  static MathProblem? _d30ASide(Random rng, int i) {
    final pairs = [(1, 2), (1, 3), (2, 3)];
    final (m, n) = pairs[rng.nextInt(pairs.length)];
    final ax = _pickCoord(rng, min: 0, max: 4);
    final ay = _pickCoord(rng, min: 0, max: 4);
    final t = 1 + rng.nextInt(2);
    final den = m - n;
    final bx = ax + (n - m) * t;
    final by = ay + (n - m) * t;
    if (bx.abs() > 16 || by.abs() > 16) return null;
    final px = (-n * ax + m * bx) ~/ den;
    final py = (-n * ay + m * by) ~/ den;
    return _fill(
      q: '두 점 A(${ax}, ${ay}), B(${bx}, ${by})를 $m:$n 으로 외분하는 점 P의 x좌표는?',
      a: '$px',
      expl: _expl(
        formula: '외분, m<n 이면 P는 A 쪽 연장',
        steps: ['분모 m−n이 음수여도 그대로 계산해', 'P가 A 밖인지 그려'],
        follow: _fs30,
        solution:
            '① P_x=(−$n·$ax+$m·$bx)/$den=$px.\n'
            '② P($px, $py)는 A 쪽 연장 위에 있어.',
      ),
      extras: _coord(
        type: 'external',
        hi: 'P',
        caption: '$m:$n · A쪽',
        coords: ['$ax', '$ay', '$bx', '$by', '$m', '$n', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d30NoOneOne(Random rng, int i) {
    return _mc(
      stem: '두 점 A, B를 1:1로 외분하는 점이 없는 이유로 옳은 것은?',
      correct: '분모 m−n=0 이 되어 정의되지 않는다',
      distractors: const [
        '내분과 외분이 같은 점이다',
        '원점이 곧 1:1 외분점이다',
        '중점이 곧 1:1 외분점이다',
      ],
      expl: _expl(
        formula: '외분 분모 m−n, m=n 이면 0',
        steps: ['1:1이면 m=n이야', '분모가 0이면 나눌 수 없어'],
        follow: _fs30,
        solution:
            '① 1:1 외분은 분모가 0이야.\n'
            '② 무한히 먼 점이라 좌표를 구하지 않아. 중점은 1:1 내분이야.',
      ),
    );
  }

  static MathProblem? _d31Unknown(Random rng, int i) {
    final pairs = [(3, 1), (2, 1), (3, 2), (4, 1), (5, 2)];
    final (m, n) = pairs[rng.nextInt(pairs.length)];
    final ay = _pickCoord(rng, min: -2, max: 8);
    final by = ay + (m - n) * (rng.nextBool() ? 1 : -1) * (1 + rng.nextInt(3));
    final den = m - n;
    if (den == 0) return null;
    final py = (-n * ay + m * by) ~/ den;
    return _fill(
      q:
          '두 점 A(1, k)와 B(7, ${by})를 $m:$n 으로 외분하는 점 P의 '
          'y좌표가 $py일 때 정수 k는?',
      a: '$ay',
      expl: _expl(
        formula: '외분 P_y = (−n·k + m·y₂)/(m−n)',
        steps: ['외분 공식을 써', '분모 m−n을 곱해', '선분 밖인지 확인해'],
        follow: _fs31,
        solution:
            '① (−$n·k + ${m * by})/${m - n} = $py.\n'
            '② k = $ay.',
      ),
      extras: _coord(
        type: 'external',
        hi: 'P',
        caption: '',
        coords: ['1', 'k', '7', '$by', '$m', '$n', '', '$py'],
      ),
    );
  }

  static MathProblem? _d31FindRatio(Random rng, int i) {
    final pairs = [(3, 1), (2, 1), (4, 1), (3, 2)];
    final (m, n) = pairs[rng.nextInt(pairs.length)];
    final bx = (m - n) * (2 + rng.nextInt(3));
    if (bx == 0) return null;
    final den = m - n;
    final px = (m * bx) ~/ den;
    return _fill(
      q:
          'A(0, 0), B($bx, 0)를 외분하는 점 P($px, 0)일 때 '
          'AP:PB 에서 앞의 수(정수, 기약)는?',
      a: '$m',
      expl: _expl(
        formula: '외분 P = (−n A + m B)/(m−n)',
        steps: ['P가 선분 밖인지 봐', '공식과 비교해 m:n을 읽어', '기약으로 앞의 수를 적어'],
        follow: _fs31,
        solution:
            '① P는 B 쪽 연장 위에 있어.\n'
            '② (−n·0 + m·$bx)/(m−n)=$px → m:n=$m:$n.\n'
            '③ 앞의 수는 $m 이야.',
      ),
    );
  }

  static MathProblem? _d31FindEnd(Random rng, int i) {
    return _fill(
      q: 'A(0, 0), B(b, 6)를 2:1로 외분하는 점 P의 x좌표가 8일 때 정수 b는?',
      a: '4',
      expl: 'P_x = (-1·0 + 2·b)/(2-1) = 2b = 8 → b=4.',
    );
  }

  static MathProblem? _d32Coord(Random rng, int i) {
    var ax = _pickCoord(rng);
    var ay = _pickCoord(rng);
    var bx = _pickCoord(rng);
    var by = _pickCoord(rng);
    if ((ax + bx).isOdd) bx += 1;
    if ((ay + by).isOdd) by += 1;
    if (ax == bx && ay == by) bx += 2;
    final mx = (ax + bx) ~/ 2;
    final my = (ay + by) ~/ 2;
    final askX = i.isEven;
    return _fill(
      q:
          '그림과 같이 두 점 A($ax, $ay), B($bx, $by)의 '
          '중점 M의 ${askX ? 'x' : 'y'}좌표는?',
      a: askX ? '$mx' : '$my',
      expl: _expl(
        formula: 'M = ((x₁+x₂)/2, (y₁+y₂)/2)',
        steps: ['x를 더해 2로 나눠', 'y를 더해 2로 나눠', '물음에 맞는 좌표를 적어'],
        follow: _fs32,
        solution:
            '① M=($mx, $my).\n'
            '② ${askX ? 'x좌표는 $mx' : 'y좌표는 $my'}이야.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: '중점',
        coords: [
          '$ax',
          '$ay',
          '$bx',
          '$by',
          '',
          '',
          askX ? '?' : '$mx',
          askX ? '$my' : '?',
        ],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d32Both(Random rng, int i) {
    var ax = _pickCoord(rng, min: -6, max: 6);
    var ay = _pickCoord(rng, min: -6, max: 6);
    var bx = ax + 2 + 2 * rng.nextInt(4);
    var by = ay + (rng.nextBool() ? 1 : -1) * (2 + 2 * rng.nextInt(3));
    if ((ax + bx).isOdd || (ay + by).isOdd) return null;
    final mx = (ax + bx) ~/ 2;
    final my = (ay + by) ~/ 2;
    return _mc(
      stem: 'A(${ax}, ${ay}), B(${bx}, ${by})의 중점은?',
      correct: _pt(mx, my),
      distractors: [_pt(mx + 1, my), _pt(mx, my + 1), _pt(ax, ay), _pt(bx, by)],
      expl: _expl(
        formula: 'M = ((x₁+x₂)/2, (y₁+y₂)/2)',
        steps: ['각 좌표를 평균해', '보기와 비교해'],
        follow: _fs32,
        solution: '① M=(($ax+$bx)/2, ($ay+$by)/2)=${_pt(mx, my)}.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: '중점',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '?', '?'],
        t: 't1',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d32Axis(Random rng, int i) {
    final a = _pickCoord(rng, min: -8, max: 8);
    final b = _pickCoord(rng, min: -8, max: 8);
    if (a == b) return null;
    final horiz = rng.nextBool();
    late final int ax, ay, bx, by, m;
    if (horiz) {
      ax = a;
      ay = b;
      bx = a + (rng.nextBool() ? 1 : -1) * (2 + 2 * rng.nextInt(4));
      by = b;
      if ((ax + bx).isOdd) return null;
      m = (ax + bx) ~/ 2;
    } else {
      ax = a;
      ay = b;
      bx = a;
      by = b + (rng.nextBool() ? 1 : -1) * (2 + 2 * rng.nextInt(4));
      if ((ay + by).isOdd) return null;
      m = (ay + by) ~/ 2;
    }
    return _fill(
      q: horiz
          ? 'A($ax, $ay), B($bx, $by)의 중점의 x좌표는?'
          : 'A($ax, $ay), B($bx, $by)의 중점의 y좌표는?',
      a: '$m',
      expl: _expl(
        formula: horiz ? '같은 y → M_x = (x₁+x₂)/2' : '같은 x → M_y = (y₁+y₂)/2',
        steps: ['고정된 축을 확인해', '움직이는 축만 평균해', '검산해'],
        follow: _fs32,
        solution: horiz
            ? '① y=$ay가 그대로야.\n② x=($ax+$bx)/2=$m.'
            : '① x=$ax가 그대로야.\n② y=($ay+$by)/2=$m.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: horiz ? '수평 중점' : '수직 중점',
        coords: [
          '$ax',
          '$ay',
          '$bx',
          '$by',
          '',
          '',
          horiz ? '?' : '$ax',
          horiz ? '$ay' : '?',
        ],
        t: 't2',
      ),
    );
  }

  static MathProblem? _d32Mc(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 4);
    final ay = _pickCoord(rng, min: -4, max: 4);
    final bx = ax + 2 + 2 * rng.nextInt(3);
    final by = ay + 2 + 2 * rng.nextInt(3);
    return _mc(
      stem: 'A($ax, $ay), B($bx, $by)의 중점 공식으로 알맞은 것은?',
      correct: 'M = ((x₁+x₂)/2, (y₁+y₂)/2)',
      distractors: const [
        'M = (x₁+x₂, y₁+y₂)',
        'M = ((x₁−x₂)/2, (y₁−y₂)/2)',
        'M = (x₁x₂, y₁y₂)',
      ],
      expl: _expl(
        formula: 'M = ((x₁+x₂)/2, (y₁+y₂)/2)',
        steps: ['합이 아니라 평균인지 봐', '2로 나누는지 확인해'],
        follow: _fs32,
        solution:
            '① 각 좌표의 평균이야.\n'
            '② (x₁+x₂, y₁+y₂)는 나누기를 빠진 합이야.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'AB',
        caption: '중점 공식',
        coords: ['$ax', '$ay', '$bx', '$by', '', '', '', ''],
        t: 't3',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d33Unknown(Random rng, int i) {
    final mx = _pickCoord(rng, min: -4, max: 6);
    final my = _pickCoord(rng, min: -4, max: 6);
    final ax = mx - (1 + rng.nextInt(4));
    final ay = 2 * my - _pickCoord(rng, min: -4, max: 6);
    // B unknown y = k, M_y given
    final k = 2 * my - ay;
    return _fill(
      q: '두 점 A(${ax}, ${ay})와 B(${2 * mx - ax}, k)의 중점의 y좌표가 $my일 때 정수 k는?',
      a: '$k',
      expl: _expl(
        formula: '(y₁+k)/2 = M_y',
        steps: ['y 공식만 써', '양변에 2를 곱해', 'k를 구해'],
        follow: _fs33,
        solution:
            '① ($ay+k)/2=$my.\n'
            '② $ay+k=${2 * my} → k=$k.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: '중점 y 역산',
        coords: ['$ax', '$ay', '${2 * mx - ax}', 'k', '', '', '$mx', '$my'],
        t: 't0',
      ),
    );
  }

  static MathProblem? _d33Sum(Random rng, int i) {
    final mx = 1 + rng.nextInt(6);
    final my = 1 + rng.nextInt(6);
    final ay = 1;
    final a = mx * 2 - (2 + rng.nextInt(5));
    final bx = 2 * mx - a;
    final b = 2 * my - ay;
    return _fill(
      q: '두 점 A(a, $ay)와 B($bx, b)의 중점이 M($mx, $my)일 때 a+b의 값은?',
      a: '${a + b}',
      expl: _expl(
        formula: '2M = A+B',
        steps: ['x 식으로 a를 구해', 'y 식으로 b를 구해', 'a+b를 더해'],
        follow: _fs33,
        solution:
            '① (a+$bx)/2=$mx → a=$a.\n'
            '② ($ay+b)/2=$my → b=$b.\n'
            '③ a+b=${a + b}.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: '중점',
        coords: ['a', '$ay', '$bx', 'b', '', '', '$mx', '$my'],
        t: 't1',
      ),
    );
  }

  static MathProblem? _d33FindB(Random rng, int i) {
    final mx = _pickCoord(rng, min: -4, max: 6);
    final my = _pickCoord(rng, min: -4, max: 6);
    final ax = mx - (1 + rng.nextInt(4));
    final ay = my - (1 + rng.nextInt(4));
    final bx = 2 * mx - ax;
    final by = 2 * my - ay;
    final askX = i.isEven;
    return _fill(
      q:
          '점 A(${ax}, ${ay})와 중점 M(${mx}, ${my})일 때 '
          '다른 끝점 B의 ${askX ? 'x' : 'y'}좌표는?',
      a: askX ? '$bx' : '$by',
      expl: _expl(
        formula: 'B = 2M − A',
        steps: ['중점을 두 배 해', 'A를 빼', '물음에 맞는 좌표를 적어'],
        follow: _fs33,
        solution:
            '① B=($bx, $by).\n'
            '② ${askX ? 'x좌표는 $bx' : 'y좌표는 $by'}이야.\n'
            '③ 검산: 중점 (($ax+$bx)/2, ($ay+$by)/2)=($mx, $my).',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: 'B=2M−A',
        coords: [
          '$ax',
          '$ay',
          askX ? '?' : '$bx',
          askX ? '$by' : '?',
          '',
          '',
          '$mx',
          '$my',
        ],
        t: 't2',
      ),
    );
  }

  static MathProblem? _d33Mc(Random rng, int i) {
    final mx = _pickCoord(rng, min: -3, max: 5);
    final my = _pickCoord(rng, min: -3, max: 5);
    final ax = mx - (1 + rng.nextInt(3));
    final ay = my - (1 + rng.nextInt(3));
    return _mc(
      stem: 'A($ax, $ay), 중점 M($mx, $my)일 때 다른 끝점 B를 구하는 식으로 옳은 것은?',
      correct: 'B = 2M − A',
      distractors: const ['B = M − A', 'B = (A+M)/2', 'B = A − 2M'],
      expl: _expl(
        formula: '2M = A+B  →  B=2M−A',
        steps: ['중점 정의를 거꾸로 써', '두 배 하고 빼', '보기와 비교해'],
        follow: _fs33,
        solution:
            '① M=(A+B)/2 이므로 2M=A+B.\n'
            '② B=2M−A. B=M−A는 가운데가 깨져.',
      ),
      extras: _coord(
        type: 'midpoint',
        hi: 'M',
        caption: '역산 공식',
        coords: ['$ax', '$ay', '', '', '', '', '$mx', '$my'],
        t: 't3',
      ),
      rng: rng,
    );
  }

  static MathProblem? _d34FindG(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 2);
    final ay = _pickCoord(rng, min: -2, max: 2);
    final bx = ax + 3;
    final by = ay;
    final cx = ax;
    final cy = ay + 6;
    final gx = (ax + bx + cx) ~/ 3;
    final gy = (ay + by + cy) ~/ 3;
    final askX = i.isEven;
    return _fill(
      q:
          '△ABC의 꼭짓점이 A(${ax}, ${ay}), B(${bx}, ${by}), C(${cx}, ${cy})일 때 '
          '무게중심 G의 ${askX ? 'x' : 'y'}좌표는?',
      a: askX ? '$gx' : '$gy',
      expl: _expl(
        formula: 'G = ((x₁+x₂+x₃)/3, (y₁+y₂+y₃)/3)',
        steps: ['세 좌표를 더해', '3으로 나눠', '중점(÷2)과 구분해'],
        follow: _fs34,
        solution: askX ? '① ($ax+$bx+$cx)/3=$gx.' : '① ($ay+$by+$cy)/3=$gy.',
      ),
      extras: _coord(
        type: 'centroid',
        hi: 'G',
        caption: 'G($gx, $gy)',
        coords: ['$ax', '$ay', '$bx', '$by', '$cx', '$cy', '$gx', '$gy'],
      ),
    );
  }

  static MathProblem? _d34Reverse(Random rng, int i) {
    final gx = _pickCoord(rng, min: -2, max: 4);
    final gy = _pickCoord(rng, min: -2, max: 4);
    final ax = gx - 2;
    final ay = gy;
    final bx = gx + 2;
    final by = gy;
    final cx = 3 * gx - ax - bx;
    return _fill(
      q:
          '무게중심이 G(${gx}, ${gy})이고 A(${ax}, ${ay}), B(${bx}, ${by})일 때 '
          'C의 x좌표는?',
      a: '$cx',
      expl: _expl(
        formula: '3G = A+B+C',
        steps: ['x 합이 3G_x 인지 적어', '아는 x를 빼'],
        follow: _fs34,
        solution:
            '① $ax+$bx+x=${3 * gx}.\n'
            '② x=$cx.',
      ),
      extras: _coord(
        type: 'centroid',
        hi: 'G',
        caption: 'C의 x',
        coords: ['$ax', '$ay', '$bx', '$by', 'x', '$gy', '$gx', '$gy'],
      ),
    );
  }

  static MathProblem? _d34Median(Random rng, int i) {
    return _mc(
      stem: '무게중심 G는 중선을 꼭짓점 쪽에서 몇 : 몇 으로 나누는가?',
      correct: '2:1',
      distractors: const ['1:2', '1:1', '3:1'],
      expl: _expl(
        formula: '꼭짓점 : 대변 중점 = 2 : 1',
        steps: ['꼭짓점 쪽이 긴 쪽이야', '2:1을 골라'],
        follow: _fs34,
        solution:
            '① G는 중선을 꼭짓점 쪽에서 2:1로 나눠.\n'
            '② 1:2는 중점 쪽에 너무 가까워.',
      ),
    );
  }

  static MathProblem? _d35Unknown(Random rng, int i) {
    // G known, two vertices known, find third
    final gx = _pickCoord(rng, min: -2, max: 4);
    final gy = _pickCoord(rng, min: -2, max: 4);
    final ax = gx - 2;
    final ay = gy;
    final bx = gx + 2;
    final by = gy;
    final cx = 3 * gx - ax - bx;
    final cy = 3 * gy - ay - by;
    return _fill(
      q:
          '△ABC의 무게중심이 G(${gx}, ${gy})이고 A(${ax}, ${ay}), B(${bx}, ${by})일 때 '
          'C의 x좌표는?',
      a: '$cx',
      expl: _expl(
        formula: '3G = A+B+C',
        steps: ['x 합이 3G_x 인지 적어', '아는 x를 빼', '검산해'],
        follow: _fs35,
        solution:
            '① ($ax+$bx+x)/3=$gx.\n'
            '② x=$cx.',
      ),
      extras: _coord(
        type: 'centroid',
        hi: 'G',
        caption: '',
        coords: ['$ax', '$ay', '$bx', '$by', 'x', '$cy', '$gx', '$gy'],
      ),
    );
  }

  static MathProblem? _d35FindY(Random rng, int i) {
    final gx = _pickCoord(rng, min: -2, max: 4);
    final gy = _pickCoord(rng, min: -2, max: 4);
    final ax = gx - 2;
    final ay = gy;
    final bx = gx + 2;
    final by = gy;
    final cy = 3 * gy - ay - by;
    return _fill(
      q:
          '△ABC의 무게중심이 G(${gx}, ${gy})이고 A(${ax}, ${ay}), B(${bx}, ${by})일 때 '
          'C의 y좌표는?',
      a: '$cy',
      expl: _expl(
        formula: '3G = A+B+C',
        steps: ['y 합이 3G_y 인지 적어', '아는 y를 빼', '검산해'],
        follow: _fs35,
        solution:
            '① $ay+$by+y= ${3 * gy}.\n'
            '② y=$cy.',
      ),
    );
  }

  static MathProblem? _d35Median(Random rng, int i) {
    return _fill(
      q:
          '무게중심 G는 중선을 꼭짓점 쪽에서 몇 : 몇 으로 나누는가? '
          '(앞의 수, 꼭짓점 쪽)',
      a: '2',
      expl: _expl(
        formula: '중선은 꼭짓점 : 중점 = 2 : 1',
        steps: ['꼭짓점 쪽이 긴 쪽인지 봐', '앞의 수를 적어'],
        follow: _fs35,
        solution:
            '① G는 중선을 꼭짓점 쪽에서 2:1로 나눠.\n'
            '② 앞의 수는 2야.',
      ),
    );
  }

  // ── 파푸스 / 넓이 ──────────────────────────────────────
  /// a(대변)는 짝수여야 m_a²가 정수. 세 변이 모두 짝수면 제곱합도 정수.
  static const _pappusSides = [
    (6, 8, 10),
    (8, 6, 10),
    (10, 6, 8),
    (8, 15, 17),
    (6, 6, 8),
    (8, 6, 6),
    (4, 5, 5),
    (4, 3, 5),
    (12, 9, 15),
    (12, 16, 20),
    (16, 12, 20),
    (20, 12, 16),
    (10, 24, 26),
    (8, 8, 6),
    (14, 48, 50),
  ];

  static GeometryDiagramExtras _pappusEx() => const GeometryDiagramExtras(
    kind: GeometryDiagramKind.centroidMedian,
    labels: ['pappus', 'M = BC의 중점'],
    markedSides: ['c', 'b', 'a/2', 'm'],
    role: GeometryDiagramRole.scaffold,
  );

  static MathProblem? _d38MedianSq(Random rng, int i) {
    final (a, b, c) = _pappusSides[rng.nextInt(_pappusSides.length)];
    final num = 2 * b * b + 2 * c * c - a * a;
    if (num % 4 != 0) return null;
    final m2 = num ~/ 4;
    return _fill(
      q:
          '△ABC의 세 변이 a=BC=$a, b=AC=$b, c=AB=$c 일 때\n'
          '변 a에 대한 중선의 길이의 제곱은?',
      a: '$m2',
      expl: 'm_a² = (2b²+2c²−a²)/4 = $num/4 = $m2',
      extras: _pappusEx(),
    );
  }

  static MathProblem? _d38FindSide(Random rng, int i) {
    final (a, b, c) = _pappusSides[rng.nextInt(_pappusSides.length)];
    final num = 2 * b * b + 2 * c * c - a * a;
    if (num % 4 != 0) return null;
    final m2 = num ~/ 4;
    return _fill(
      q: '△ABC에서 b=$b, c=$c, 변 a에 대한 중선 길이의 제곱이 $m2일 때 a²은?',
      a: '${a * a}',
      expl:
          'm_a²=(2b²+2c²−a²)/4=$m2\n'
          '2·${b * b}+2·${c * c}−a²=${4 * m2} → a²=${a * a}.',
      extras: _pappusEx(),
    );
  }

  static MathProblem? _d38Right(Random rng, int i) {
    final hyp = [10, 8, 6, 12][rng.nextInt(4)];
    return _fill(
      q: '직각삼각형의 빗변이 $hyp일 때, 빗변에 그은 중선의 길이는?',
      a: '${hyp ~/ 2}',
      expl: '빗변 중선 = 빗변/2 = ${hyp ~/ 2}.',
      extras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'right'],
        role: GeometryDiagramRole.scaffold,
      ),
    );
  }

  static MathProblem? _d38Sum(Random rng, int i) {
    final candidates = _pappusSides
        .where((s) => (3 * (s.$1 * s.$1 + s.$2 * s.$2 + s.$3 * s.$3)) % 4 == 0)
        .toList();
    if (candidates.isEmpty) return null;
    final (a, b, c) = candidates[rng.nextInt(candidates.length)];
    final sumSq = a * a + b * b + c * c;
    final ans = 3 * sumSq ~/ 4;
    return _fill(
      q: '△ABC에서 a=$a, b=$b, c=$c 일 때 세 중선의 길이의 제곱의 합은?',
      a: '$ans',
      expl: 'm_a²+m_b²+m_c² = (3/4)(a²+b²+c²)=(3/4)·$sumSq=$ans',
      extras: _pappusEx(),
    );
  }

  static MathProblem? _d71Shoelace(Random rng, int i) {
    final ax = 0;
    final ay = 0;
    final bx = 2 + 2 * rng.nextInt(5);
    final by = 0;
    final cx = rng.nextBool() ? 0 : bx;
    final cy = 2 + 2 * rng.nextInt(4);
    final area2 = (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by)).abs();
    if (area2 == 0 || area2 % 2 != 0) {
      // still accept halves
    }
    final ans = area2 % 2 == 0 ? '${area2 ~/ 2}' : '${area2}/2';
    return _fill(
      q:
          '세 점 A(${ax}, ${ay}), B(${bx}, ${by}), C(${cx}, ${cy})을 꼭짓점으로 하는 '
          '삼각형의 넓이는?',
      a: ans,
      expl: 'S=1/2 |x₁(y₂−y₃)+x₂(y₃−y₁)+x₃(y₁−y₂)|=1/2·$area2=$ans.',
      extras: _coord(
        type: 'area',
        hi: 'S',
        caption: '',
        coords: ['$ax', '$ay', '$bx', '$by', '$cx', '$cy', '', ''],
      ),
    );
  }

  static MathProblem? _d71BaseH(Random rng, int i) {
    final base = 2 + 2 * rng.nextInt(6);
    final h = 2 + rng.nextInt(6);
    final cx = rng.nextInt(base + 1);
    final ans = (base * h) % 2 == 0 ? '${base * h ~/ 2}' : '${base * h}/2';
    return _fill(
      q: 'A(0, 0), B($base, 0), C($cx, $h)인 삼각형의 넓이는?',
      a: ans,
      expl: '밑변 $base, 높이 $h → S=1/2·$base·$h=$ans.',
      extras: _coord(
        type: 'area',
        hi: 'S',
        caption: '밑변 $base · 높이 $h',
        coords: ['0', '0', '$base', '0', '$cx', '$h', '', ''],
      ),
    );
  }

  static MathProblem? _d71Zero(Random rng, int i) {
    final a = 1 + rng.nextInt(4);
    return _mc(
      stem: '세 점 (0,0), ($a,$a), (${2 * a},${2 * a})을 꼭짓점으로 하는 삼각형의 넓이는?',
      correct: '0',
      distractors: const ['1', '2', '4'],
      expl: '세 점이 한 직선 위(원점과 기울기 1)이므로 넓이는 0.',
      extras: _coord(
        type: 'area',
        hi: 'S',
        caption: '한 직선 · S=0',
        coords: ['0', '0', '$a', '$a', '${2 * a}', '${2 * a}', '', ''],
      ),
    );
  }

  // ── 직선 55-59, 36 ────────────────────────────────────
  static MathProblem? _d36Slope(Random rng, int i) {
    final (n, d) = slopes[rng.nextInt(slopes.length)];
    if (n == 0) return null;
    final pn = -d;
    final pd = n;
    final ans = _frac(pn, pd);
    return _fill(
      q: '기울기가 ${_frac(n, d)} 인 직선과 수직인 직선의 기울기는?',
      a: ans,
      expl:
          '수직이면 기울기의 곱이 −1.\n'
          'm₂ = −1/m₁ = −1/(${_frac(n, d)}) = $ans.',
      extras: _lineEx(
        type: 'slope',
        caption: '수직 기울기',
        m1: _frac(n, d),
        b1: 1,
        m2: ans,
        b2: 0,
      ),
    );
  }

  static MathProblem? _d36FromEq(Random rng, int i) {
    final m = [-3, -2, -1, 1, 2, 3, 4][rng.nextInt(7)];
    final b = _pickCoord(rng, min: -4, max: 4);
    final ans = _frac(-1, m);
    return _fill(
      q: '직선 ${_intLineY(m, b)} 과 수직인 직선의 기울기는?',
      a: ans,
      expl: 'm₁=$m → m₂=−1/$m=$ans.',
    );
  }

  static MathProblem? _d36Mc(Random rng, int i) {
    return _mc(
      stem: '두 직선이 수직일 조건으로 옳은 것은? (둘 다 기울기 존재)',
      correct: 'm₁ · m₂ = −1',
      distractors: const ['m₁ = m₂', 'm₁ · m₂ = 1', 'm₁ + m₂ = 0'],
      expl: '기울기의 곱이 −1이면 수직. 예외: 수평 ⊥ 수직선.',
    );
  }

  static MathProblem? _d36Reverse(Random rng, int i) {
    final (n, d) = slopes[rng.nextInt(slopes.length)];
    if (n == 0) return null;
    final perp = _frac(-d, n);
    final orig = _frac(n, d);
    return _fill(
      q: '한 직선과 수직인 직선의 기울기가 $perp 일 때, 원래 직선의 기울기는?',
      a: orig,
      expl: 'm₁ = −1/m₂ = −1/($perp) = $orig.',
    );
  }

  static MathProblem? _d36Horiz(Random rng, int i) {
    final k = _pickCoord(rng, min: -5, max: 5);
    return _mc(
      stem: '수평선 y=$k 과 수직인 직선의 방정식 꼴은?',
      correct: 'x=k',
      distractors: const ['y=k', 'y=x', 'y=−x'],
      expl: '기울기 0(수평)에 수직인 직선은 수직선 x=k.',
    );
  }

  static MathProblem? _d36Vert(Random rng, int i) {
    final k = _pickCoord(rng, min: -5, max: 5);
    return _mc(
      stem: '수직선 x=$k 과 수직인 직선의 방정식 꼴은?',
      correct: 'y=k',
      distractors: const ['x=k', 'y=x', 'y=−x'],
      expl: '기울기가 없는 수직선에 수직인 직선은 수평선 y=k.',
    );
  }

  static MathProblem? _d37Write(Random rng, int i) {
    final m = [1, 2, -1, 4, -2][rng.nextInt(5)];
    final px = _pickCoord(rng, min: -3, max: 4);
    final py = _pickCoord(rng, min: -3, max: 4);
    // y - py = (-1/m)(x - px)
    // y = (-1/m)x + py + px/m
    // b = py + px/m  need m | px
    if (px % m != 0) return null;
    final b = py + px ~/ m; // py - (-1/m)*px = py + px/m
    final eq = _lineY(-1, m, b);
    return _mc(
      stem:
          '직선 ${_intLineY(m, 0)} 과 수직이고 점 P(${px}, ${py})를 지나는 직선의 방정식은?',
      correct: eq,
      distractors: [
        _lineY(-1, m, b + 1),
        _lineY(m, 1, py - m * px),
        _lineY(-1, m, b - 1),
      ],
      expl: '수직 기울기 −1/$m. 점 대입 → $eq.',
      extras: _lineEx(
        type: 'eq',
        caption: '수직 · P(${px},${py})',
        m1: '$m',
        b1: 0,
        px: px,
        py: py,
        m2: _frac(-1, m),
        b2: b,
      ),
    );
  }

  static MathProblem? _d37Intercept(Random rng, int i) {
    final m = [1, 2, -2, 4][rng.nextInt(4)];
    final px = m; // so px/m integer
    final py = _pickCoord(rng, min: -3, max: 4);
    final b = py + px ~/ m;
    return _fill(
      q: '직선 ${_intLineY(m, 1)} 과 수직이고 점 P(${px}, ${py})를 지나는 직선의 y절편은?',
      a: '$b',
      expl:
          '수직 기울기 −1/$m.\n'
          '$py = (−1/$m)·$px + b → b=$b.',
    );
  }

  static MathProblem? _d37Horiz(Random rng, int i) {
    final k = _pickCoord(rng, min: -4, max: 4);
    final px = _pickCoord(rng, min: -5, max: 5);
    final py = _pickCoord(rng);
    return _mc(
      stem: '직선 y=$k 과 수직이고 점 P(${px}, ${py})를 지나는 직선의 방정식은?',
      correct: 'x=$px',
      distractors: ['y=$py', 'x=$k', 'y=$k', 'x=$py'],
      expl: '수평선에 수직인 직선은 수직선. 점을 지나므로 x=$px.',
      extras: _coord(
        type: 'locus_v',
        hi: 'P',
        caption: 'x=$px',
        coords: ['$px', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d37Vert(Random rng, int i) {
    final k = _pickCoord(rng, min: -4, max: 4);
    final px = _pickCoord(rng);
    final py = _pickCoord(rng, min: -5, max: 5);
    return _mc(
      stem: '직선 x=$k 과 수직이고 점 P(${px}, ${py})를 지나는 직선의 방정식은?',
      correct: 'y=$py',
      distractors: ['x=$px', 'y=$k', 'x=$k', 'y=$px'],
      expl: '수직선에 수직인 직선은 수평선. 점을 지나므로 y=$py.',
    );
  }

  static MathProblem? _d55Write(Random rng, int i) {
    final (mn, md) = slopes[rng.nextInt(6)];
    final px = _pickCoord(rng, min: -4, max: 4);
    final py = _pickCoord(rng, min: -4, max: 4);
    // y - py = (mn/md)(x - px)
    // y = (mn/md)x + py - (mn/md)px
    final bNum = py * md - mn * px;
    if (bNum % md != 0) return null;
    final b = bNum ~/ md;
    final eq = _lineY(mn, md, b);
    return _mc(
      stem: '점 (${px}, ${py})를 지나고 기울기가 ${_frac(mn, md)} 인 직선의 방정식은?',
      correct: eq,
      distractors: [
        _lineY(mn, md, b + 1),
        _lineY(mn, md, b - 1),
        _lineY(-mn, md, b),
        _lineY(md, mn.abs() == 0 ? 1 : mn.abs(), b),
      ],
      expl: 'y−($py)=${_frac(mn, md)}(x−($px)) → $eq.',
      extras: _lineEx(
        type: 'eq',
        caption: '점 (${px},${py}), m=${_frac(mn, md)}',
        m1: _frac(mn, md),
        b1: b,
        px: px,
        py: py,
        m2: _frac(mn, md),
        b2: b,
      ),
    );
  }

  static MathProblem? _d55Horiz(Random rng, int i) {
    final py = _pickCoord(rng, min: -6, max: 6);
    final px = _pickCoord(rng);
    return _mc(
      stem: '점 (${px}, ${py})를 지나고 기울기가 0인 직선의 방정식은?',
      correct: 'y=$py',
      distractors: ['x=$px', 'y=${-py}', 'x=$py', 'y=0'],
      expl: '기울기 0 → 수평선. y=$py.',
      extras: _lineEx(
        type: 'eq',
        caption: '수평선 y=$py',
        m1: '0',
        b1: py,
        px: px,
        py: py,
        m2: '0',
        b2: py,
      ),
    );
  }

  static MathProblem? _d55Vert(Random rng, int i) {
    final px = _pickCoord(rng, min: -6, max: 6);
    final py = _pickCoord(rng);
    return _mc(
      stem: '점 (${px}, ${py})를 지나고 기울기가 없는(수직인) 직선의 방정식은?',
      correct: 'x=$px',
      distractors: ['y=$py', 'x=$py', 'y=$px', 'x=0'],
      expl: '기울기가 없으면 수직선. x=$px.',
      extras: _coord(
        type: 'locus_v',
        hi: 'P',
        caption: '수직선 x=$px',
        coords: ['$px', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d55Frac(Random rng, int i) {
    final pairs = [(2, 3), (1, 2), (3, 2), (-1, 2), (1, 3)];
    final (mn, md) = pairs[rng.nextInt(pairs.length)];
    final px = md; // so b integer
    final py = _pickCoord(rng, min: -3, max: 4);
    final b = py - mn; // py - (mn/md)*px = py - mn
    final eq = _lineY(mn, md, b);
    return _mc(
      stem: '점 (${px}, ${py})를 지나고 기울기가 ${_frac(mn, md)} 인 직선의 방정식은? (표준형)',
      correct: eq,
      distractors: [
        _lineY(mn, md, b + 1),
        _lineY(mn, md, py),
        _lineY(md, mn.abs(), b),
      ],
      expl: 'y−($py)=${_frac(mn, md)}(x−$px) → $eq.',
      extras: _lineEx(
        type: 'eq',
        caption: '점 (${px},${py}), m=${_frac(mn, md)}',
        m1: _frac(mn, md),
        b1: b,
        px: px,
        py: py,
      ),
    );
  }

  static MathProblem? _d55On(Random rng, int i) {
    if (rng.nextBool()) {
      final m = [1, 2, -1, -2, 3][rng.nextInt(5)];
      final b = _pickCoord(rng, min: -4, max: 4);
      final px = _pickCoord(rng, min: -4, max: 4);
      final k = m * px + b;
      return _fill(
        q: '${_intLineY(m, b)} 가 점 (${px}, k)를 지날 때 k는?',
        a: '$k',
        expl: '${_intLineY(m, b)} 에 x=$px 를 넣으면 k=$k.',
      );
    }
    final pairs = [(1, 2), (-1, 2), (1, 3), (2, 3), (-1, 3)];
    final (mn, md) = pairs[rng.nextInt(pairs.length)];
    final px = md * (rng.nextBool() ? 1 : 2);
    final b = _pickCoord(rng, min: -3, max: 3);
    final k = mn * px ~/ md + b;
    return _fill(
      q: '${_lineY(mn, md, b)} 가 점 (${px}, k)를 지날 때 k는?',
      a: '$k',
      expl: '${_lineY(mn, md, b)} 에 x=$px 를 넣으면 k=$k.',
    );
  }

  static MathProblem? _d56Eq(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 3);
    final ay = _pickCoord(rng, min: -4, max: 4);
    final dx = [1, 2, 3, 4, -2, -3][rng.nextInt(6)];
    final (mn, md) = slopes[rng.nextInt(6)];
    final dy = mn * dx ~/ (md == 0 ? 1 : md);
    if (md != 1 && (mn * dx) % md != 0) return null;
    final bx = ax + dx;
    final by = ay + (md == 1 ? mn * dx : dy);
    // y - ay = m(x-ax), m=(by-ay)/(bx-ax)
    final mN = by - ay;
    final mD = bx - ax;
    if (mD == 0) return null;
    final bb = ay * mD - mN * ax;
    if (bb % mD != 0) return null;
    final b = bb ~/ mD;
    final eq = _lineY(mN, mD, b);
    return _mc(
      stem: '두 점 A(${ax}, ${ay}), B(${bx}, ${by})를 지나는 직선의 방정식은?',
      correct: eq,
      distractors: [
        _lineY(mN, mD, b + 1),
        _lineY(mN, mD, b - 1),
        _lineY(-mN, mD, b),
      ],
      expl:
          'm=(${by}-${ay})/(${bx}-${ax})=${_frac(mN, mD)}\n'
          '점 A 대입 → $eq.',
    );
  }

  static MathProblem? _d56Slope(Random rng, int i) {
    final ax = _pickCoord(rng, min: -4, max: 4);
    final ay = _pickCoord(rng, min: -4, max: 4);
    final dx = [1, 2, 3, -1, -2][rng.nextInt(5)];
    final dy = [1, 2, -1, -2, 3, -3][rng.nextInt(6)];
    final bx = ax + dx;
    final by = ay + dy;
    final ans = _frac(dy, dx);
    return _mc(
      stem: '두 점 (${ax}, ${ay}), (${bx}, ${by})를 지나는 직선의 기울기는?',
      correct: ans,
      distractors: [
        _frac(dx, dy == 0 ? 1 : dy),
        _frac(-dy, dx),
        '${dy}',
        '${dx}',
      ],
      expl: 'm=(${by}-${ay})/(${bx}-${ax})=$ans.',
    );
  }

  static MathProblem? _d56Special(Random rng, int i) {
    final horiz = rng.nextBool();
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = a + 2 + rng.nextInt(5);
    final c = _pickCoord(rng, min: -5, max: 5);
    if (horiz) {
      return _mc(
        stem: '두 점 (${a}, ${c}), (${b}, ${c})를 지나는 직선의 방정식은?',
        correct: 'y=$c',
        distractors: ['x=$c', 'y=$a', 'x=$b', 'y=x+$c'],
        expl: 'y좌표가 같음 → 수평선 y=$c.',
      );
    }
    return _mc(
      stem: '두 점 (${c}, ${a}), (${c}, ${b})를 지나는 직선의 방정식은?',
      correct: 'x=$c',
      distractors: ['y=$c', 'x=$a', 'y=$b', 'x=0'],
      expl: 'x좌표가 같음 → 수직선 x=$c.',
    );
  }

  static MathProblem? _d57ToSlope(Random rng, int i) {
    final a = [1, 2, 3, -1, -2][rng.nextInt(5)];
    final b = [1, 2, -1][rng.nextInt(3)];
    final c = _pickCoord(rng, min: -6, max: 6);
    // ax+by+c=0 → y = (-a/b)x - c/b
    if (c % b != 0 && a % b != 0) {
      // allow tidy fractions
    }
    if (b == 0) return null;
    if ((-c) % b != 0) return null;
    final eq = _lineY(-a, b, -c ~/ b);
    return _mc(
      stem: '직선 ${_genLine(a, b, c)} 을 기울기절편형으로 고치면?',
      correct: eq,
      distractors: [
        _lineY(-a, b, -c ~/ b + 1),
        _lineY(a, b, -c ~/ b),
        'x=${-c}',
      ],
      expl: '${_genLine(a, b, c)} → $eq.',
    );
  }

  static MathProblem? _d57ToGeneral(Random rng, int i) {
    final m = [1, 2, -1, 3, -2][rng.nextInt(5)];
    final b = _pickCoord(rng, min: -4, max: 4);
    // y = mx+b → mx − y + b = 0, a>0
    final g = _genLineNorm(m, -1, b);
    final dSlope = m >= 1 ? m + 1 : m - 1;
    return _mc(
      stem: '${_intLineY(m, b)} 을 일반형 ax+by+c=0 (a>0, 정수) 으로 쓰면?',
      correct: g,
      distractors: [
        _genLineNorm(m, 1, b),
        _genLineNorm(m, -1, b == 0 ? 1 : -b),
        _genLineNorm(dSlope, -1, b),
      ],
      expl: '${_intLineY(m, b)} → $g.',
    );
  }

  static MathProblem? _d57Read(Random rng, int i) {
    final a = [1, 2, 3, -1, -2][rng.nextInt(5)];
    const bCoeff = -1;
    final c = _pickCoord(rng, min: -6, max: 6);
    // ax − y + c = 0 → y = ax + c
    final m = a;
    final intercept = c;
    final interceptWrong = intercept == 0 ? 1 : -intercept;
    return _mc(
      stem: '${_genLine(a, bCoeff, c)} 의 기울기 m과 y절편 b는?',
      correct: 'm=$m, b=$intercept',
      distractors: [
        'm=${-m}, b=$intercept',
        'm=$m, b=$interceptWrong',
        m.abs() == 1
            ? 'm=2, b=$intercept'
            : 'm=${_frac(1, m.abs())}, b=$intercept',
      ],
      expl: '${_intLineY(m, intercept)} → m=$m, b=$intercept.',
    );
  }

  static MathProblem? _d57FracToGen(Random rng, int i) {
    final pairs = [(1, 2), (1, 3), (2, 3), (-1, 2), (3, 2)];
    final (mn, md) = pairs[rng.nextInt(pairs.length)];
    final b = _pickCoord(rng, min: -4, max: 4);
    final g = _genLineNorm(mn, -md, b * md);
    final wrongC = b == 0 ? md : -b * md;
    return _mc(
      stem: '${_lineY(mn, md, b)} 을 일반형 ax+by+c=0 (a>0, 정수) 으로 쓰면?',
      correct: g,
      distractors: [
        _genLineNorm(mn, md, b * md),
        _genLineNorm(mn, -md, wrongC),
        _genLineNorm(mn >= 0 ? mn + 1 : mn - 1, -md, b * md),
      ],
      expl: '양변에 $md 를 곱해 $g.',
    );
  }

  static MathProblem? _d57Vert(Random rng, int i) {
    final k = _pickCoord(rng, min: -5, max: 5);
    if (k == 0) return null;
    final g = _genLineNorm(1, 0, -k);
    return _mc(
      stem: '직선 x=$k 을 일반형 ax+by+c=0 (a>0, 정수) 으로 쓰면?',
      correct: g,
      distractors: [
        _genLineNorm(0, 1, -k),
        _genLineNorm(1, 0, k),
        _genLineNorm(1, 1, -k),
      ],
      expl: 'x=$k → $g.',
    );
  }

  static MathProblem? _d57Same(Random rng, int i) {
    final m = [1, 2, -1, 3, -2][rng.nextInt(5)];
    final b = _pickCoord(rng, min: -4, max: 4);
    final n = _normAbc(m, -1, b);
    final stemLine = _genLine(n.$1, n.$2, n.$3);
    final same = _genLine(-n.$1, -n.$2, -n.$3);
    final wrongC = n.$3 == 0 ? 1 : -n.$3;
    return _mc(
      stem: '직선 $stemLine 과 같은 직선은?',
      correct: same,
      distractors: [
        _genLineNorm(n.$1, n.$2, wrongC),
        _genLineNorm(n.$1, -n.$2, n.$3),
        _genLineNorm(n.$1 + 1, n.$2, n.$3),
      ],
      expl: '양변에 −1을 곱해도 같은 직선. $same.',
    );
  }

  static MathProblem? _d57XInt(Random rng, int i) {
    final a = [1, 2, 3, 4][rng.nextInt(4)];
    final bCoeff = [1, 2, 3, -1, -2][rng.nextInt(5)];
    final xint = _pickCoord(rng, min: -5, max: 5);
    final c = -a * xint;
    return _fill(
      q: '${_genLineNorm(a, bCoeff, c)} 의 x절편은?',
      a: '$xint',
      expl: 'y=0을 넣으면 ${_genLine(a, 0, c)} → x=$xint.',
    );
  }

  static MathProblem? _d57InterceptForm(Random rng, int i) {
    final choices = [2, 3, 4, 5, -2, -3, -4];
    final p = choices[rng.nextInt(choices.length)];
    var q = choices[rng.nextInt(choices.length)];
    if (q == p) q = p > 0 ? -3 : 4;
    final g = _genLineNorm(q, p, -p * q);
    final form = _interceptForm(p, q);
    if (rng.nextBool()) {
      return _mc(
        stem: '직선 $g 을 절편형 x/a + y/b = 1 으로 쓰면?',
        correct: form,
        distractors: [
          _interceptForm(q, p),
          _interceptForm(-p, q),
          _interceptForm(p, -q),
        ],
        expl: 'x절편 $p, y절편 $q → $form.',
      );
    }
    return _mc(
      stem: '절편형 $form 을 일반형 ax+by+c=0 (a>0, 정수) 으로 쓰면?',
      correct: g,
      distractors: [
        _genLineNorm(p, q, -p * q),
        _genLineNorm(q, p, p * q),
        _genLineNorm(q, p, -p * q + (p * q >= 0 ? 1 : -1)),
      ],
      expl: '$form → $g.',
    );
  }

  static MathProblem? _d58Intersect(Random rng, int i) {
    // y = m1 x + b1, y = m2 x + b2
    final m1 = [1, 2, -1, 3][rng.nextInt(4)];
    var m2 = [1, 2, -1, -2, 3][rng.nextInt(5)];
    if (m2 == m1) m2 = m1 + 1;
    final x = _pickCoord(rng, min: -4, max: 4);
    final y = m1 * x + _pickCoord(rng, min: -3, max: 3);
    final b1 = y - m1 * x;
    final b2 = y - m2 * x;
    return _fill(
      q:
          '두 직선 ${_intLineY(m1, b1)}, ${_intLineY(m2, b2)} 의 교점의 x좌표는?',
      a: '$x',
      expl:
          '${_mx(m1)}${b1 == 0 ? '' : (b1 > 0 ? '+$b1' : '$b1')}='
          '${_mx(m2)}${b2 == 0 ? '' : (b2 > 0 ? '+$b2' : '$b2')} → '
          '(${m1 - m2})x = ${b2 - b1} → x=$x.\n'
          '교점 (${x}, ${y}).',
      extras: _lineEx(
        type: 'eq',
        caption: '교점 x=$x',
        m1: '$m1',
        b1: b1,
        px: x,
        py: y,
        m2: '$m2',
        b2: b2,
      ),
    );
  }

  static MathProblem? _d58Parallel(Random rng, int i) {
    final m = [1, 2, -1, 3][rng.nextInt(4)];
    final b1 = 1 + rng.nextInt(5);
    var b2 = 1 + rng.nextInt(5);
    if (b2 == b1) b2 = b1 + 2;
    return _mc(
      stem: '${_intLineY(m, b1)} 과 ${_intLineY(m, b2)} 의 교점은?',
      correct: '없음',
      distractors: const ['무한', '(0,0)', '(1,1)'],
      expl: '기울기가 같고 절편이 다르면 평행하여 교점이 없다.',
    );
  }

  static MathProblem? _d58Missing(Random rng, int i) {
    final x = 2 + rng.nextInt(4);
    final y = 1 + rng.nextInt(5);
    final m = 1 + rng.nextInt(3);
    final b = y - m * x;
    return _fill(
      q: '직선 y=${_mx(m)}+k 와 y=−x+${x + y} 의 교점의 x좌표가 $x일 때 k는?',
      a: '$b',
      expl:
          'x=$x를 둘째 식에 넣으면 y=${-x + x + y}.\n'
          '첫째 식: ${y}=${m}·$x + k → k=$b.',
    );
  }

  static MathProblem? _d58Coincide(Random rng, int i) {
    final a = [1, 2, -1][rng.nextInt(3)];
    final b = -1;
    final c = _pickCoord(rng, min: -4, max: 4);
    return _mc(
      stem: '${_genLine(a, b, c)} 과 ${_genLine(2 * a, 2 * b, 2 * c)} 의 교점은?',
      correct: '무한',
      distractors: const ['없음', '(0,0)', '(1,0)'],
      expl: '두 식은 상수배이므로 같은 직선. 교점이 무한히 많다.',
    );
  }

  static MathProblem? _d59Judge(Random rng, int i) {
    final para = rng.nextBool();
    if (para) {
      final m = [1, 2, -2, 3][rng.nextInt(4)];
      return _mc(
        stem: '${_intLineY(m, 1)} 과 ${_intLineY(m, -4)} 의 위치 관계는?',
        correct: '평행',
        distractors: const ['수직', '일치', '한 점에서 만남(수직 아님)'],
        expl: '기울기가 같고 절편이 다르면 평행.',
      );
    }
    final m = [1, 2, 3, 1, 2][rng.nextInt(5)];
    return _mc(
      stem: '기울기 $m 인 직선과 기울기 ${_frac(-1, m)} 인 직선의 위치 관계는?',
      correct: '수직',
      distractors: const ['평행', '일치', '만나지 않음'],
      expl: '곱이 $m · (${_frac(-1, m)}) = −1 이므로 수직.',
    );
  }

  static MathProblem? _d59WritePara(Random rng, int i) {
    final m = [1, 2, -1, 3][rng.nextInt(4)];
    final px = _pickCoord(rng, min: -3, max: 3);
    final py = _pickCoord(rng, min: -3, max: 4);
    final b = py - m * px;
    if (b == 1) return null;
    final eq = _lineY(m, 1, b);
    return _mc(
      stem: '${_intLineY(m, 1)} 과 평행하고 점 (${px}, ${py})를 지나는 직선은?',
      correct: eq,
      distractors: [
        _lineY(m, 1, b + 1),
        _lineY(-1, m, b),
        _lineY(m, 1, b - 1),
      ],
      expl: '평행 → 기울기 $m. 점 대입 → $eq.',
    );
  }

  static MathProblem? _d59WritePerp(Random rng, int i) {
    final m = [1, 2, -2, 4][rng.nextInt(4)];
    final py = _pickCoord(rng, min: -4, max: 4);
    // perp slope -1/m, through (0, py) → y = (-1/m)x + py
    final eq = _lineY(-1, m, py);
    return _mc(
      stem: '${_intLineY(m, 0)} 과 수직이고 점 (0, ${py})를 지나는 직선은?',
      correct: eq,
      distractors: [_lineY(m, 1, py), _lineY(-1, m, py + 1), _lineY(1, m, py)],
      expl: '수직 기울기 −1/$m. y절편 ${py} → $eq.',
    );
  }

  static MathProblem? _d59HorizVert(Random rng, int i) {
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = _pickCoord(rng, min: -5, max: 5);
    return _mc(
      stem: '직선 y=$a 와 x=$b 의 위치 관계는?',
      correct: '수직',
      distractors: const ['평행', '일치', '만나지 않음'],
      expl: '수평선과 수직선은 서로 수직. 곱 −1 공식을 쓰지 않는다.',
    );
  }

  static MathProblem? _d59GenJudge(Random rng, int i) {
    final a = [1, 2, 3][rng.nextInt(3)];
    final b = [-2, -1, 1, 2][rng.nextInt(4)];
    final c1 = _pickCoord(rng, min: -4, max: 4);
    final kind = rng.nextInt(3);
    if (kind == 0) {
      var c2 = c1 + (rng.nextBool() ? 2 : -3);
      if (c2 == c1) c2 = c1 + 2;
      return _mc(
        stem:
            '${_genLineNorm(a, b, c1)} 과 ${_genLineNorm(a, b, c2)} 의 위치 관계는?',
        correct: '평행',
        distractors: const ['수직', '일치', '한 점에서 만남(수직 아님)'],
        expl: 'a:b가 같고 상수항이 다르면 평행.',
      );
    }
    if (kind == 1) {
      return _mc(
        stem:
            '${_genLineNorm(a, b, c1)} 과 ${_genLine(2 * a, 2 * b, 2 * c1)} 의 위치 관계는?',
        correct: '일치',
        distractors: const ['평행', '수직', '한 점에서 만남(수직 아님)'],
        expl: 'a:b:c가 같으면(상수배) 같은 직선.',
      );
    }
    var a2 = a + 1;
    var b2 = b + 1;
    if (a * b2 == a2 * b) b2 += 1;
    if (a * a2 + b * b2 == 0) b2 += 1;
    if (a * b2 == a2 * b) a2 += 1;
    return _mc(
      stem:
          '${_genLineNorm(a, b, c1)} 과 ${_genLineNorm(a2, b2, c1 + 1)} 의 위치 관계는?',
      correct: '한 점에서 만남(수직 아님)',
      distractors: const ['평행', '수직', '일치'],
      expl: 'a:b가 다르면 한 점에서 만난다. 곱 −1이 아니면 수직이 아니다.',
    );
  }

  static GeometryDiagramExtras _pldEx({
    required String caption,
    required List<String> sides,
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.pointLineDistance,
    labels: ['general', caption],
    markedSides: sides,
    role: GeometryDiagramRole.scaffold,
  );

  static MathProblem? _d39General(Random rng, int i) {
    final triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17)];
    final (a, b, den) = triples[rng.nextInt(triples.length)];
    final c = -den * (1 + rng.nextInt(3));
    final px = 1 + rng.nextInt(3);
    final py = 1 + rng.nextInt(3);
    final num = (a * px + b * py + c).abs();
    if (num == 0) return null;
    final ans = _frac(num, den);
    return _fill(
      q: '점 ${_pt(px, py)}에서 직선 ${_genLineNorm(a, b, c)} 까지의 거리는?',
      a: ans,
      expl: 'd=|$a·$px+$b·$py+$c|/√(${a * a}+${b * b})=$num/$den=$ans.',
      extras: _pldEx(
        caption: 'd=$ans',
        sides: ['$a', '$b', '$c', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d39Slope(Random rng, int i) {
    final m = [1, 2, -1, -2][rng.nextInt(4)];
    final b = _pickCoord(rng, min: 1, max: 4);
    final denSq = m * m + 1;
    final num = b.abs();
    final ans = _distOverSqrt(num, denSq);
    final wrongDen = denSq == 2 ? 5 : 2;
    final altNum = num >= 4 ? num - 1 : num + 1;
    return _mc(
      stem: '점 (0, 0)에서 직선 ${_intLineY(m, b)} 까지의 거리는?',
      correct: ans,
      distractors: [
        '$num',
        _sqrt(denSq),
        _frac(num, denSq),
        _distOverSqrt(num, wrongDen),
        _distOverSqrt(altNum, denSq),
      ],
      expl: '${_genLineNorm(m, -1, b)}. d=|$num|/√$denSq=$ans.',
      extras: _pldEx(
        caption: 'd=$ans',
        sides: ['$m', '-1', '$b', '0', '0'],
      ),
    );
  }

  static MathProblem? _d39Zero(Random rng, int i) {
    final px = 1 + rng.nextInt(4);
    final py = 1 + rng.nextInt(4);
    final c = -px - py;
    return _fill(
      q: '직선 x+y+c=0 위의 점 (${px}, ${py})에서 이 직선까지의 거리가 0일 때 c는?',
      a: '$c',
      expl: '점이 직선 위이면 대입 0. $px+$py+c=0 → c=$c.',
      extras: _pldEx(
        caption: 'd=0',
        sides: ['1', '1', '$c', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d39Unknown(Random rng, int i) {
    final variants = [(6, 8, '√2'), (4, 6, '√2'), (5, 7, '√2'), (8, 10, '√2')];
    final (on, k, dist) = variants[rng.nextInt(variants.length)];
    return _fill(
      q: '점 (k, 0)에서 직선 x+y−$on=0 까지의 거리가 $dist 이고 k>$on 일 때 k는?',
      a: '$k',
      expl: '|k−$on|/√2=$dist → |k−$on|=2 → k=$k (k>$on).',
      extras: _pldEx(
        caption: 'd=$dist',
        sides: ['1', '1', '-$on', '$k', '0'],
      ),
    );
  }

  static MathProblem? _d39Axis(Random rng, int i) {
    final k = _pickCoord(rng, min: -5, max: 5);
    final px = _pickCoord(rng, min: -5, max: 5);
    final py = _pickCoord(rng, min: -5, max: 5);
    if (rng.nextBool()) {
      if (px == k) return null;
      final d = (px - k).abs();
      return _fill(
        q: '점 (${px}, ${py})에서 직선 x=$k 까지의 거리는?',
        a: '$d',
        expl: '수직선 x=$k 까지는 |$px−$k|=$d.',
        extras: _pldEx(
          caption: 'd=$d',
          sides: ['1', '0', '-$k', '$px', '$py'],
        ),
      );
    }
    if (py == k) return null;
    final d = (py - k).abs();
    return _fill(
      q: '점 (${px}, ${py})에서 직선 y=$k 까지의 거리는?',
      a: '$d',
      expl: '수평선 y=$k 까지는 |$py−$k|=$d.',
      extras: _pldEx(
        caption: 'd=$d',
        sides: ['0', '1', '-$k', '$px', '$py'],
      ),
    );
  }

  static MathProblem? _d39ParaDist(Random rng, int i) {
    final triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17)];
    final (a, b, den) = triples[rng.nextInt(triples.length)];
    final c1 = den * (rng.nextBool() ? 1 : -1);
    final gap = [den, 2 * den, 2][rng.nextInt(3)];
    var c2 = c1 + (rng.nextBool() ? gap : -gap);
    if (c2 == c1) c2 = c1 + gap;
    final num = (c1 - c2).abs();
    final ans = _frac(num, den);
    return _fill(
      q: '두 직선 ${_genLineNorm(a, b, c1)} 과 ${_genLineNorm(a, b, c2)} 사이의 거리는?',
      a: ans,
      expl: '평행이면 |c₁−c₂|/√(a²+b²)=$num/$den=$ans.',
      extras: _pldEx(
        caption: 'd=$ans',
        sides: ['$a', '$b', '$c1', '$c2'],
      ),
    );
  }

  static MathProblem? _d39Foot(Random rng, int i) {
    final triples = [(3, 4), (4, 3), (5, 12), (12, 5)];
    final (a, b) = triples[rng.nextInt(triples.length)];
    final sSign = rng.nextBool() ? 1 : -1;
    final hyp2 = a * a + b * b;
    final px = 4 + rng.nextInt(4);
    final py = 4 + rng.nextInt(4);
    final c = sSign * hyp2 - a * px - b * py;
    final fx = px - a * sSign;
    final fy = py - b * sSign;
    return _mc(
      stem:
          '점 (${px}, ${py})에서 직선 ${_genLineNorm(a, b, c)} 에 내린 수선의 발의 좌표는?',
      correct: _pt(fx, fy),
      distractors: [
        _pt(px, py),
        _pt(fx, py),
        _pt(px, fy),
        _pt(fy, fx),
      ],
      expl: '수선의 발: s=${sSign * hyp2}, 발 ${_pt(fx, fy)}.',
      extras: _pldEx(
        caption: '발 ${_pt(fx, fy)}',
        sides: ['$a', '$b', '$c', '$px', '$py', '$fx', '$fy'],
      ),
    );
  }

  // ── 원 40-43 ──────────────────────────────────────────
  static MathProblem? _d40Center(Random rng, int i) {
    final a = _pickCoord(rng, min: -6, max: 6);
    final b = _pickCoord(rng, min: -6, max: 6);
    final r2 = niceR2[rng.nextInt(8)]; // 1..16
    return _mc(
      stem: '원 ${_circle(a, b, r2)} 의 중심 좌표는?',
      correct: _pt(a, b),
      distractors: [_pt(-a, b), _pt(a, -b), _pt(-a, -b), _pt(b, a)],
      expl: '표준형 (x−a)²+(y−b)²=r² → 중심 (a,b)=${_pt(a, b)}.',
      extras: _circ(type: 'standard', caption: '표준형 → 중심', cx: a, cy: b, r: 3),
    );
  }

  static MathProblem? _d40Radius(Random rng, int i) {
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = _pickCoord(rng, min: -5, max: 5);
    final r2 = [1, 4, 9, 16, 25, 36, 2, 8, 18, 5, 13, 10][rng.nextInt(12)];
    final r = _sqrt(r2);
    final rNum = _isSq(r2)
        ? int.parse(r)
        : (r2 == 2
              ? 1.414
              : r2 == 8
              ? 2.828
              : r2 == 18
              ? 4.243
              : r2 == 5
              ? 2.236
              : r2 == 13
              ? 3.606
              : 3.162);
    return _fill(
      q: '원 ${_circle(a, b, r2)} 의 반지름의 길이는?',
      a: r,
      expl: 'r²=$r2 → r=$r (r>0). 완전제곱이면 근호를 벗긴다.',
      extras: _circ(
        type: 'standard',
        caption: '표준형 → 반지름',
        cx: a,
        cy: b,
        r: rNum,
      ),
    );
  }

  static MathProblem? _d40Pair(Random rng, int i) {
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = 0;
    final r2 = [4, 9, 16, 25][rng.nextInt(4)];
    final r = _sqrt(r2);
    return _mc(
      stem: '원 ${_circle(a, b, r2)} 의 중심과 반지름을 바르게 짝지은 것은?',
      correct: 'C=${_pt(a, b)}, r=$r',
      distractors: [
        'C=${_pt(-a, b)}, r=$r',
        'C=${_pt(a, b)}, r=$r2',
        'C=${_pt(b, a)}, r=$r',
      ],
      expl: '중심 ${_pt(a, b)}, r²=$r2 → r=$r.',
      extras: _circ(
        type: 'standard',
        caption: 'C·r 쌍',
        cx: a,
        cy: b,
        r: int.parse(r),
      ),
    );
  }

  static MathProblem? _d40CenterX(Random rng, int i) {
    final a = _pickCoord(rng, min: -6, max: 6);
    final b = _pickCoord(rng, min: -6, max: 6);
    final r2 = [4, 9, 16, 25][rng.nextInt(4)];
    return _fill(
      q: '원 ${_circle(a, b, r2)} 의 중심의 x좌표는?',
      a: '$a',
      expl: '(x−a)에서 a=$a. 괄호 안 부호를 반대로 읽는다.',
      extras: _circ(
        type: 'standard',
        caption: '중심 x',
        cx: a,
        cy: b,
        r: int.parse(_sqrt(r2)),
      ),
    );
  }

  static MathProblem? _d41Write(Random rng, int i) {
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = _pickCoord(rng, min: -5, max: 5);
    final r = 1 + rng.nextInt(6);
    final eq = _circle(a, b, r * r);
    return _mc(
      stem: '중심 ${_pt(a, b)}, 반지름 $r 인 원의 방정식은?',
      correct: eq,
      distractors: [
        _circle(-a, b, r * r),
        _circle(a, -b, r * r),
        _circle(a, b, r),
      ],
      expl: '(x−a)²+(y−b)²=r² → $eq.',
      extras: _circ(type: 'reverse', caption: '중심·r → 방정식', cx: a, cy: b, r: r),
    );
  }

  static MathProblem? _d41ThroughOrigin(Random rng, int i) {
    final t = triples[rng.nextInt(3)];
    final a = t.$1;
    final b = t.$2;
    final r2 = t.$3 * t.$3;
    return _mc(
      stem: '중심 ${_pt(a, b)}이고 원점을 지나는 원의 방정식은?',
      correct: _circle(a, b, r2),
      distractors: [
        _circle(-a, -b, r2),
        _circle(a, b, a + b),
        _circle(a, b, t.$3),
      ],
      expl: '원점 통과 → r²=a²+b²=${a * a}+${b * b}=$r2.',
      extras: _circ(type: 'origin', caption: '원점 통과', cx: a, cy: b, r: t.$3),
    );
  }

  static MathProblem? _d41ThroughAxis(Random rng, int i) {
    final a = 2 + rng.nextInt(5);
    final r = 1 + rng.nextInt(a);
    return _mc(
      stem: '중심 (${a}, 0)이고 x축 위의 점 (${a - r}, 0)을 지나는 원의 방정식은?',
      correct: _circle(a, 0, r * r),
      distractors: [
        _circle(a, 0, (a) * (a)),
        _circle(0, a, r * r),
        _circle(a, 0, r),
      ],
      expl: '같은 축 위이므로 r=|$a−${a - r}|=$r → ${_circle(a, 0, r * r)}.',
      extras: _circ(type: 'axis_x', caption: 'x축 점 통과', cx: a, cy: 0, r: r),
    );
  }

  static MathProblem? _d41ReverseR(Random rng, int i) {
    final t = triples[rng.nextInt(3)];
    return _fill(
      q: '중심 (${t.$1}, ${t.$2})이고 원점을 지나는 원의 반지름은?',
      a: '${t.$3}',
      expl: 'r=√(${t.$1}²+${t.$2}²)=${t.$3}.',
      extras: _circ(
        type: 'origin',
        caption: '원점 통과 → r',
        cx: t.$1,
        cy: t.$2,
        r: t.$3,
      ),
    );
  }

  static MathProblem? _d42Center(Random rng, int i) {
    final a = _pickCoord(rng, min: -5, max: 5);
    final b = _pickCoord(rng, min: -5, max: 5);
    final r2 = [4, 9, 16, 25, 5, 13, 8][rng.nextInt(7)];
    // expand: x²+y² -2ax -2by + (a²+b²-r²)=0
    final d = -2 * a;
    final e = -2 * b;
    final f = a * a + b * b - r2;
    String term(int coef, String v) {
      if (coef == 0) return '';
      if (coef > 0) return '+${coef == 1 ? '' : '$coef'}$v';
      if (coef == -1) return '-$v';
      return '$coef$v';
    }

    final exp =
        'x²+y²${term(d, 'x')}${term(e, 'y')}${f == 0 ? '' : (f > 0 ? '+$f' : '$f')}=0';
    return _mc(
      stem: '$exp 을 표준형으로 고친 뒤 중심은?',
      correct: _pt(a, b),
      distractors: [_pt(-a, b), _pt(a, -b), _pt(d, e)],
      expl: '완전제곱 → ${_circle(a, b, r2)} → 중심 ${_pt(a, b)}.',
      extras: _circ(
        type: 'expanded',
        caption: '전개형 → 중심',
        cx: a,
        cy: b,
        r: _isSq(r2) ? int.parse(_sqrt(r2)) : 2,
      ),
    );
  }

  static MathProblem? _d42Radius(Random rng, int i) {
    final a = [1, 2, 3, 4][rng.nextInt(4)];
    final b = [1, 2, -1, -2][rng.nextInt(4)];
    final r2 = [4, 9, 16, 25][rng.nextInt(4)];
    final d = -2 * a;
    final e = -2 * b;
    final f = a * a + b * b - r2;
    String term(int coef, String v) {
      if (coef == 0) return '';
      if (coef > 0) return '+${coef == 1 ? '' : '$coef'}$v';
      if (coef == -1) return '-$v';
      return '$coef$v';
    }

    final exp =
        'x²+y²${term(d, 'x')}${term(e, 'y')}${f == 0 ? '' : (f > 0 ? '+$f' : '$f')}=0';
    return _fill(
      q: '$exp 의 반지름은?',
      a: _sqrt(r2),
      expl: '${_circle(a, b, r2)} → r=${_sqrt(r2)}.',
      extras: _circ(
        type: 'expanded',
        caption: '전개형 → r',
        cx: a,
        cy: b,
        r: int.parse(_sqrt(r2)),
      ),
    );
  }

  static MathProblem? _d42Origin(Random rng, int i) {
    final t = triples[rng.nextInt(3)];
    final a = t.$1;
    final b = t.$2;
    final d = -2 * a;
    final e = -2 * b;
    String term(int coef, String v) {
      if (coef == 0) return '';
      if (coef > 0) return '+${coef == 1 ? '' : '$coef'}$v';
      if (coef == -1) return '-$v';
      return '$coef$v';
    }

    final exp = 'x²+y²${term(d, 'x')}${term(e, 'y')}=0';
    return _fill(
      q: '원 $exp 이 원점을 지남을 이용하여 반지름을 구하면?',
      a: '${t.$3}',
      expl: 'F=0. (x−$a)²+(y−$b)²=${t.$3 * t.$3} → r=${t.$3}.',
      extras: _circ(type: 'origin', caption: '전개형 · 원점', cx: a, cy: b, r: t.$3),
    );
  }

  static MathProblem? _d43K(Random rng, int i) {
    final a = [2, 3, 4][rng.nextInt(3)];
    final b = [1, 2, -1, -2][rng.nextInt(4)];
    final thresh = a * a + b * b; // r² = thresh - k > 0 → k < thresh
    final d = -2 * a;
    final e = -2 * b;
    String term(int coef, String v) {
      if (coef == 0) return '';
      if (coef > 0) return '+${coef == 1 ? '' : '$coef'}$v';
      if (coef == -1) return '-$v';
      return '$coef$v';
    }

    final exp = 'x²+y²${term(d, 'x')}${term(e, 'y')}+k=0';
    return _mc(
      stem: '$exp 이 원이 되기 위한 k의 조건은?',
      correct: 'k < $thresh',
      distractors: ['k > $thresh', 'k = $thresh', 'k ≤ $thresh'],
      expl: '(x−$a)²+(y−${b})² = $thresh − k. r²>0 ⇒ k < $thresh.',
      extras: _circ(
        type: 'condition',
        caption: 'k 조건 · 원 판별',
        cx: a,
        cy: b,
        r: 2,
      ),
    );
  }

  static MathProblem? _d43Radius(Random rng, int i) {
    final k = [4, 1, -3, 0][rng.nextInt(4)];
    final r2 = 13 - k;
    if (r2 <= 0) return null;
    return _fill(
      q: 'x²+y²-6x+4y+k=0 에서 k=$k일 때 반지름은?',
      a: _sqrt(r2),
      expl: 'r²=13−$k=$r2 → r=${_sqrt(r2)}.',
      extras: _circ(
        type: 'condition',
        caption: 'k=$k → r',
        cx: 3,
        cy: -2,
        r: _isSq(r2) ? int.parse(_sqrt(r2)) : 2,
      ),
    );
  }

  static MathProblem? _d43Area(Random rng, int i) {
    final r = [1, 2, 3, 4, 5][rng.nextInt(5)];
    return _mc(
      stem: 'x²+y²-6x+4y+k=0 에서 k=${13 - r * r}일 때 원의 넓이는?',
      correct: '${r * r}π',
      distractors: ['${r}π', '${2 * r}π', '${r * r * 2}π'],
      expl: 'r²=13−(${13 - r * r})=${r * r} → r=$r → 넓이 ${r * r}π.',
      extras: _circ(type: 'condition', caption: '넓이', cx: 3, cy: -2, r: r),
    );
  }

  static MathProblem? _d43ReverseK(Random rng, int i) {
    final r = [1, 2, 3, 4][rng.nextInt(4)];
    final k = 13 - r * r;
    return _fill(
      q: 'x²+y²-6x+4y+k=0 의 반지름이 $r 일 때 k는?',
      a: '$k',
      expl: 'r²=13−k=${r * r} → k=$k.',
    );
  }

  static GeometryDiagramExtras _circLine({
    required String caption,
    required num cx,
    required num cy,
    required num r,
    required int la,
    required int lb,
    required int lc,
    String relation = 'one',
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleLineRelation,
      labels: [relation, caption],
      markedSides: [n(cx), n(cy), n(r), '$la', '$lb', '$lc'],
      role: GeometryDiagramRole.scaffold,
    );
  }

  static MathProblem? _d44Count(Random rng, int i) {
    final c = [-35, -25, -20, -15, -10, 10, 15, 20, 25, 35][rng.nextInt(10)];
    final d = c.abs() ~/ 5;
    final n = d < 5 ? 2 : (d == 5 ? 1 : 0);
    final rel = n == 2 ? 'two' : (n == 1 ? 'one' : 'none');
    return _mc(
      stem: '원 x²+y²=25 과 직선 3x+4y${c > 0 ? '+$c' : '$c'}=0 의 교점 개수는?',
      correct: '$n',
      distractors: [
        '0',
        '1',
        '2',
        '4',
      ].where((s) => s != '$n').take(3).toList(),
      expl: 'd=|${c.abs()}|/5=$d, r=5 → 교점 $n개.',
      extras: _circLine(
        caption: 'd=$d, r=5',
        cx: 0,
        cy: 0,
        r: 5,
        la: 3,
        lb: 4,
        lc: c,
        relation: rel,
      ),
    );
  }

  static MathProblem? _d44Axis(Random rng, int i) {
    final r = [3, 4, 5][rng.nextInt(3)];
    final x = [r - 1, r, r + 1][rng.nextInt(3)];
    if (x <= 0) return null;
    final n = x < r ? 2 : (x == r ? 1 : 0);
    return _mc(
      stem: '원 x²+y²=${r * r} 과 직선 x=$x 의 교점 개수는?',
      correct: '$n',
      distractors: [
        '0',
        '1',
        '2',
        '4',
      ].where((s) => s != '$n').take(3).toList(),
      expl: 'd=|$x|=$x, r=$r → 교점 $n개.',
      extras: _circLine(
        caption: 'x=$x',
        cx: 0,
        cy: 0,
        r: r,
        la: 1,
        lb: 0,
        lc: -x,
        relation: n == 2 ? 'two' : (n == 1 ? 'one' : 'none'),
      ),
    );
  }

  static MathProblem? _d44Reverse(Random rng, int i) {
    final r = [5, 10, 1][rng.nextInt(3)];
    return _fill(
      q: '원 x²+y²=${r * r} 과 직선 3x+4y+c=0 이 접할 때 |c|는?',
      a: '${5 * r}',
      expl: 'd=|c|/5=$r → |c|=${5 * r}.',
      extras: _circLine(
        caption: '|c|=${5 * r}',
        cx: 0,
        cy: 0,
        r: r,
        la: 3,
        lb: 4,
        lc: -5 * r,
        relation: 'one',
      ),
    );
  }

  static MathProblem? _d44Two(Random rng, int i) {
    final y = [2, 3, 4, 6, 7][rng.nextInt(5)];
    final n = y < 5 ? 2 : (y == 5 ? 1 : 0);
    return _mc(
      stem: '원 x²+y²=25 과 직선 y=$y 의 교점 개수는?',
      correct: '$n',
      distractors: [
        '0',
        '1',
        '2',
        '4',
      ].where((s) => s != '$n').take(3).toList(),
      expl: 'd=|$y|=$y, r=5 → 교점 $n개.',
      extras: _circLine(
        caption: 'y=$y',
        cx: 0,
        cy: 0,
        r: 5,
        la: 0,
        lb: 1,
        lc: -y,
        relation: n == 2 ? 'two' : (n == 1 ? 'one' : 'none'),
      ),
    );
  }

  static GeometryDiagramExtras _twoCirc({
    required String relation,
    required String caption,
    required List<String> sides,
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.twoCircles,
    labels: [relation, caption],
    markedSides: sides,
    role: GeometryDiagramRole.scaffold,
  );

  static MathProblem? _d45Axis(Random rng, int i) {
    final r = [2, 3, 4, 5, 6][rng.nextInt(5)];
    final horiz = rng.nextBool();
    if (horiz) {
      return _fill(
        q: '원 x²+y²=${r * r} 과 직선 y=0 의 교점의 양수 x좌표는?',
        a: '$r',
        expl: 'y=0 → x²=${r * r} → x=±$r. 양수는 $r.',
        extras: _circLine(
          caption: 'y=0',
          cx: 0,
          cy: 0,
          r: r,
          la: 0,
          lb: 1,
          lc: 0,
          relation: 'two',
        ),
      );
    }
    return _fill(
      q: '원 x²+y²=${r * r} 과 직선 x=0 의 교점의 양수 y좌표는?',
      a: '$r',
      expl: 'x=0 → y=±$r. 양수는 $r.',
      extras: _circLine(
        caption: 'x=0',
        cx: 0,
        cy: 0,
        r: r,
        la: 1,
        lb: 0,
        lc: 0,
        relation: 'two',
      ),
    );
  }

  static MathProblem? _d45Line(Random rng, int i) {
    final pack = <(int, String, String, List<String>)>[
      (
        5,
        'x+y−1=0',
        '(2, −1), (−1, 2)',
        ['(1, 0), (0, 1)', '(2, 1), (−1, −2)', '(√5, 0), (−√5, 0)'],
      ),
      (
        25,
        'y=0',
        '(5, 0), (−5, 0)',
        ['(0, 5), (0, −5)', '(3, 4), (−3, −4)', '(5, 5), (−5, −5)'],
      ),
      (
        25,
        'x=0',
        '(0, 5), (0, −5)',
        ['(5, 0), (−5, 0)', '(3, 4), (−3, −4)', '(0, 3), (0, −3)'],
      ),
    ];
    final (r2, line, ans, bad) = pack[rng.nextInt(pack.length)];
    final diagram = line == 'x+y−1=0'
        ? _circLine(
            caption: '두 교점',
            cx: 0,
            cy: 0,
            r: sqrt(r2),
            la: 1,
            lb: 1,
            lc: -1,
            relation: 'two',
          )
        : line == 'y=0'
        ? _circLine(
            caption: '두 교점',
            cx: 0,
            cy: 0,
            r: sqrt(r2),
            la: 0,
            lb: 1,
            lc: 0,
            relation: 'two',
          )
        : _circLine(
            caption: '두 교점',
            cx: 0,
            cy: 0,
            r: sqrt(r2),
            la: 1,
            lb: 0,
            lc: 0,
            relation: 'two',
          );
    return _mc(
      stem: '원 x²+y²=$r2 과 직선 $line 의 교점은?',
      correct: ans,
      distractors: bad,
      expl: '직선을 원에 대입해 이차를 푼다 → $ans.',
      extras: diagram,
    );
  }

  static MathProblem? _d45Touch(Random rng, int i) {
    final a = [1, 2, 3][rng.nextInt(3)];
    final r = [2, 3, 4][rng.nextInt(3)];
    final x = a + r;
    return _fill(
      q: '원 (x−$a)²+y²=${r * r} 과 직선 x=$x 의 교점의 y좌표는?',
      a: '0',
      expl: 'd=r이므로 접점. ($x−$a)²+y²=${r * r} → y=0.',
      extras: _circLine(
        caption: '접점 x=$x',
        cx: a,
        cy: 0,
        r: r,
        la: 1,
        lb: 0,
        lc: -x,
        relation: 'one',
      ),
    );
  }

  static MathProblem? _d45Reverse(Random rng, int i) {
    final r = [2, 3, 4, 5, 6][rng.nextInt(5)];
    return _fill(
      q: '원 x²+y²=${r * r} 과 직선 y=k 가 한 점에서 만날 때 |k|는?',
      a: '$r',
      expl: '접하면 |k|=r=$r.',
      extras: _circLine(
        caption: '|k|=$r',
        cx: 0,
        cy: 0,
        r: r,
        la: 0,
        lb: 1,
        lc: -r,
        relation: 'one',
      ),
    );
  }

  static MathProblem? _d46Judge(Random rng, int i) {
    final specs = <(int, int, int, String, String)>[
      (5, 3, 2, 'δ=r₁+r₂', 'ext'),
      (6, 4, 2, 'δ=r₁+r₂', 'ext'),
      (7, 5, 2, 'δ=r₁+r₂', 'ext'),
      (1, 3, 2, 'δ=|r₁−r₂|', 'int'),
      (2, 5, 3, 'δ=|r₁−r₂|', 'int'),
      (4, 3, 2, '|r₁−r₂|<δ<r₁+r₂', 'two'),
      (5, 4, 2, '|r₁−r₂|<δ<r₁+r₂', 'two'),
      (8, 3, 2, 'δ>r₁+r₂', 'sep'),
      (10, 4, 3, 'δ>r₁+r₂', 'sep'),
      (1, 5, 2, 'δ<|r₁−r₂|', 'in'),
    ];
    final (d, r1, r2, ans, rel) = specs[rng.nextInt(specs.length)];
    return _mc(
      stem: '중심 거리 δ=$d, 반지름 $r1, $r2 인 두 원의 위치는?',
      correct: ans,
      distractors: [
        'δ=r₁+r₂',
        'δ=|r₁−r₂|',
        '|r₁−r₂|<δ<r₁+r₂',
        'δ>r₁+r₂',
        'δ<|r₁−r₂|',
      ].where((s) => s != ans).take(3).toList(),
      expl: '합=${r1 + r2}, 차=${(r1 - r2).abs()} → $ans.',
      extras: _twoCirc(
        relation: rel,
        caption: ans,
        sides: ['0', '0', '$r1', '$d', '0', '$r2'],
      ),
    );
  }

  static MathProblem? _d46Reverse(Random rng, int i) {
    final r1 = [3, 4, 5, 6][rng.nextInt(4)];
    final r2 = [1, 2, 3][rng.nextInt(3)];
    if (r2 >= r1) return null;
    final ext = rng.nextBool();
    if (ext) {
      return _fill(
        q: '반지름 $r1, $r2 인 두 원이 외접할 때 중심 거리 δ는?',
        a: '${r1 + r2}',
        expl: '외접 → δ=r₁+r₂=${r1 + r2}.',
        extras: _twoCirc(
          relation: 'ext',
          caption: 'δ=${r1 + r2}',
          sides: ['0', '0', '$r1', '${r1 + r2}', '0', '$r2'],
        ),
      );
    }
    return _fill(
      q: '반지름 $r1, $r2 인 두 원이 내접할 때 중심 거리 δ는?',
      a: '${r1 - r2}',
      expl: '내접 → δ=|r₁−r₂|=${r1 - r2}.',
      extras: _twoCirc(
        relation: 'int',
        caption: 'δ=${r1 - r2}',
        sides: ['0', '0', '$r1', '${r1 - r2}', '0', '$r2'],
      ),
    );
  }

  static MathProblem? _d46Two(Random rng, int i) {
    return _mc(
      stem: 'C₁(0,0) r=3, C₂(4,0) r=2 인 두 원의 위치는?',
      correct: '|r₁−r₂|<δ<r₁+r₂',
      distractors: const ['δ=r₁+r₂', 'δ=|r₁−r₂|', 'δ>r₁+r₂'],
      expl: 'δ=4, 합=5, 차=1 → 두 점.',
      extras: _twoCirc(
        relation: 'two',
        caption: 'δ=4',
        sides: const ['0', '0', '3', '4', '0', '2'],
      ),
    );
  }

  static MathProblem? _d46Inner(Random rng, int i) {
    final r1 = 5;
    final r2 = 2;
    final d = 2; // |5-2|=3, 2<3 inner separate
    return _mc(
      stem: '중심 거리 δ=$d, 반지름 $r1, $r2 인 두 원의 위치는?',
      correct: 'δ<|r₁−r₂|',
      distractors: const ['δ=|r₁−r₂|', 'δ=r₁+r₂', '|r₁−r₂|<δ<r₁+r₂'],
      expl: '차=3, δ=2<3 → 내부에서 떨어짐.',
      extras: _twoCirc(
        relation: 'in',
        caption: 'δ=2',
        sides: const ['0', '0', '5', '2', '0', '2'],
      ),
    );
  }

  static MathProblem? _d47X(Random rng, int i) {
    final pack = <(int, int)>[
      (5, 2),
      (5, 4),
      (5, 6),
      (5, 8),
      (4, 2),
      (4, 4),
      (4, 6),
      (6, 4),
      (6, 6),
      (6, 8),
      (6, 10),
    ];
    final (r, h) = pack[rng.nextInt(pack.length)];
    if (h >= 2 * r) return null;
    final mid = h ~/ 2;
    final r2 = r * r;
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=$r2 과 (x−$h)²+y²=$r2 의 교점의 x좌표는?',
        a: '$mid',
        expl: '빼면 ${2 * h}x−${h * h}=0 → x=$mid.',
        extras: _twoCirc(
          relation: 'two',
          caption: 'x=$mid',
          sides: ['0', '0', '$r', '$h', '0', '$r'],
        ),
      );
    }
    return _fill(
      q: '원 x²+y²=$r2 과 x²+(y−$h)²=$r2 의 교점의 y좌표는?',
      a: '$mid',
      expl: '빼면 ${2 * h}y−${h * h}=0 → y=$mid.',
      extras: _twoCirc(
        relation: 'two',
        caption: 'y=$mid',
        sides: ['0', '0', '$r', '0', '$h', '$r'],
      ),
    );
  }

  static MathProblem? _d47Pts(Random rng, int i) {
    final pack = <(String, String, String, List<String>, List<String>)>[
      (
        'x²+y²=25 과 (x−6)²+y²=25',
        '(3, 4), (3, −4)',
        '빼면 x=3, 9+y²=25 → y=±4.',
        ['(3, 5), (3, −5)', '(0, 5), (6, 5)', '(4, 3), (−4, 3)'],
        ['0', '0', '5', '6', '0', '5'],
      ),
      (
        'x²+y²=25 과 x²+(y−6)²=25',
        '(4, 3), (−4, 3)',
        '빼면 y=3, x²+9=25 → x=±4.',
        ['(3, 4), (−3, 4)', '(0, 5), (0, 6)', '(5, 3), (−5, 3)'],
        ['0', '0', '5', '0', '6', '5'],
      ),
      (
        'x²+y²=25 과 (x−8)²+y²=25',
        '(4, 3), (4, −3)',
        '빼면 x=4, 16+y²=25 → y=±3.',
        ['(4, 5), (4, −5)', '(3, 4), (3, −4)', '(8, 0), (0, 5)'],
        ['0', '0', '5', '8', '0', '5'],
      ),
    ];
    final (stem, ans, expl, bad, sides) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '원 $stem 의 교점은?',
      correct: ans,
      distractors: bad,
      expl: expl,
      extras: _twoCirc(relation: 'two', caption: ans, sides: sides),
    );
  }

  static MathProblem? _d47Reverse(Random rng, int i) {
    final x = [2, 3, 4, 5][rng.nextInt(4)];
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=25 과 (x−h)²+y²=25 의 교점의 x좌표가 $x 일 때 h는? (h>0)',
        a: '${2 * x}',
        expl: '같은 r이면 공통현이 중점. h=2·$x=${2 * x}.',
      extras: _twoCirc(
        relation: 'two',
        caption: 'x=$x',
        sides: ['0', '0', '5', '${2 * x}', '0', '5'],
      ),
      );
    }
    return _fill(
      q: '원 x²+y²=25 과 x²+(y−h)²=25 의 교점의 y좌표가 $x 일 때 h는? (h>0)',
      a: '${2 * x}',
      expl: '같은 r이면 공통현이 중점. h=2·$x=${2 * x}.',
      extras: _twoCirc(
        relation: 'two',
        caption: 'y=$x',
        sides: ['0', '0', '5', '0', '${2 * x}', '5'],
      ),
    );
  }

  static MathProblem? _d48Axis(Random rng, int i) {
    final pack = <(int, int)>[(4, 5), (6, 5), (8, 5), (10, 6), (6, 4), (8, 6)];
    final (h, r) = pack[rng.nextInt(pack.length)];
    final mid = h ~/ 2;
    final r2 = r * r;
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=$r2 과 (x−$h)²+y²=$r2 의 공통현의 x좌표는?',
        a: '$mid',
        expl: '빼면 ${2 * h}x−${h * h}=0 → x=$mid.',
        extras: _twoCirc(
          relation: 'chord',
          caption: 'x=$mid',
          sides: ['0', '0', '$r', '$h', '0', '$r', '1', '0', '-$mid'],
        ),
      );
    }
    return _fill(
      q: '원 x²+y²=$r2 과 x²+(y−$h)²=$r2 의 공통현의 y좌표는?',
      a: '$mid',
      expl: '빼면 ${2 * h}y−${h * h}=0 → y=$mid.',
      extras: _twoCirc(
        relation: 'chord',
        caption: 'y=$mid',
        sides: ['0', '0', '$r', '0', '$h', '$r', '0', '1', '-$mid'],
      ),
    );
  }

  static MathProblem? _d48Eq(Random rng, int i) {
    final pack = <(String, String, String, List<String>, List<String>)>[
      (
        'x²+y²=25 과 (x−6)²+y²=25',
        'x=3',
        '빼면 x=3.',
        ['x=0', 'x=6', 'y=3'],
        ['0', '0', '5', '6', '0', '5', '1', '0', '-3'],
      ),
      (
        'x²+y²=25 과 x²+(y−4)²=9',
        'y=4',
        '빼면 y=4.',
        ['y=0', 'x=4', 'y=5'],
        ['0', '0', '5', '0', '4', '3', '0', '1', '-4'],
      ),
      (
        'x²+y²=5 과 (x−2)²+(y−2)²=5',
        'x+y-2=0',
        '빼면 x+y=2.',
        ['x-y=0', 'x+y=0', '2x+y=2'],
        ['0', '0', '2.236', '2', '2', '2.236', '1', '1', '-2'],
      ),
      (
        'x²+y²+2x−4y−4=0 과 x²+y²−4x+2y−4=0',
        'x-y=0',
        '빼면 6x−6y=0 → x−y=0.',
        ['x+y=0', 'x-y=1', 'y=0'],
        ['-1', '2', '3', '2', '-1', '3', '1', '-1', '0'],
      ),
      (
        'x²+y²−2x−4y−4=0 과 x²+y²−8x−4y+11=0',
        '2x-5=0',
        '빼면 6x−15=0 → 2x−5=0.',
        ['x=1', 'y=2', '2x-5=1'],
        ['1', '2', '3', '4', '2', '3', '2', '0', '-5'],
      ),
      (
        'x²+y²=10 과 (x−4)²+y²=10',
        'x=2',
        '빼면 x=2.',
        ['x=0', 'x=4', 'y=2'],
        ['0', '0', '3.162', '4', '0', '3.162', '1', '0', '-2'],
      ),
    ];
    final (stem, ans, expl, bad, sides) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '두 원 $stem 의 공통현의 방정식은?',
      correct: ans,
      distractors: bad,
      expl: expl,
      extras: _twoCirc(relation: 'chord', caption: ans, sides: sides),
    );
  }

  static MathProblem? _d48Reverse(Random rng, int i) {
    final k = [2, 3, 4, 5][rng.nextInt(4)];
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=25 과 (x−h)²+y²=25 의 공통현이 x=$k 일 때 h는? (h>0)',
        a: '${2 * k}',
        expl: '같은 r이면 공통현이 중점. h=2·$k=${2 * k}.',
        extras: _twoCirc(
          relation: 'chord',
          caption: 'x=$k',
          sides: ['0', '0', '5', '${2 * k}', '0', '5', '1', '0', '-$k'],
        ),
      );
    }
    return _fill(
      q: '원 x²+y²=25 과 x²+(y−h)²=25 의 공통현이 y=$k 일 때 h는? (h>0)',
      a: '${2 * k}',
      expl: '같은 r이면 공통현이 중점. h=2·$k=${2 * k}.',
      extras: _twoCirc(
        relation: 'chord',
        caption: 'y=$k',
        sides: ['0', '0', '5', '0', '${2 * k}', '5', '0', '1', '-$k'],
      ),
    );
  }

  static MathProblem? _d48Exp(Random rng, int i) {
    final pack = <(String, String, int, bool)>[
      ('x²+y²−6x=0', 'x²+y²−2x−8=0', 2, false),
      ('x²+y²−8x=0', 'x²+y²−4x−12=0', 3, false),
      ('x²+y²−10x=0', 'x²+y²−2x−24=0', 3, false),
      ('x²+y²−6y=0', 'x²+y²−2y−8=0', 2, true),
    ];
    final (c1, c2, mid, askY) = pack[rng.nextInt(pack.length)];
    if (askY) {
      return _fill(
        q: '두 원 $c1 과 $c2 의 공통현의 y좌표는?',
        a: '$mid',
        expl: '전개형을 빼면 y=$mid.',
      );
    }
    return _fill(
      q: '두 원 $c1 과 $c2 의 공통현의 x좌표는?',
      a: '$mid',
      expl: '전개형을 빼면 x=$mid.',
    );
  }

  static MathProblem? _d72Len(Random rng, int i) {
    final cases = [
      (5, 13, 12),
      (3, 5, 4),
      (8, 17, 15),
      (9, 15, 12),
      (6, 10, 8),
      (4, 5, 3),
      (7, 25, 24),
      (12, 13, 5),
    ];
    final (r, d, len) = cases[rng.nextInt(cases.length)];
    return _fill(
      q: '원 x²+y²=${r * r} 밖의 점 (0, $d)에서 접선의 길이는?',
      a: '$len',
      expl: '√($d²−$r²)=√${d * d - r * r}=$len.',
      extras: _circ(type: 'standard', caption: 'PT=$len', cx: 0, cy: 0, r: r),
    );
  }

  static MathProblem? _d72Rev(Random rng, int i) {
    final cases = [
      (5, 12, 13),
      (3, 4, 5),
      (8, 15, 17),
      (6, 8, 10),
      (9, 12, 15),
    ];
    final (r, len, d) = cases[rng.nextInt(cases.length)];
    return _fill(
      q: '반지름 $r, 접선 길이 $len일 때 중심에서 외부 점까지 거리는?',
      a: '$d',
      expl: 'd²=$len²+$r²=${len * len + r * r} → d=$d.',
    );
  }

  static MathProblem? _d72Off(Random rng, int i) {
    final pack = <(String, String, String)>[
      ('(x−1)²+(y−2)²=4', '(1, 6)', '2√3'),
      ('(x−2)²+(y−1)²=9', '(2, 6)', '4'),
      ('(x−3)²+y²=25', '(3, 13)', '12'),
      ('x²+(y−1)²=4', '(0, 6)', '√21'),
    ];
    final (circle, pt, ans) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '원 $circle 밖의 점 $pt에서 접선의 길이는?',
      a: ans,
      expl: 'PT=√(d²−r²)=$ans.',
    );
  }

  static MathProblem? _d72Sq(Random rng, int i) {
    final r = [3, 4, 5, 6][rng.nextInt(4)];
    final d = r + 2 + rng.nextInt(4);
    final sq = d * d - r * r;
    return _fill(
      q: '원 x²+y²=${r * r} 밖의 점 (0, $d)에서 접선 길이의 제곱은?',
      a: '$sq',
      expl: 'd²−r²=$sq.',
    );
  }

  static int _tangentCount(int d, int r1, int r2) {
    final sum = r1 + r2;
    final diff = (r1 - r2).abs();
    if (d > sum) return 4;
    if (d == sum) return 3;
    if (d > diff) return 2;
    if (d == diff) return 1;
    return 0;
  }

  static MathProblem? _d73Count(Random rng, int i) {
    final specs = <(int, int, int)>[
      (8, 3, 2),
      (9, 4, 3),
      (10, 4, 2),
      (7, 3, 1),
      (5, 3, 2),
      (6, 4, 2),
      (7, 5, 2),
      (4, 3, 2),
      (5, 4, 2),
      (3, 4, 2),
      (1, 3, 2),
      (2, 5, 3),
      (1, 5, 2),
      (2, 6, 3),
    ];
    final (d, r1, r2) = specs[rng.nextInt(specs.length)];
    final n = _tangentCount(d, r1, r2);
    final rel = n == 4
        ? 'sep'
        : n == 3
        ? 'ext'
        : n == 2
        ? 'two'
        : n == 1
        ? 'int'
        : 'in';
    return _fill(
      q: '중심 거리 δ=$d, 반지름 $r1, $r2 인 두 원의 공통접선 개수는?',
      a: '$n',
      expl: '합=${r1 + r2}, 차=${(r1 - r2).abs()} → 개수 $n.',
      extras: _twoCirc(
        relation: rel,
        caption: '접선 $n',
        sides: ['0', '0', '$r1', '$d', '0', '$r2'],
      ),
    );
  }

  static MathProblem? _d73Name(Random rng, int i) {
    final specs = <(String, int)>[
      ('외부에서 떨어져 있을', 4),
      ('외접할', 3),
      ('서로 다른 두 점에서 만날', 2),
      ('내접할', 1),
      ('한 원이 다른 원 안에 있고 만나지 않을', 0),
    ];
    final (name, n) = specs[rng.nextInt(specs.length)];
    return _fill(
      q: '두 원이 $name 때 공통접선의 개수는?',
      a: '$n',
      expl: '$name 때 개수는 $n.',
    );
  }

  static MathProblem? _d73RevPos(Random rng, int i) {
    final specs = <(int, String)>[
      (4, 'δ>r₁+r₂'),
      (3, 'δ=r₁+r₂'),
      (2, '|r₁−r₂|<δ<r₁+r₂'),
      (1, 'δ=|r₁−r₂|'),
      (0, 'δ<|r₁−r₂|'),
    ];
    final (n, ans) = specs[rng.nextInt(specs.length)];
    return _mc(
      stem: '두 원의 공통접선이 $n 개일 때 위치는?',
      correct: ans,
      distractors: [
        'δ>r₁+r₂',
        'δ=r₁+r₂',
        '|r₁−r₂|<δ<r₁+r₂',
        'δ=|r₁−r₂|',
        'δ<|r₁−r₂|',
      ].where((s) => s != ans).take(3).toList(),
      expl: '개수 $n → $ans.',
    );
  }

  static MathProblem? _d73RevDelta(Random rng, int i) {
    final r1 = [3, 4, 5, 6][rng.nextInt(4)];
    final r2 = [1, 2, 3][rng.nextInt(3)];
    if (r2 >= r1) return null;
    final ext = rng.nextBool();
    if (ext) {
      return _fill(
        q: '반지름 $r1, $r2 인 두 원의 공통접선이 3개일 때 중심 거리 δ는?',
        a: '${r1 + r2}',
        expl: '3개 = 외접 → δ=r₁+r₂=${r1 + r2}.',
      );
    }
    return _fill(
      q: '반지름 $r1, $r2 인 두 원의 공통접선이 1개일 때 중심 거리 δ는?',
      a: '${r1 - r2}',
      expl: '1개 = 내접 → δ=|r₁−r₂|=${r1 - r2}.',
    );
  }

  static MathProblem? _d74Axis(Random rng, int i) {
    final pack = <(int, int)>[
      (5, 1),
      (5, 2),
      (5, 3),
      (5, 4),
      (4, 1),
      (4, 2),
      (4, 3),
      (6, 2),
      (6, 4),
    ];
    final (r, k) = pack[rng.nextInt(pack.length)];
    if (k * k >= r * r) return null;
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=${r * r} 에서 중점이 ($k, 0)인 현은 x=?',
        a: '$k',
        expl: '${k}x=${k * k} → x=$k.',
        extras: _circLine(
          caption: 'x=$k',
          cx: 0,
          cy: 0,
          r: r,
          la: 1,
          lb: 0,
          lc: -k,
          relation: 'two',
        ),
      );
    }
    return _fill(
      q: '원 x²+y²=${r * r} 에서 중점이 (0, $k)인 현은 y=?',
      a: '$k',
      expl: '${k}y=${k * k} → y=$k.',
      extras: _circLine(
        caption: 'y=$k',
        cx: 0,
        cy: 0,
        r: r,
        la: 0,
        lb: 1,
        lc: -k,
        relation: 'two',
      ),
    );
  }

  static MathProblem? _d74Eq(Random rng, int i) {
    final pack = <(int, int, int)>[
      (1, 2, 13),
      (2, 1, 25),
      (3, 1, 25),
      (1, 1, 5),
      (2, 2, 13),
      (0, 2, 16),
    ];
    final (x1, y1, r2) = pack[rng.nextInt(pack.length)];
    final rhs = x1 * x1 + y1 * y1;
    if (rhs >= r2) return null;
    final eq = _linEq(x1, y1, rhs);
    return _mc(
      stem: '원 x²+y²=$r2 에서 중점이 ($x1, $y1)인 현의 방정식은?',
      correct: eq,
      distractors: [
        _linEq(x1, y1, r2),
        _linEq(y1 == 0 ? 1 : y1, x1 == 0 ? 1 : x1, rhs),
        _linEq(x1, y1, 0),
      ],
      expl: 'x₁x+y₁y=x₁²+y₁² → $eq.',
      extras: _circLine(
        caption: eq,
        cx: 0,
        cy: 0,
        r: _isSq(r2) ? int.parse(_sqrt(r2)) : 3,
        la: x1,
        lb: y1 == 0 ? 0 : y1,
        lc: -rhs,
        relation: 'two',
      ),
    );
  }

  static MathProblem? _d74Reverse(Random rng, int i) {
    final k = [1, 2, 3, 4][rng.nextInt(4)];
    if (rng.nextBool()) {
      return _fill(
        q: '원 x²+y²=25 의 현 x=$k 의 중점의 x좌표는?',
        a: '$k',
        expl: '원점에서 x=$k 에 수선을 내리면 ($k, 0).',
      );
    }
    return _fill(
      q: '원 x²+y²=25 의 현 y=$k 의 중점의 y좌표는?',
      a: '$k',
      expl: '원점에서 y=$k 에 수선을 내리면 (0, $k).',
    );
  }

  static MathProblem? _d74On(Random rng, int i) {
    final pts = <(int, int, int)>[
      (3, 4, 25),
      (4, 3, 25),
      (5, 0, 25),
      (0, 5, 25),
      (5, 12, 169),
    ];
    final (x1, y1, r2) = pts[rng.nextInt(pts.length)];
    final eq = _linEq(x1, y1, r2);
    return _mc(
      stem: '원 x²+y²=$r2 에서 중점이 ($x1, $y1)인 현의 방정식은?',
      correct: eq,
      distractors: [
        _linEq(x1, y1, 0),
        _linEq(y1 == 0 ? 1 : y1, x1 == 0 ? 1 : x1, r2),
        _linEq(x1, y1 == 0 ? 1 : -y1, r2),
      ],
      expl: '중점이 원 위 → x₁x+y₁y=r² → $eq (접선).',
    );
  }

  static MathProblem? _d50Coord(Random rng, int i) {
    final pack = <(int, int, int, int)>[
      (2, -1, 3, 4),
      (2, -1, 3, -2),
      (-3, 4, 4, -3),
      (0, 0, 2, -1),
      (1, 2, -3, 1),
      (5, -2, -2, 3),
      (-4, -1, 6, 2),
      (3, 3, -1, -4),
      (4, 0, -2, 5),
      (-2, 5, 3, -1),
    ];
    final (x, y, p, q) = pack[rng.nextInt(pack.length)];
    if (rng.nextBool()) {
      return _fill(
        q: '점 ($x, $y)를 x축 방향으로 $p, y축 방향으로 $q 만큼 평행이동한 점의 x좌표는?',
        a: '${x + p}',
        expl: 'x′=x+p=$x+$p=${x + p}.',
        extras: _coord(
          type: 'distance',
          hi: 'P′',
          caption: '($x,$y)→(${x + p},${y + q})',
          coords: ['$x', '$y', '${x + p}', '${y + q}', '', '', '', ''],
        ),
      );
    }
    return _fill(
      q: '점 ($x, $y)를 x축 방향으로 $p, y축 방향으로 $q 만큼 평행이동한 점의 y좌표는?',
      a: '${y + q}',
      expl: 'y′=y+q=$y+$q=${y + q}.',
      extras: _coord(
        type: 'distance',
        hi: 'P′',
        caption: '($x,$y)→(${x + p},${y + q})',
        coords: ['$x', '$y', '${x + p}', '${y + q}', '', '', '', ''],
      ),
    );
  }

  static MathProblem? _d50Reverse(Random rng, int i) {
    final pack = <(int, int, int, int)>[
      (-3, 4, 1, 1),
      (2, -1, 5, 3),
      (0, 0, 2, -1),
      (1, 2, -2, 5),
      (4, -3, 1, 2),
      (-5, 1, -1, -2),
    ];
    final (x0, y0, x1, y1) = pack[rng.nextInt(pack.length)];
    final p = x1 - x0;
    final q = y1 - y0;
    if (rng.nextBool()) {
      return _fill(
        q: '점 ($x0, $y0)를 점 ($x1, $y1)로 보내는 평행이동의 x 이동량 p는?',
        a: '$p',
        expl: 'p=$x1−($x0)=$p.',
      );
    }
    return _fill(
      q: '점 ($x0, $y0)를 점 ($x1, $y1)로 보내는 평행이동의 y 이동량 q는?',
      a: '$q',
      expl: 'q=$y1−($y0)=$q.',
    );
  }

  static MathProblem? _d50Circ(Random rng, int i) {
    final pack = <(int, int, int, int, int, bool)>[
      (0, 0, 4, 3, 4, true),
      (2, -1, 3, 3, -1, true),
      (-1, 2, 2, 2, -3, false),
      (4, 1, 3, -2, 3, false),
      (1, -2, 5, 1, 2, true),
      (3, 0, 2, -4, 1, false),
    ];
    final (a, b, r, p, q, askX) = pack[rng.nextInt(pack.length)];
    final nx = a + p;
    final ny = b + q;
    final circ = _circle(a, b, r * r);
    if (rng.nextBool()) {
      return _fill(
        q: '원 $circ 를 ($p, $q)만큼 평행이동한 원의 반지름은?',
        a: '$r',
        expl: '평행이동은 r을 바꾸지 않음 → r=$r.',
        extras: _circ(type: 'standard', caption: 'r=$r', cx: nx, cy: ny, r: r),
      );
    }
    if (askX) {
      return _fill(
        q: '원 $circ 를 ($p, $q)만큼 평행이동한 중심의 x좌표는?',
        a: '$nx',
        expl: '중심 ($a, $b) → ($nx, $ny).',
        extras: _circ(
          type: 'standard',
          caption: '중심 x=$nx',
          cx: nx,
          cy: ny,
          r: r,
        ),
      );
    }
    return _fill(
      q: '원 $circ 를 ($p, $q)만큼 평행이동한 중심의 y좌표는?',
      a: '$ny',
      expl: '중심 ($a, $b) → ($nx, $ny).',
      extras: _circ(
        type: 'standard',
        caption: '중심 y=$ny',
        cx: nx,
        cy: ny,
        r: r,
      ),
    );
  }

  static MathProblem? _d50Eq(Random rng, int i) {
    final pack = <(String, String, String, List<String>)>[
      (
        '원 x²+y²=4 를 x축 방향으로 1, y축 방향으로 −2만큼 평행이동한 원의 방정식은?',
        '(x−1)²+(y+2)²=4',
        '중심 (0,0)→(1,−2), r=2.',
        ['(x+1)²+(y−2)²=4', '(x−1)²+(y−2)²=4', '(x−1)²+(y+2)²=2'],
      ),
      (
        '원 (x−2)²+(y+1)²=9 를 (3, −1)만큼 평행이동한 원의 방정식은?',
        '(x−5)²+(y+2)²=9',
        '중심 (2,−1)→(5,−2).',
        ['(x+1)²+(y−2)²=9', '(x−5)²+(y−2)²=9', '(x−2)²+(y+1)²=9'],
      ),
      (
        'y=x² 을 x축 방향으로 2, y축 방향으로 3만큼 평행이동한 식은?',
        'y=(x−2)²+3',
        'y=f(x−p)+q.',
        ['y=(x+2)²+3', 'y=(x−2)²−3', 'y=x²+2x+3'],
      ),
      (
        'y=|x| 를 y축 방향으로 −3만큼 평행이동한 식은?',
        'y=|x|−3',
        'p=0, q=−3.',
        ['y=|x−3|', 'y=|x|+3', 'y=−|x|−3'],
      ),
      (
        '함수 y=f(x)의 그래프를 왼쪽으로 3만큼 평행이동한 식은?',
        'y=f(x+3)',
        '왼쪽 = p=−3 → y=f(x+3).',
        ['y=f(x−3)', 'y=f(x)+3', 'y=f(3x)'],
      ),
      (
        '직선 y=2x+1 을 x축 방향으로 1만큼 평행이동한 식은?',
        'y=2(x−1)+1',
        'y=f(x−1).',
        ['y=2(x+1)+1', 'y=2x+2', 'x=2y+1'],
      ),
    ];
    final (stem, ans, expl, bad) = pack[rng.nextInt(pack.length)];
    return _mc(stem: stem, correct: ans, distractors: bad, expl: expl);
  }

  static (int, int) _reflect(int x, int y, String kind) {
    return switch (kind) {
      'x축' => (x, -y),
      'y축' => (-x, y),
      '원점' => (-x, -y),
      _ => (y, x),
    };
  }

  static MathProblem? _d51Coord(Random rng, int i) {
    final pts = <(int, int)>[
      (3, -2),
      (-4, 5),
      (2, -3),
      (1, 4),
      (5, -1),
      (-3, 2),
      (4, 1),
      (-2, -5),
    ];
    final kinds = ['x축', 'y축', '원점', 'y=x'];
    final (x, y) = pts[rng.nextInt(pts.length)];
    final kind = kinds[rng.nextInt(kinds.length)];
    final (nx, ny) = _reflect(x, y, kind);
    if (rng.nextBool()) {
      return _fill(
        q: '점 ($x, $y)를 $kind 에 대하여 대칭이동한 점의 x좌표는?',
        a: '$nx',
        expl: '$kind: ($x, $y) → ($nx, $ny).',
        extras: _coord(
          type: 'distance',
          hi: 'P′',
          caption: '$kind',
          coords: ['$x', '$y', '$nx', '$ny', '', '', '', ''],
        ),
      );
    }
    return _fill(
      q: '점 ($x, $y)를 $kind 에 대하여 대칭이동한 점의 y좌표는?',
      a: '$ny',
      expl: '$kind: ($x, $y) → ($nx, $ny).',
      extras: _coord(
        type: 'distance',
        hi: 'P′',
        caption: '$kind',
        coords: ['$x', '$y', '$nx', '$ny', '', '', '', ''],
      ),
    );
  }

  static MathProblem? _d51Reverse(Random rng, int i) {
    final pts = <(int, int)>[
      (3, 2),
      (4, -1),
      (-2, 5),
      (1, -3),
      (0, 4),
      (-5, 2),
    ];
    final (nx, ny) = pts[rng.nextInt(pts.length)];
    final kinds = ['x축', 'y축', '원점', 'y=x'];
    final kind = kinds[rng.nextInt(kinds.length)];
    final (x, y) = _reflect(nx, ny, kind);
    if (kind == 'x축' || rng.nextBool()) {
      return _fill(
        q: '$kind 대칭 결과가 ($nx, $ny)일 때 원래 점의 y좌표는?',
        a: '$y',
        expl: '$kind를 한 번 더 하면 원래 점 ($x, $y).',
      );
    }
    return _fill(
      q: '$kind 대칭 결과가 ($nx, $ny)일 때 원래 점의 x좌표는?',
      a: '$x',
      expl: '$kind를 한 번 더 하면 원래 점 ($x, $y).',
    );
  }

  static MathProblem? _d51Eq(Random rng, int i) {
    final pack = <(String, String, String, List<String>)>[
      (
        '원 (x−2)²+(y−1)²=4 를 x축에 대하여 대칭이동한 원의 방정식은?',
        '(x−2)²+(y+1)²=4',
        '중심 (2,1)→(2,−1).',
        ['(x+2)²+(y−1)²=4', '(x−2)²+(y−1)²=4', '(x+2)²+(y+1)²=4'],
      ),
      (
        '원 x²+y²=9 를 y축에 대하여 대칭이동한 원의 방정식은?',
        'x²+y²=9',
        '중심 (0,0)은 그대로, r=3.',
        ['(x+3)²+y²=9', 'x²+(y−3)²=9', '(−x)²+y²=9'],
      ),
      (
        '직선 y=2x−1 을 원점에 대하여 대칭이동한 식은?',
        'y=2x+1',
        'y=−f(−x) → y=2x+1.',
        ['y=−2x−1', 'y=−2x+1', 'y=2x−1'],
      ),
      (
        'y=x²+1 을 x축에 대하여 대칭이동한 식은?',
        'y=−(x²+1)',
        'y=−f(x).',
        ['y=−x²+1', 'y=(−x)²+1', 'y=x²−1'],
      ),
      (
        '점 (a, b)를 원점에 대하여 대칭이동한 점은?',
        '(−a, −b)',
        '원점: 부호가 둘 다 바뀜.',
        ['(a, −b)', '(−a, b)', '(b, a)'],
      ),
    ];
    final (stem, ans, expl, bad) = pack[rng.nextInt(pack.length)];
    return _mc(stem: stem, correct: ans, distractors: bad, expl: expl);
  }

  static MathProblem? _d51R(Random rng, int i) {
    final pack = <(int, int, int, String)>[
      (3, 1, 2, 'x축'),
      (2, -1, 4, 'y축'),
      (1, 2, 3, '원점'),
      (4, 0, 5, 'y=x'),
      (-2, 3, 1, 'x축'),
      (0, 5, 2, '원점'),
    ];
    final (a, b, r, kind) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '원 ${_circle(a, b, r * r)} 를 $kind 에 대하여 대칭이동한 원의 반지름은?',
      a: '$r',
      expl: '대칭이동은 r을 바꾸지 않음 → r=$r.',
    );
  }

  static MathProblem? _d60Compose(Random rng, int i) {
    final pack = <(int, int, String, int, int)>[
      (-1, 4, '원점', 2, 0),
      (1, 0, 'x축', 0, 2),
      (2, 3, 'y축', 1, -1),
      (3, -1, 'y=x', 2, 0),
      (4, 1, 'x축', -3, 2),
      (0, 5, '원점', 3, 1),
      (-2, -2, 'y축', 0, 4),
      (5, 2, 'y=x', -1, -3),
      (3, 4, 'x축', 2, -1),
      (-4, 1, '원점', 1, 2),
    ];
    final (x, y, kind, p, q) = pack[rng.nextInt(pack.length)];
    final (mx, my) = _reflect(x, y, kind);
    final nx = mx + p;
    final ny = my + q;
    if (rng.nextBool()) {
      return _fill(
        q: '점 ($x, $y)를 $kind 대칭한 뒤 ($p, $q)만큼 평행이동한 점의 x좌표는?',
        a: '$nx',
        expl: '$kind → ($mx, $my), 평행 → ($nx, $ny).',
      );
    }
    return _fill(
      q: '점 ($x, $y)를 $kind 대칭한 뒤 ($p, $q)만큼 평행이동한 점의 y좌표는?',
      a: '$ny',
      expl: '$kind → ($mx, $my), 평행 → ($nx, $ny).',
    );
  }

  static MathProblem? _d60Order(Random rng, int i) {
    final pack = <(int, int, int, int)>[
      (1, 0, 0, 2),
      (2, 1, 0, 2),
      (2, 3, 0, 1),
      (3, 1, 2, 0),
      (-1, 2, 0, 3),
      (4, -1, -2, 0),
    ];
    final (x, y, p, q) = pack[rng.nextInt(pack.length)];
    final firstRef = rng.nextBool();
    if (firstRef) {
      final ny = -y + q;
      return _fill(
        q: '점 ($x, $y)를 먼저 x축 대칭한 뒤 ($p, $q)만큼 평행이동한 점의 y좌표는?',
        a: '$ny',
        expl: 'x축 → ($x, ${-y}), 평행 → (${x + p}, $ny).',
      );
    }
    final ny = -(y + q);
    return _fill(
      q: '점 ($x, $y)를 먼저 ($p, $q)만큼 평행이동한 뒤 x축 대칭한 점의 y좌표는?',
      a: '$ny',
      expl: '평행 → (${x + p}, ${y + q}), x축 → (${x + p}, $ny).',
    );
  }

  static MathProblem? _d60Circ(Random rng, int i) {
    final pack = <(int, int, int, String, int, int)>[
      (2, 1, 3, 'y축', 3, -4),
      (1, -2, 2, 'x축', 3, -1),
      (3, 0, 4, '원점', 1, 2),
      (4, 2, 1, 'y=x', -1, 0),
      (-1, 3, 5, 'y축', 2, 1),
    ];
    final (a, b, r, kind, p, q) = pack[rng.nextInt(pack.length)];
    final (mx, my) = _reflect(a, b, kind);
    final nx = mx + p;
    final ny = my + q;
    final circ = _circle(a, b, r * r);
    if (rng.nextBool()) {
      return _fill(
        q: '원 $circ 를 $kind 대칭한 뒤 ($p, $q)만큼 평행이동한 중심의 x좌표는?',
        a: '$nx',
        expl: '중심 ($a,$b) → ($mx,$my) → ($nx,$ny).',
        extras: _circ(
          type: 'standard',
          caption: '중심 ($nx,$ny)',
          cx: nx,
          cy: ny,
          r: r,
        ),
      );
    }
    return _fill(
      q: '원 $circ 를 $kind 대칭한 뒤 ($p, $q)만큼 평행이동한 반지름은?',
      a: '$r',
      expl: '이동은 r을 바꾸지 않음 → r=$r.',
    );
  }

  static MathProblem? _d60Mc(Random rng, int i) {
    final pack = <(String, String, String, List<String>)>[
      (
        '점 (−1, 4)를 원점에 대하여 대칭이동한 뒤 x축 방향으로 2만큼 평행이동한 점은?',
        '(3, −4)',
        '원점 (1,−4), 평행 (3,−4).',
        ['(1, −4)', '(−3, −4)', '(3, 4)'],
      ),
      (
        '직선 y=2x−1 을 y축에 대하여 대칭이동한 직선의 방정식은?',
        'y=−2x−1',
        'x를 −x로: y=2(−x)−1.',
        ['y=2x+1', 'y=−2x+1', 'y=2x−1'],
      ),
      (
        '원 (x−1)²+(y+2)²=4 를 x축 방향으로 3, y축 방향으로 −1 평행이동한 원의 중심은?',
        '(4, −3)',
        '중심 (1,−2)→(4,−3).',
        ['(1, −2)', '(4, −1)', '(3, −1)'],
      ),
      (
        '원 (x−2)²+(y−1)²=9 를 y축 대칭한 뒤 (3, −4)만큼 평행이동한 원의 방정식은?',
        '(x−1)²+(y+3)²=9',
        '중심 (2,1)→(−2,1)→(1,−3).',
        ['(x+1)²+(y−3)²=9', '(x−5)²+(y+3)²=9', '(x−1)²+(y−3)²=9'],
      ),
      (
        '점 (2, 3)를 y축 대칭 후 x축 대칭한 점은?',
        '(−2, −3)',
        'y축 (−2,3), x축 (−2,−3) = 원점 대칭.',
        ['(2, −3)', '(−2, 3)', '(3, 2)'],
      ),
    ];
    final (stem, ans, expl, bad) = pack[rng.nextInt(pack.length)];
    return _mc(stem: stem, correct: ans, distractors: bad, expl: expl);
  }

  static String _linEq(int a, int b, int c) {
    // ax+by=c
    final g = _gcd(_gcd(a.abs(), b.abs()), c.abs());
    if (g > 1) {
      a ~/= g;
      b ~/= g;
      c ~/= g;
    }
    if (a == 0 && b != 0) {
      if (c % b == 0) return 'y=${c ~/ b}';
      return '${b}y=$c';
    }
    if (b == 0 && a != 0) {
      if (c % a == 0) return 'x=${c ~/ a}';
      return '${a}x=$c';
    }
    final xs = a == 1
        ? 'x'
        : a == -1
        ? '-x'
        : '${a}x';
    String ys;
    if (b == 1) {
      ys = '+y';
    } else if (b == -1) {
      ys = '-y';
    } else if (b > 0) {
      ys = '+${b}y';
    } else {
      ys = '${b}y';
    }
    return '$xs$ys=$c';
  }

  static MathProblem? _d49OnCircle(Random rng, int i) {
    final pts = <(int, int, int)>[
      (3, 4, 25),
      (4, 3, 25),
      (-3, 4, 25),
      (5, 12, 169),
      (8, 15, 289),
      (0, 5, 25),
      (5, 0, 25),
      (2, 3, 13),
      (1, 2, 5),
      (6, 8, 100),
    ];
    final (x1, y1, r2) = pts[rng.nextInt(pts.length)];
    final eq = _linEq(x1, y1, r2);
    final r = _isSq(r2) ? int.parse(_sqrt(r2)) : 5;
    return _mc(
      stem: '【원 위】 원 x²+y²=$r2 위의 점 (${x1}, ${y1})에서의 접선의 방정식은?',
      correct: eq,
      distractors: [
        _linEq(x1, y1, 0),
        _linEq(y1, x1, r2),
        _linEq(x1, -y1 == 0 ? 1 : -y1, r2),
        'x+y=${x1 + y1}',
      ],
      expl: '원 위 점이므로 x₁x+y₁y=r² → $eq.',
      extras: _circLine(
        caption: eq,
        cx: 0,
        cy: 0,
        r: r,
        la: x1,
        lb: y1 == 0 ? 0 : y1,
        lc: -r2,
      ),
    );
  }

  static MathProblem? _d49OnCircleOff(Random rng, int i) {
    final pack = <(int, int, int, int)>[
      (1, 2, 3, 4), // r=5, pt (4,6)
      (2, -1, 2, 1), // r²=5, pt (4,0)
      (-1, 3, 4, 0), // r=4, pt (3,3)
      (2, 1, 3, 0), // r=3, pt (5,1)
      (0, 1, 0, 4), // r=4, pt (0,5)
      (3, 0, 0, 5), // r=5, pt (3,5)
    ];
    final (a, b, dx, dy) = pack[rng.nextInt(pack.length)];
    final r2 = dx * dx + dy * dy;
    if (r2 <= 0) return null;
    final x1 = a + dx;
    final y1 = b + dy;
    final rhs = r2 + dx * a + dy * b;
    final eq = _linEq(dx, dy, rhs);
    final circle = _circle(a, b, r2);
    final r = _isSq(r2) ? int.parse(_sqrt(r2)) : 2;
    return _mc(
      stem: '【원 위】【중심≠원점】 원 $circle 위의 점 (${x1}, ${y1})에서의 접선은?',
      correct: eq,
      distractors: [
        _linEq(dx, dy, r2),
        _linEq(x1, y1, r2),
        _linEq(dx, dy, 0),
        'x+y=${x1 + y1}',
      ],
      expl:
          '(x−$a)(${x1}−$a)+(y−$b)(${y1}−$b)=$r2\n'
          '→ $eq.',
      extras: _circLine(
        caption: eq,
        cx: a,
        cy: b,
        r: r,
        la: dx,
        lb: dy,
        lc: -rhs,
      ),
    );
  }

  static MathProblem? _d49External(Random rng, int i) {
    // (r2, p) with integer m or tidy fraction: m² = r²/(p²−r²)
    final cases = <(int, int, String, List<String>)>[
      (9, 5, 'y=±(3/4)(x−5)', ['y=±(4/3)(x−5)', '5x=9', 'y=±(3/4)x']),
      (8, 4, 'y=x−4 또는 y=−x+4', ['y=±2(x−4)', '4x=8', 'y=±x']),
      (16, 5, 'y=±(4/3)(x−5)', ['y=±(3/4)(x−5)', '5x=16', 'y=±4x']),
      (25, 13, 'y=±(5/12)(x−13)', ['y=±(12/5)(x−13)', '13x=25', 'y=±(5/12)x']),
    ];
    final (r2, p, ans, bad) = cases[rng.nextInt(cases.length)];
    final r = _isSq(r2) ? int.parse(_sqrt(r2)) : 3;
    return _mc(
      stem: '【원 밖】 원 x²+y²=$r2 밖의 점 ($p, 0)에서 그은 접선의 방정식은?',
      correct: ans,
      distractors: bad,
      expl:
          'y=m(x−$p) → |−${p}m|/√(m²+1)=${_sqrt(r2)}\n'
          '정리하면 $ans.',
      extras: _circLine(caption: ans, cx: 0, cy: 0, r: r, la: 0, lb: 1, lc: 0),
    );
  }

  static MathProblem? _d49ExternalOff(Random rng, int i) {
    final pack = <(int, int, int, int, String)>[
      (1, 2, 2, 6, 'y−6=±√3(x−1)'),
      (2, 1, 3, 7, 'y−7=±√3(x−2)'),
      (0, 0, 2, 4, 'y−4=±√3 x'),
      (-1, 1, 2, 5, 'y−5=±√3(x+1)'),
    ];
    // vertically above center: d = |py-b|, r given, need d/r = 2 so m=±√3
    final (a, b, r, py, ans) = pack[rng.nextInt(pack.length)];
    if ((py - b).abs() != 2 * r) return null;
    final circle = _circle(a, b, r * r);
    return _mc(
      stem: '【원 밖】【중심≠원점】 원 $circle 밖의 점 ($a, $py)에서 그은 접선은?',
      correct: ans,
      distractors: ['x=$a', 'y=$py±$r', 'y−$b=±√3(x−$a)', 'y−$py=±$r(x−$a)'],
      expl:
          '중심 ($a, $b)와 P($a, $py)가 같은 수직선. d=${(py - b).abs()}, r=$r.\n'
          'y−$py=m(x−$a)에 d=r → m=±√3 → $ans.',
      extras: _circLine(
        caption: ans,
        cx: a,
        cy: b,
        r: r,
        la: 0,
        lb: 1,
        lc: -py,
      ),
    );
  }

  static MathProblem? _d49SlopeM(Random rng, int i) {
    final pack = <(int, int, int, int, int, String, List<String>)>[
      // a,b,r2,mn,md, ans, distractors
      (0, 0, 2, 1, 1, 'y=x±2', ['y=x±√2', 'y=x±1', 'y=x±2√2']),
      (
        0,
        0,
        25,
        3,
        4,
        'y=(3/4)x±(25/4)',
        ['y=(3/4)x±5', 'y=(3/4)x±(5/4)', 'y=(4/3)x±(25/4)'],
      ),
      (1, 1, 2, 1, 1, 'y=x±2', ['y=x±√2', 'y=x−1±2', 'y=x±1']),
      (
        2,
        -1,
        5,
        2,
        1,
        'y=2x 또는 y=2x−10',
        ['y=2x±5', 'y=2x−1±5', 'y=2(x−2)±√5'],
      ),
    ];
    final (a, b, r2, mn, md, ans, bad) = pack[rng.nextInt(pack.length)];
    final circle = _circle(a, b, r2);
    final mLab = md == 1 ? '$mn' : _frac(mn, md);
    return _mc(
      stem: '원 $circle 에 접하고 기울기가 $mLab 인 직선의 방정식은?',
      correct: ans,
      distractors: bad,
      expl:
          'y−($b)=$mLab(x−($a))±${_sqrt(r2)}√(1+${_frac(mn * mn, md * md)})\n'
          '→ $ans.',
      extras: _circ(
        type: 'tangent_m',
        caption: ans,
        cx: a,
        cy: b,
        r: _isSq(r2) ? int.parse(_sqrt(r2)) : 2,
      ),
    );
  }

  static MathProblem? _d49App1(Random rng, int i) {
    final p = rng.nextBool() ? _d49OnCircle(rng, i) : _d49OnCircleOff(rng, i);
    if (p == null) return null;
    // relabel stem
    final q = p.question.replaceFirst('【원 위】', '【응용1】');
    return MathProblem(
      question: q,
      answer: p.answer,
      explanation: '응용1: 공식 하나, 깨끗한 수.\n${p.explanation}',
      geometryExtras: p.geometryExtras,
    );
  }

  static MathProblem? _d49App2(Random rng, int i) {
    if (rng.nextBool()) {
      // m and a point on one tangent
      // x²+y²=8, m=1, point (0,4) → y=x+4
      final pack = <(int, int, int, String, String, List<String>)>[
        (8, 1, 4, '(0, 4)', 'y=x+4', ['y=x−4', 'y=x+2', 'y=−x+4']),
        (2, 1, 2, '(0, 2)', 'y=x+2', ['y=x−2', 'y=x+1', 'y=−x+2']),
        (18, 1, 6, '(0, 6)', 'y=x+6', ['y=x−6', 'y=x+3', 'y=−x+6']),
      ];
      final (r2, m, c, pt, ans, bad) = pack[rng.nextInt(pack.length)];
      return _mc(
        stem: '【응용2】 원 x²+y²=$r2 에 접하고 기울기가 $m 인 직선 중 점 $pt 를 지나는 것은?',
        correct: ans,
        distractors: bad,
        expl:
            '응용2: 두 조건 (m과 점).\n'
            'y=${_mx(m)}±r√(1+m²) → y=${_mx(m)}±$c.\n'
            '$pt 를 지나는 쪽: $ans.',
        extras: _circLine(
          caption: ans,
          cx: 0,
          cy: 0,
          r: _isSq(r2) ? int.parse(_sqrt(r2)) : 3,
          la: m,
          lb: -1,
          lc: c,
        ),
      );
    }
    final p = _d49OnCircleOff(rng, i + 3);
    if (p == null) return null;
    return MathProblem(
      question: p.question.replaceFirst('【원 위】', '【응용2】'),
      answer: p.answer,
      explanation: '응용2: 원 위 + 중심≠원점.\n${p.explanation}',
      geometryExtras: p.geometryExtras,
    );
  }

  static MathProblem? _d49App3(Random rng, int i) {
    final kind = rng.nextInt(3);
    if (kind == 0) {
      // k condition
      final pack = <(int, int, int)>[
        (4, 1, 8),
        (9, 1, 18),
        (16, 3, 160), // m=3, 16(1+9)=160
        (4, 2, 20),
      ];
      final (r2, m, k2) = pack[rng.nextInt(pack.length)];
      return _mc(
        stem: '【응용3】 원 x²+y²=$r2 와 직선 y=${_mx(m)}+k 가 접할 때 k² 의 값은?',
        correct: '$k2',
        distractors: ['$r2', '${r2 + m}', '${k2 + r2}', '${m * m}'],
        expl: '응용3: k 조건. k²=r²(1+m²)=$r2(1+${m * m})=$k2.',
        extras: _circ(
          type: 'tangent_k',
          caption: 'k²=$k2',
          cx: 0,
          cy: 0,
          r: _isSq(r2) ? int.parse(_sqrt(r2)) : 2,
        ),
      );
    }
    if (kind == 1) {
      // 90° pair
      final pack = <(int, int)>[(8, 4), (18, 6), (2, 2)];
      final (r2, p) = pack[rng.nextInt(pack.length)];
      return _mc(
        stem: '【응용3】 원 x²+y²=$r2 밖의 점 ($p, 0)에서 그은 두 접선이 이루는 각은?',
        correct: '90°',
        distractors: const ['45°', '60°', '30°'],
        expl:
            '응용3: 두 접선 사이 각.\n'
            'm=±1 이므로 곱이 −1 → 수직, 90°.',
        extras: _circLine(
          caption: '직각 접선',
          cx: 0,
          cy: 0,
          r: _isSq(r2) ? int.parse(_sqrt(r2)) : 3,
          la: 1,
          lb: -1,
          lc: -p,
        ),
      );
    }
    final pack = <(int, int, int)>[(8, 4, 16), (18, 6, 36), (2, 2, 4)];
    final (r2, p, area) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '【응용3】 원 x²+y²=$r2 밖의 점 ($p, 0)에서 그은 두 접선과 y축으로 둘러싸인 삼각형의 넓이는?',
      correct: '$area',
      distractors: [
        '$p',
        '${2 * p}',
        '${area ~/ 2 == 0 ? area + 4 : area ~/ 2}',
      ],
      expl:
          '응용3: 접선+넓이.\n'
          '접선 y=x−$p, y=−x+$p. y축 교점 (0, ±$p).\n'
          '넓이 (1/2)·${2 * p}·$p=$area.',
      extras: _circLine(
        caption: '넓이 $area',
        cx: 0,
        cy: 0,
        r: _isSq(r2) ? int.parse(_sqrt(r2)) : 3,
        la: 1,
        lb: 1,
        lc: -p,
      ),
    );
  }
}
