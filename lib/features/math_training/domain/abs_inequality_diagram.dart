/// 절댓값 부등식 해설용 — 그래프·교점 도식 데이터
class AbsIneqTerm {
  const AbsIneqTerm({
    required this.coeff,
    required this.a,
    required this.b,
  });

  final int coeff;
  final int a;
  final int b;

  double get center => -b / a;

  double valueAt(double x) => coeff * (a * x + b).abs();
}

class AbsIneqRhs {
  const AbsIneqRhs.constant(this.k) : m = 0, c = 0;
  const AbsIneqRhs.linear({required this.m, required this.c}) : k = 0;

  final double k;
  final double m;
  final double c;

  bool get isConstant => m == 0;

  double valueAt(double x) => isConstant ? k : m * x + c;

  String get label => isConstant
      ? 'y = ${_formatNum(k)}'
      : 'y = ${_formatLinear(m, c)}';
}

class AbsIneqPiece {
  const AbsIneqPiece({
    required this.xStart,
    required this.xEnd,
    required this.yStart,
    required this.slope,
  });

  final double xStart;
  final double xEnd;
  final double yStart;
  final double slope;

  double yAt(double x) => yStart + slope * (x - xStart);
}

class AbsInequalityDiagramData {
  const AbsInequalityDiagramData({
    required this.lhsLabel,
    required this.rhs,
    required this.sign,
    required this.terms,
    required this.pieces,
    required this.intersections,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
  });

  final String lhsLabel;
  final AbsIneqRhs rhs;
  final String sign;
  final List<AbsIneqTerm> terms;
  final List<AbsIneqPiece> pieces;
  final List<double> intersections;
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  List<double> get centers => [
        for (final t in terms) t.center,
      ]..sort();
}

bool levelUsesAbsInequalityDiagram(String levelId) {
  if (!levelId.startsWith('H-EQ-')) return false;
  final n = int.tryParse(levelId.substring('H-EQ-'.length));
  return n != null && n >= 6 && n <= 10;
}

AbsInequalityDiagramData? parseAbsInequalityDiagram(String question) {
  final stem = question.split('\n').first.trim();
  final ineq = RegExp(
    r'^(.+?)\s*([<>])\s*(.+?)(?:\s*의\s*해|$)',
  ).firstMatch(stem);
  if (ineq == null) return null;

  final lhsRaw = ineq.group(1)!.trim();
  final sign = ineq.group(2)!;
  final rhsRaw = ineq.group(3)!.trim();

  final terms = _parseTerms(lhsRaw);
  if (terms.isEmpty) return null;

  final rhs = _parseRhs(rhsRaw);
  if (rhs == null) return null;

  final breakpoints = <double>{
    for (final t in terms) t.center,
  }.toList()
    ..sort();

  final pieces = <AbsIneqPiece>[];
  final edges = <double>[
    breakpoints.first - 3,
    ...breakpoints,
    breakpoints.last + 3,
  ];

  for (var i = 0; i < edges.length - 1; i++) {
    final xStart = edges[i];
    final xEnd = edges[i + 1];
    final mid = (xStart + xEnd) / 2;
    final slope = _slopeAt(terms, mid);
    final yStart = _evalTerms(terms, xStart);
    pieces.add(
      AbsIneqPiece(
        xStart: xStart,
        xEnd: xEnd,
        yStart: yStart,
        slope: slope,
      ),
    );
  }

  final intersections = <double>[];
  for (final piece in pieces) {
    final ix = _intersectionInPiece(piece, rhs);
    if (ix != null &&
        ix >= piece.xStart - 1e-6 &&
        ix <= piece.xEnd + 1e-6 &&
        !intersections.any((v) => (v - ix).abs() < 0.05)) {
      intersections.add(ix);
    }
  }
  intersections.sort();

  var xMin = breakpoints.first - 2;
  var xMax = breakpoints.last + 2;
  for (final x in intersections) {
    xMin = xMin < x - 1 ? xMin : x - 1;
    xMax = xMax > x + 1 ? xMax : x + 1;
  }

  var yMin = double.infinity;
  var yMax = double.negativeInfinity;
  for (var x = xMin; x <= xMax; x += 0.25) {
    final ys = _evalTerms(terms, x);
    final yr = rhs.valueAt(x);
    yMin = [yMin, ys, yr].reduce((a, b) => a < b ? a : b);
    yMax = [yMax, ys, yr].reduce((a, b) => a > b ? a : b);
  }
  final pad = (yMax - yMin) * 0.15 + 1;
  yMin -= pad;
  yMax += pad;

  return AbsInequalityDiagramData(
    lhsLabel: 's(x) = $lhsRaw',
    rhs: rhs,
    sign: sign,
    terms: terms,
    pieces: pieces,
    intersections: intersections,
    xMin: xMin,
    xMax: xMax,
    yMin: yMin,
    yMax: yMax,
  );
}

List<AbsIneqTerm> _parseTerms(String lhs) {
  final normalized = lhs.replaceAll(' ', '');
  final terms = <AbsIneqTerm>[];
  final re = RegExp(r'([+-])?(\d+)?\|([^|]+)\|');
  for (final m in re.allMatches(normalized)) {
    final signChar = m.group(1);
    final coeffStr = m.group(2);
    final inner = m.group(3)!;
    var coeff = coeffStr == null || coeffStr.isEmpty
        ? 1
        : int.parse(coeffStr);
    if (signChar == '-') coeff = -coeff;
    final parsed = _parseInner(inner);
    if (parsed == null) return [];
    terms.add(AbsIneqTerm(coeff: coeff, a: parsed.$1, b: parsed.$2));
  }
  return terms;
}

(int, int)? _parseInner(String inner) {
  final s = inner.replaceAll(' ', '');
  if (s == 'x') return (1, 0);

  final paren = RegExp(r'^(\d*)x-\((-?\d+)\)$').firstMatch(s);
  if (paren != null) {
    final a = paren.group(1)!.isEmpty ? 1 : int.parse(paren.group(1)!);
    final h = int.parse(paren.group(2)!);
    return (a, -a * h);
  }

  final std = RegExp(r'^(-?\d*)x([+-])(\d+)$').firstMatch(s);
  if (std != null) {
    final aRaw = std.group(1)!;
    final a = aRaw.isEmpty
        ? 1
        : aRaw == '-'
        ? -1
        : int.parse(aRaw);
    final op = std.group(2)!;
    final c = int.parse(std.group(3)!);
    final b = op == '+' ? c : -c;
    return (a, b);
  }

  final axOnly = RegExp(r'^(-?\d+)x$').firstMatch(s);
  if (axOnly != null) {
    return (int.parse(axOnly.group(1)!), 0);
  }

  return null;
}

AbsIneqRhs? _parseRhs(String rhs) {
  final s = rhs.replaceAll(' ', '');
  final numOnly = RegExp(r'^-?\d+(\.\d+)?$').firstMatch(s);
  if (numOnly != null) {
    return AbsIneqRhs.constant(double.parse(s));
  }

  final lin = RegExp(r'^(-?\d*)x([+-])(\d+)$').firstMatch(s);
  if (lin != null) {
    final aRaw = lin.group(1)!;
    final m = aRaw.isEmpty
        ? 1.0
        : aRaw == '-'
        ? -1.0
        : double.parse(aRaw);
    final op = lin.group(2)!;
    final c = double.parse(lin.group(3)!);
    return AbsIneqRhs.linear(m: m, c: op == '+' ? c : -c);
  }

  if (s == 'x') return const AbsIneqRhs.linear(m: 1, c: 0);
  if (s == '-x') return const AbsIneqRhs.linear(m: -1, c: 0);

  return null;
}

double _evalTerms(List<AbsIneqTerm> terms, double x) =>
    terms.fold(0.0, (sum, t) => sum + t.valueAt(x));

double _slopeAt(List<AbsIneqTerm> terms, double x) {
  var slope = 0.0;
  for (final t in terms) {
    final v = t.a * x + t.b;
    if (v > 0 || (v == 0 && x > t.center)) {
      slope += t.coeff * t.a;
    } else {
      slope -= t.coeff * t.a;
    }
  }
  return slope;
}

double? _intersectionInPiece(AbsIneqPiece piece, AbsIneqRhs rhs) {
  if (rhs.isConstant) {
    final k = rhs.k;
    final y0 = piece.yStart;
    final m = piece.slope;
    if (m.abs() < 1e-9) {
      if ((y0 - k).abs() < 1e-6) return piece.xStart;
      return null;
    }
    return piece.xStart + (k - y0) / m;
  }

  // s(x) = m2*x + c2, piece: y = m1*(x-x0)+y0
  final m1 = piece.slope;
  final m2 = rhs.m;
  final denom = m1 - m2;
  if (denom.abs() < 1e-9) return null;
  final x = (rhs.c - piece.yStart + m1 * piece.xStart) / denom;
  return x;
}

String _formatNum(double v) {
  if (v == v.roundToDouble()) return '${v.toInt()}';
  return v.toStringAsFixed(1);
}

String _formatLinear(double m, double c) {
  final mx = m == 1
      ? 'x'
      : m == -1
      ? '-x'
      : '${_formatNum(m)}x';
  if (c == 0) return mx;
  final sgn = c > 0 ? ' + ' : ' - ';
  return '$mx$sgn${c.abs().round()}';
}