import 'dart:math' as math;

/// 그래프 연구소(삼차·사차함수)용 순수 계산 도우미.
///
/// 계수는 모두 "높은 차수부터" 나열한다. 예) y = ax³ + bx² + cx + d → [a, b, c, d].
/// Flutter에 의존하지 않으므로 단위 테스트로 바로 확인할 수 있다.

/// 직접 입력한 계수의 절댓값 한계. 좌표면이 ±8이라 그보다 큰 수는 의미가 없다.
const double graphLabCoefLimit = 20;

/// 입력 문자열을 읽은 결과. 성공이면 [value], 실패하면 안내 문구 [error].
class GraphLabCoefParse {
  const GraphLabCoefParse.ok(double this.value) : error = null;
  const GraphLabCoefParse.fail(String this.error) : value = null;

  final double? value;
  final String? error;

  bool get ok => value != null;
}

/// 정수·소수·분수(예: `2`, `-0.5`, `.25`, `-1/2`, `3/4`)를 읽는다.
///
/// - 유니코드 마이너스(−)와 전각 기호도 받는다.
/// - 분모가 0이면 막는다.
/// - [mustBeNonZero]가 true면 0을 막고 [zeroMessage]를 안내 문구로 돌려준다.
GraphLabCoefParse parseGraphLabCoefficient(
  String raw, {
  bool mustBeNonZero = false,
  String zeroMessage = '이 계수는 0이 될 수 없어요.',
}) {
  var s = raw
      .trim()
      .replaceAll(RegExp(r'[−–—－﹣]'), '-')
      .replaceAll('＋', '+')
      .replaceAll(RegExp(r'[／÷]'), '/')
      .replaceAll(RegExp(r'\s+'), '');
  if (s.startsWith('(') && s.endsWith(')') && s.length > 2) {
    s = s.substring(1, s.length - 1);
  }
  const hint = '숫자나 분수로 입력해 주세요. 예: 2, 0.5, -1/2';
  if (s.isEmpty) return const GraphLabCoefParse.fail(hint);

  const numPat = r'(?:\d+(?:\.\d+)?|\.\d+)';
  final plain = RegExp('^([+-]?)($numPat)\$').firstMatch(s);
  final frac = RegExp('^([+-]?)($numPat)/($numPat)\$').firstMatch(s);

  double value;
  if (plain != null) {
    value = double.parse(plain.group(2)!);
    if (plain.group(1) == '-') value = -value;
  } else if (frac != null) {
    final num = double.parse(frac.group(2)!);
    final den = double.parse(frac.group(3)!);
    if (den.abs() < 1e-12) {
      return const GraphLabCoefParse.fail('분모는 0이 될 수 없어요.');
    }
    value = num / den;
    if (frac.group(1) == '-') value = -value;
  } else if (s.endsWith('/')) {
    return const GraphLabCoefParse.fail('분수는 분모까지 입력해 주세요. 예: -1/2');
  } else {
    return const GraphLabCoefParse.fail(hint);
  }

  if (value.abs() > graphLabCoefLimit + 1e-12) {
    return GraphLabCoefParse.fail(
      '−${graphLabCoefLimit.round()}부터 ${graphLabCoefLimit.round()} 사이의 수로 입력해 주세요.',
    );
  }
  if (value.abs() < 1e-12) {
    if (mustBeNonZero) return GraphLabCoefParse.fail(zeroMessage);
    value = 0;
  }
  return GraphLabCoefParse.ok(value);
}

/// 계수 하나를 화면 문자열로. 정수, 1/4 같은 분수, 1.5 같은 소수를 알맞게 고른다.
/// (기존 graphNum은 0.5 단위 밖의 수를 소수 첫째 자리로 잘라 버려서, 직접 입력용으로 따로 둔다.)
String graphLabExactNum(num n) {
  final v = n.toDouble();
  if (v.isNaN || v.isInfinite) return '?';
  if (v < 0) return '−${graphLabExactNum(-v)}';
  if ((v - v.round()).abs() < 1e-9) return '${v.round()}';
  // 1/4, 3/4 처럼 4분의 홀수는 분수로 (기존 표기와 같게).
  final quarters = v * 4;
  final q = quarters.round();
  if ((quarters - q).abs() < 1e-8 && q.isOdd) return '$q/4';
  // 소수 첫째 자리까지 딱 떨어지면 소수.
  if ((v * 10 - (v * 10).round()).abs() < 1e-8) return v.toStringAsFixed(1);
  // 작은 분모의 분수 (1/3, 2/3, 5/6, 1/7 …).
  for (var den = 2; den <= 12; den++) {
    final num = v * den;
    if ((num - num.round()).abs() < 1e-8) return '${num.round()}/$den';
  }
  var s = v.toStringAsFixed(3);
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s;
}

String _supOf(int power) {
  const map = {
    '0': '⁰',
    '1': '¹',
    '2': '²',
    '3': '³',
    '4': '⁴',
    '5': '⁵',
    '6': '⁶',
    '7': '⁷',
    '8': '⁸',
    '9': '⁹',
  };
  return '$power'.split('').map((c) => map[c]!).join();
}

String _termNum(double abs, {required bool hasVariable}) {
  final s = graphLabExactNum(abs);
  if (hasVariable && s == '1') return '';
  if (s.contains('/') && hasVariable) return '($s)';
  return s;
}

/// 계수 목록(높은 차수부터)을 `x³ − 3x + 2` 꼴 문자열로. 모두 0이면 `0`.
/// 지수는 실제 위첨자(², ³, ⁴)로 쓴다.
String graphLabPolyBody(List<double> coeffs, {String variable = 'x'}) {
  final n = coeffs.length - 1;
  final buf = StringBuffer();
  var first = true;
  for (var i = 0; i < coeffs.length; i++) {
    final c = coeffs[i];
    if (c.abs() < 1e-9) continue;
    final power = n - i;
    final hasVar = power > 0;
    final varText = power == 0
        ? ''
        : power == 1
        ? variable
        : '$variable${_supOf(power)}';
    final body = '${_termNum(c.abs(), hasVariable: hasVar)}$varText';
    if (first) {
      buf.write(c < 0 ? '−$body' : body);
      first = false;
    } else {
      buf.write(c < 0 ? ' − $body' : ' + $body');
    }
  }
  return first ? '0' : buf.toString();
}

/// 다항식의 값 (호너 방법).
double graphLabPolyEval(List<double> coeffs, double x) {
  var y = 0.0;
  for (final c in coeffs) {
    y = y * x + c;
  }
  return y;
}

/// 도함수의 계수. [a, b, c, d] → [3a, 2b, c].
List<double> graphLabPolyDerivative(List<double> coeffs) {
  final n = coeffs.length - 1;
  if (n < 1) return const [0];
  return [for (var i = 0; i < n; i++) coeffs[i] * (n - i)];
}

List<double> _trimLeading(List<double> coeffs) {
  var start = 0;
  while (start < coeffs.length - 1 && coeffs[start].abs() < 1e-12) {
    start++;
  }
  return coeffs.sublist(start);
}

/// 실근을 작은 것부터. 접하는 근(중근)과 부호가 바뀌는 근을 모두 포함한다.
List<double> graphLabPolyRealRoots(List<double> coeffs) {
  final c = _trimLeading(coeffs);
  final n = c.length - 1;
  if (n < 1) return const [];
  if (n == 1) return [-c[1] / c[0]];

  final crit = graphLabPolyRealRoots(graphLabPolyDerivative(c));
  var scale = 1.0;
  for (final v in c) {
    scale = math.max(scale, v.abs());
  }
  var bound = 1.0;
  for (var i = 1; i < c.length; i++) {
    bound = math.max(bound, 1 + (c[i] / c[0]).abs());
  }
  final tol = 1e-9 * scale;
  final roots = <double>[];
  for (final x in crit) {
    if (graphLabPolyEval(c, x).abs() <= tol) roots.add(x);
  }
  final pts = <double>[-bound, ...crit, bound];
  for (var i = 0; i + 1 < pts.length; i++) {
    var lo = pts[i];
    var hi = pts[i + 1];
    final flo = graphLabPolyEval(c, lo);
    final fhi = graphLabPolyEval(c, hi);
    if (flo * fhi >= 0) continue;
    for (var k = 0; k < 120; k++) {
      final mid = (lo + hi) / 2;
      final fm = graphLabPolyEval(c, mid);
      if (fm == 0) {
        lo = hi = mid;
        break;
      }
      if ((fm < 0) == (flo < 0)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    roots.add((lo + hi) / 2);
  }
  roots.sort();
  final out = <double>[];
  for (final r in roots) {
    if (out.isEmpty || (r - out.last).abs() > 1e-7) out.add(r);
  }
  return out;
}

/// 부호가 실제로 바뀌는 실근. [positiveToNegative]는 + → − 로 바뀌는 근인지.
class GraphLabSignChange {
  const GraphLabSignChange(this.x, this.positiveToNegative);

  final double x;
  final bool positiveToNegative;
}

List<GraphLabSignChange> graphLabSignChanges(List<double> coeffs) {
  final c = _trimLeading(coeffs);
  final roots = graphLabPolyRealRoots(c);
  if (roots.isEmpty) return const [];
  final samples = <double>[
    roots.first - 1,
    for (var i = 1; i < roots.length; i++) (roots[i - 1] + roots[i]) / 2,
    roots.last + 1,
  ];
  final out = <GraphLabSignChange>[];
  for (var i = 0; i < roots.length; i++) {
    final left = graphLabPolyEval(c, samples[i]);
    final right = graphLabPolyEval(c, samples[i + 1]);
    if (left > 0 && right < 0) out.add(GraphLabSignChange(roots[i], true));
    if (left < 0 && right > 0) out.add(GraphLabSignChange(roots[i], false));
  }
  return out;
}

/// 극대·극소 점.
class GraphLabExtremum {
  const GraphLabExtremum(this.x, this.y, this.isMax);

  final double x;
  final double y;
  final bool isMax;
}

/// f의 극대·극소: f′(x)=0 이고 f′의 부호가 바뀌는 점.
List<GraphLabExtremum> graphLabExtrema(List<double> coeffs) {
  final f = _trimLeading(coeffs);
  if (f.length < 3) return const [];
  return [
    for (final s in graphLabSignChanges(graphLabPolyDerivative(f)))
      GraphLabExtremum(s.x, graphLabPolyEval(f, s.x), s.positiveToNegative),
  ];
}

/// f의 굽이가 바뀌는 곳(변곡점)의 x좌표: f″(x) 의 부호가 바뀌는 근.
List<double> graphLabInflectionXs(List<double> coeffs) {
  final f = _trimLeading(coeffs);
  if (f.length < 4) return const [];
  return [
    for (final s in graphLabSignChanges(
      graphLabPolyDerivative(graphLabPolyDerivative(f)),
    ))
      s.x,
  ];
}

String _pt(double x, double y) =>
    '(${graphLabExactNum(_clean(x))}, ${graphLabExactNum(_clean(y))})';

double _clean(double v) => v.abs() < 1e-9 ? 0 : v;

/// 도함수를 겹쳐 볼 때 식 아래에 붙이는 설명 줄들. 차수 [degree]는 3 또는 4.
List<String> graphLabDerivativeLines(List<double> coeffs) {
  final f = _trimLeading(coeffs);
  if (f.length < 3) {
    return const ['최고차항의 계수가 0이라 지금은 삼차·사차함수가 아니에요.'];
  }
  final d = graphLabPolyDerivative(f);
  final lines = <String>[];
  lines.add('도함수  f′(x) = ${graphLabPolyBody(d)}');
  lines.add('f′(x)가 그래프의 기울기를 알려 줘요. f′(x) > 0 이면 f가 증가하고, f′(x) < 0 이면 감소해요.');
  final extrema = graphLabExtrema(f);
  final roots = graphLabPolyRealRoots(d);
  if (roots.isEmpty) {
    final up = graphLabPolyEval(d, 0) > 0;
    lines.add(
      'f′(x) = 0 인 실수 x가 없어요. 극대·극소가 없고 늘 ${up ? '증가' : '감소'}해요.',
    );
  } else {
    for (final e in extrema) {
      lines.add(
        '${e.isMax ? '극대' : '극소'}  x = ${graphLabExactNum(_clean(e.x))} 일 때 ${_pt(e.x, e.y)}',
      );
    }
    final flat = roots.length - extrema.length;
    if (extrema.isEmpty) {
      lines.add('f′(x) = 0 이 되는 곳이 있어도 부호가 바뀌지 않아 극대·극소는 없어요.');
    } else if (flat > 0) {
      lines.add('f′(x) = 0 이어도 부호가 바뀌지 않는 곳은 극대·극소가 아니에요.');
    }
  }
  final infl = graphLabInflectionXs(f);
  if (infl.isNotEmpty) {
    lines.add(
      '굽이가 바뀌는 곳(변곡점) x = ${infl.map((x) => graphLabExactNum(_clean(x))).join(', ')} '
      '— 교과서 용어는 아니지만, 도함수 f′의 그래프가 가장 낮거나 높은 곳(f′의 극값)이라 읽기 편해서 써요.',
    );
  }
  return lines;
}
