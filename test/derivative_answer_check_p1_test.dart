import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/derivative_generators_p1.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_math.dart';

/// 생성기와 독립적으로 정답을 다시 계산하는 다중 시드 검산.
/// 문제 문자열에서 식을 읽어 다항식으로 바꾼 뒤 직접 미분·대입하여
/// 생성기가 1번 보기에 둔 정답과 비교한다(생성 직후에는 정답이 1번이다).
void main() {
  final checked = <String, int>{};
  final failures = <String>[];

  setUpAll(() {
    for (final type in DerivativeGeneratorsP1.supportedTypeIds) {
      for (var seed = 0; seed < 60; seed++) {
        final problems = DerivativeGeneratorsP1.generate(
          typeId: type,
          count: 8,
          random: Random(seed * 7919 + type.hashCode),
        );
        for (final problem in problems) {
          final result = _check(problem.question);
          if (result == null) continue;
          checked.update(result.family, (v) => v + 1, ifAbsent: () => 1);
          if (!result.ok) {
            failures.add('[$type/${result.family}] ${problem.question}\n  기대: ${result.expected}');
          }
        }
      }
    }
  });

  test('독립 검산한 문항의 정답이 모두 일치한다', () {
    expect(failures, isEmpty, reason: failures.take(5).join('\n'));
  });

  test('발문과 정답의 수는 절댓값 100 이하이다(유형별 예외 없음)', () {
    // 예외가 필요한 유형은 여기에 이유와 함께 상한을 적는다. 현재 없음.
    const exceptions = <String, int>{};
    final big = <String>[];
    for (final type in DerivativeGeneratorsP1.supportedTypeIds) {
      final limit = exceptions[type] ?? 100;
      for (var seed = 0; seed < 40; seed++) {
        final problems = DerivativeGeneratorsP1.generate(
          typeId: type,
          count: 8,
          random: Random(seed * 104729 + type.hashCode),
        );
        for (final problem in problems) {
          final lines = problem.question.split('\n');
          final stem = lines.takeWhile((l) => !RegExp(r'^\d+\.\s').hasMatch(l));
          final options = lines
              .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
              .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), ''))
              .toList();
          final answer = options[int.parse(problem.answer) - 1];
          final text = '${stem.join(' ')} $answer';
          for (final m in RegExp(r'\d+').allMatches(text)) {
            if (int.parse(m.group(0)!) > limit) {
              big.add('[$type] ${problem.question.replaceAll('\n', ' / ')}');
              break;
            }
          }
        }
      }
    }
    expect(big, isEmpty, reason: big.take(5).join('\n'));
  });

  test('검산 패턴이 충분히 많은 문항에 실제로 적용된다', () {
    final total = checked.values.fold<int>(0, (a, b) => a + b);
    expect(total, greaterThan(1500), reason: '$checked');
    for (final family in const [
      'f′(a)',
      '평균변화율',
      '변곡점',
      '구간 최대·최소',
      '순간속도',
      '변위·거리',
      '교점 개수',
      '몫 h′(a)',
      '거듭제곱 F′(a)',
    ]) {
      expect(checked[family] ?? 0, greaterThan(15), reason: '$family: $checked');
    }
  });
}

class _Result {
  _Result(this.family, this.ok, this.expected);
  final String family;
  final bool ok;
  final String expected;
}

final _optionLine = RegExp(r'^\d+\.\s(.*)$');

_Result? _check(String question) {
  final lines = question.split('\n');
  final stemLines = <String>[];
  final options = <String>[];
  for (final line in lines) {
    final m = _optionLine.firstMatch(line);
    if (m != null) {
      options.add(m.group(1)!);
    } else if (options.isEmpty) {
      stemLines.add(line);
    }
  }
  if (options.length != 5) return null;
  final stem = stemLines.join(' ');
  final answer = options.first;
  try {
    return _checkStem(stem, answer);
  } on FormatException {
    return null;
  }
}

const _expr = r'([0-9xtu+−()²³⁴⁵⁶/·×]+)';

_Result? _checkStem(String stem, String answer) {
  RegExpMatch? m;

  m = RegExp('f\\(x\\)=$_expr(?:이다\\.|일 때) (?:[^f]*?)f′\\((−?\\d+)\\)의 값은\\?\$').firstMatch(stem);
  if (m != null && !stem.contains('lim')) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final v = f.derivative().evaluate(_int(m.group(2)!));
    return _compareNumber('f′(a)', answer, v);
  }

  m = RegExp('f\\(x\\)=$_expr에서 x값이 (−?\\d+)에서 (−?\\d+)까지 변할 때 평균변화율은\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final a = _int(m.group(2)!);
    final b = _int(m.group(3)!);
    return _compareNumber('평균변화율', answer, (f.evaluate(b) - f.evaluate(a)) / (b - a));
  }

  m = RegExp('f\\(x\\)=$_expr의 변곡점의 x좌표는\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final second = f.derivative().derivative();
    if (second.degree != 1) return null;
    final root = -second.coefficients[0] / second.coefficients[1];
    return _compareNumber('변곡점', answer, root);
  }

  m = RegExp('f\\(x\\)=$_expr의 닫힌 구간 \\[(−?\\d+),(−?\\d+)\\]에서 (최솟값|최댓값)은\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final a = _int(m.group(2)!);
    final b = _int(m.group(3)!);
    final candidates = <Rational>[a, b, ..._rationalRoots(f.derivative(), a, b)];
    final values = candidates.map(f.evaluate).toList()..sort();
    return _compareNumber('구간 최대·최소', answer, m.group(4) == '최솟값' ? values.first : values.last);
  }

  m = RegExp('위치가 s\\(t\\)=$_expr m일 때 (−?\\d+)초에서의 순간속도는\\?').firstMatch(stem);
  if (m != null) {
    final s = _Parser(m.group(1)!, 't').parse();
    return _compareNumber('순간속도', answer, s.derivative().evaluate(_int(m.group(2)!)));
  }

  m = RegExp('위치가 s\\(t\\)=$_expr m일 때 (−?\\d+)초부터 (−?\\d+)초까지의 (변위|총 이동거리)는\\?').firstMatch(stem);
  if (m != null) {
    final s = _Parser(m.group(1)!, 't').parse();
    final a = _int(m.group(2)!);
    final b = _int(m.group(3)!);
    if (m.group(4) == '변위') {
      return _compareNumber('변위·거리', answer, s.evaluate(b) - s.evaluate(a));
    }
    final points = <Rational>{a, b, ..._rationalRoots(s.derivative(), a, b)}.toList()..sort();
    var total = Rational(0);
    for (var i = 0; i + 1 < points.length; i++) {
      final d = s.evaluate(points[i + 1]) - s.evaluate(points[i]);
      total = total + (d.numerator < 0 ? -d : d);
    }
    return _compareNumber('변위·거리', answer, total);
  }

  m = RegExp('곡선 y=$_expr[와과] 직선 y=$_expr의 교점의 서로 다른 x좌표 개수는\\?').firstMatch(stem);
  if (m != null) {
    final diff = _sub(_Parser(m.group(1)!, 'x').parse(), _Parser(m.group(2)!, 'x').parse());
    return _compareNumber('교점 개수', answer, Rational(_distinctRealRoots(diff)));
  }

  m = RegExp('h\\(x\\)=\\($_expr\\)/\\($_expr\\)일 때 h′\\((−?\\d+)\\)는\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final g = _Parser(m.group(2)!, 'x').parse();
    final a = _int(m.group(3)!);
    final ga = g.evaluate(a);
    if (ga.numerator == 0) return null;
    final v = (f.derivative().evaluate(a) * ga - f.evaluate(a) * g.derivative().evaluate(a)) / (ga * ga);
    return _compareNumber('몫 h′(a)', answer, v);
  }

  m = RegExp('F\\(x\\)=$_expr일 때 F′\\((−?\\d+)\\)의 값은\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    return _compareNumber('거듭제곱 F′(a)', answer, f.derivative().evaluate(_int(m.group(2)!)));
  }

  m = RegExp('f\\(x\\)=$_expr이다\\. f′\\(x\\)=0을 만족하는 모든 x의 값의 합은\\?').firstMatch(stem);
  if (m != null) {
    final d = _Parser(m.group(1)!, 'x').parse().derivative();
    if (d.degree != 2) return null;
    return _compareNumber('근의 합', answer, -d.coefficients[1] / d.coefficients[2]);
  }

  m = RegExp('곡선 y=$_expr에 접하고 기울기가 (−?\\d+)인 두 접선의 y절편의 합은\\?').firstMatch(stem);
  if (m != null) {
    final f = _Parser(m.group(1)!, 'x').parse();
    final slope = _int(m.group(2)!);
    final roots = _rationalRoots(_sub(f.derivative(), Poly([slope])), Rational(-40), Rational(40));
    if (roots.length != 2) return null;
    var sum = Rational(0);
    for (final r in roots) {
      sum = sum + f.evaluate(r) - slope * r;
    }
    return _compareNumber('절편 합', answer, sum);
  }
  return null;
}

Rational _int(String text) => Rational(int.parse(text.replaceAll('−', '-')));

_Result _compareNumber(String family, String answer, Rational expected) {
  final parsed = _parseNumber(answer);
  return _Result(family, parsed != null && parsed == expected, '$expected');
}

Rational? _parseNumber(String raw) {
  var text = raw.trim().replaceAll(RegExp(r'\s*(개|m/s²|m/s|m)$'), '');
  final negative = text.startsWith('−');
  if (negative) text = text.substring(1);
  final frac = RegExp(r'^\(?(\d+)\)?/\(?(\d+)\)?$').firstMatch(text);
  Rational? value;
  if (frac != null) {
    value = Rational(int.parse(frac.group(1)!), int.parse(frac.group(2)!));
  } else if (RegExp(r'^\d+$').hasMatch(text)) {
    value = Rational(int.parse(text));
  }
  if (value == null) return null;
  return negative ? -value : value;
}

Poly _add(Poly a, Poly b) {
  final n = max(a.coefficients.length, b.coefficients.length);
  return Poly([
    for (var i = 0; i < n; i++)
      (i < a.coefficients.length ? a.coefficients[i] : Rational(0)) +
          (i < b.coefficients.length ? b.coefficients[i] : Rational(0)),
  ]);
}

Poly _neg(Poly a) => Poly(a.coefficients.map((c) => -c));
Poly _sub(Poly a, Poly b) => _add(a, _neg(b));

Poly _mul(Poly a, Poly b) {
  final out = List<Rational>.filled(
    a.coefficients.length + b.coefficients.length - 1,
    Rational(0),
  );
  for (var i = 0; i < a.coefficients.length; i++) {
    for (var j = 0; j < b.coefficients.length; j++) {
      out[i + j] = out[i + j] + a.coefficients[i] * b.coefficients[j];
    }
  }
  return Poly(out);
}

/// 구간 [a,b] 안의 유리근(분모 1~6)만 찾는다. 생성기는 깔끔한 임계점만 쓴다.
List<Rational> _rationalRoots(Poly p, Rational a, Rational b) {
  final roots = <Rational>{};
  for (var d = 1; d <= 6; d++) {
    final lo = (a.value * d).floor();
    final hi = (b.value * d).ceil();
    for (var n = lo; n <= hi; n++) {
      final x = Rational(n, d);
      if (x.compareTo(a) <= 0 || x.compareTo(b) >= 0) continue;
      if (p.evaluate(x).numerator == 0) roots.add(x);
    }
  }
  return roots.toList()..sort();
}

/// 스튀름 열로 서로 다른 실근의 개수를 센다.
int _distinctRealRoots(Poly p) {
  if (p.degree <= 0) return 0;
  final sequence = <Poly>[p, p.derivative()];
  while (sequence.last.degree > 0) {
    final r = _remainder(sequence[sequence.length - 2], sequence.last);
    if (_isZero(r)) break;
    sequence.add(_neg(r));
  }
  int signChanges(bool atPlusInfinity) {
    var changes = 0;
    int? previous;
    for (final q in sequence) {
      var sign = q.coefficients.last.numerator.sign;
      if (!atPlusInfinity && q.degree.isOdd) sign = -sign;
      if (sign == 0) continue;
      if (previous != null && previous != sign) changes++;
      previous = sign;
    }
    return changes;
  }

  return signChanges(false) - signChanges(true);
}

bool _isZero(Poly p) => p.degree == 0 && p.coefficients.first.numerator == 0;

Poly _remainder(Poly a, Poly b) {
  var r = a;
  while (!_isZero(r) && r.degree >= b.degree) {
    final factor = r.coefficients.last / b.coefficients.last;
    final shift = r.degree - b.degree;
    final term = Poly([
      for (var i = 0; i < shift; i++) Rational(0),
      factor,
    ]);
    r = _sub(r, _mul(term, b));
  }
  return r;
}

/// 학생 화면 다항식 문자열을 읽는 작은 재귀 하강 파서.
class _Parser {
  _Parser(String source, this.variable) : text = source.replaceAll(' ', '');
  final String text;
  final String variable;
  var _i = 0;

  static const _powers = {'²': 2, '³': 3, '⁴': 4, '⁵': 5, '⁶': 6};

  Poly parse() {
    final p = _sum();
    if (_i != text.length) throw const FormatException('남은 문자');
    return p;
  }

  String? get _peek => _i < text.length ? text[_i] : null;

  Poly _sum() {
    var negative = false;
    if (_peek == '−' || _peek == '-') {
      negative = true;
      _i++;
    }
    var value = _product();
    if (negative) value = _neg(value);
    while (_peek == '+' || _peek == '−' || _peek == '-') {
      final op = _peek;
      _i++;
      final rhs = _product();
      value = op == '+' ? _add(value, rhs) : _sub(value, rhs);
    }
    return value;
  }

  Poly _product() {
    var value = _power();
    while (true) {
      final c = _peek;
      if (c == null) break;
      if (c == '·' || c == '×' || c == '*') {
        _i++;
        value = _mul(value, _power());
      } else if (c == '/') {
        _i++;
        final rhs = _power();
        if (rhs.degree != 0) throw const FormatException('다항식 나눗셈');
        value = Poly(value.coefficients.map((k) => k / rhs.coefficients.first));
      } else if (c == '(' || c == variable || _isDigit(c)) {
        value = _mul(value, _power());
      } else {
        break;
      }
    }
    return value;
  }

  Poly _power() {
    var base = _primary();
    while (_peek != null && _powers.containsKey(_peek)) {
      final n = _powers[_peek]!;
      _i++;
      var out = Poly([Rational(1)]);
      for (var k = 0; k < n; k++) {
        out = _mul(out, base);
      }
      base = out;
    }
    return base;
  }

  Poly _primary() {
    final c = _peek;
    if (c == null) throw const FormatException('식 끝');
    if (c == '(') {
      _i++;
      final inner = _sum();
      if (_peek != ')') throw const FormatException('괄호');
      _i++;
      return inner;
    }
    if (c == variable) {
      _i++;
      return Poly([Rational(0), Rational(1)]);
    }
    if (_isDigit(c)) {
      final start = _i;
      while (_peek != null && _isDigit(_peek!)) {
        _i++;
      }
      return Poly([Rational(int.parse(text.substring(start, _i)))]);
    }
    throw FormatException('알 수 없는 문자 $c');
  }

  static bool _isDigit(String c) =>
      c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
}
