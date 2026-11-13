import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';

/// 극한9·10·11 무리식 문항: 문제 식을 직접 파싱해 x→c 근처(또는 큰 |x|)에서
/// 수치로 계산한 값이 정답 보기와 같은지 독립 검증한다.
void main() {
  final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
  final limRe = RegExp(r'lim_\{x→([^}]+)\}\s*');

  double? parseAnswer(String s) {
    final t = s.replaceAll('−', '-').trim();
    final frac = RegExp(r'^(-?\d+)/(\d+)$').firstMatch(t);
    if (frac != null) {
      return int.parse(frac.group(1)!) / int.parse(frac.group(2)!);
    }
    return double.tryParse(t);
  }

  /// (식 문자열, 접근값 문자열) 추출. 무리식이 아니거나 상수 문항이면 null.
  (String, String)? extract(String question) {
    final head = question.split(optionLine).first;
    final firstLine = question.split('\n').first;
    if (!firstLine.contains('√') && !head.contains('f(x)=√')) return null;
    if (question.contains('상수')) return null;
    final m = limRe.firstMatch(question);
    if (m == null) return null;
    final approach = m.group(1)!;
    if (question.startsWith('f(x)=')) {
      final expr = question.substring(5, question.indexOf(' 에 대하여'));
      return (expr, approach);
    }
    final rest = question.substring(m.end);
    final end = rest.indexOf(' 의 값');
    if (end < 0) return null;
    return (rest.substring(0, end), approach);
  }

  void checkLevel(String id, int count, {required int minChecked}) {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate(id, count);
    var checked = 0;
    for (final p in problems) {
      final ex = extract(p.question);
      if (ex == null) continue;
      final (expr, approach) = ex;
      final opts = optionLine.allMatches(p.question).map((m) => m.group(2)!).toList();
      final ansText = opts[int.parse(p.answer) - 1];
      final f = _Expr(expr);
      final ap = approach.replaceAll('−', '-');
      double value;
      if (ap == '∞') {
        value = f.eval(1e7);
      } else if (ap == '-∞') {
        value = f.eval(-1e7);
      } else {
        final c = double.parse(ap);
        final l = f.eval(c - 1e-6);
        final r = f.eval(c + 1e-6);
        expect((l - r).abs(), lessThan(1e-3), reason: '$id 좌우 불일치: ${p.question}');
        value = (l + r) / 2;
      }
      expect(value.isFinite, isTrue, reason: '$id 수치 발산: ${p.question}');
      final ans = parseAnswer(ansText);
      expect(ans, isNotNull, reason: '$id 정답이 수치가 아님 ($ansText): ${p.question}');
      expect((value - ans!).abs(), lessThan(1e-3),
          reason: '$id 수치 $value ≠ 정답 $ansText\n${p.question}');
      checked++;
    }
    expect(checked, greaterThanOrEqualTo(minChecked), reason: '$id 검증 문항 수 부족');
  }

  test('H-LIM-09 무리식 ∞/∞ 정답 수치 검증', () {
    checkLevel('H-LIM-09', 80, minChecked: 3);
  });
  test('H-LIM-10 무리식 0/0 정답 수치 검증', () {
    checkLevel('H-LIM-10', 96, minChecked: 8);
  });
  test('H-LIM-11 ∞−∞ 무리 유리화 정답 수치 검증', () {
    checkLevel('H-LIM-11', 48, minChecked: 10);
  });

  test('H-LIM-10 미정계수 무리식: 문제에 a, b 기호 표시', () {
    final problems = HighCalculusProblemGenerator().generate('H-LIM-10', 96);
    final rad = problems.where((p) => p.question.contains('상수 a, b')).toList();
    expect(rad, isNotEmpty);
    for (final p in rad) {
      expect(p.question.contains('(√(x+a)−b)/(x−1)'), isTrue, reason: p.question);
    }
  });
}

/// 간단한 재귀 하강 수식 계산기: + − · / 암묵적 곱, ², ³, √, 괄호, x
class _Expr {
  _Expr(String src)
      : s = src.replaceAll('−', '-').replaceAll(' ', '').replaceAll('×', '·');
  final String s;
  late int i;
  late double x;

  double eval(double xv) {
    x = xv;
    i = 0;
    final v = _sum();
    if (i != s.length) throw FormatException('parse stop at $i', s);
    return v;
  }

  String? get _c => i < s.length ? s[i] : null;

  double _sum() {
    var v = _term();
    while (_c == '+' || _c == '-') {
      final op = s[i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  bool _startsFactor(String? c) =>
      c != null && (RegExp(r'[0-9x√(]').hasMatch(c));

  double _term() {
    var v = _unary();
    while (true) {
      if (_c == '·' || _c == '*') {
        i++;
        v *= _unary();
      } else if (_c == '/') {
        i++;
        v /= _unary();
      } else if (_startsFactor(_c)) {
        v *= _power();
      } else {
        return v;
      }
    }
  }

  double _unary() {
    if (_c == '-') {
      i++;
      return -_unary();
    }
    if (_c == '+') {
      i++;
      return _unary();
    }
    return _power();
  }

  double _power() {
    var v = _atom();
    while (_c == '²' || _c == '³') {
      v = s[i++] == '²' ? v * v : v * v * v;
    }
    return v;
  }

  double _atom() {
    final c = _c;
    if (c == null) throw FormatException('unexpected end', s);
    if (c == '(') {
      i++;
      final v = _sum();
      if (_c != ')') throw FormatException('missing ) at $i', s);
      i++;
      return v;
    }
    if (c == 'x') {
      i++;
      return x;
    }
    if (c == '√') {
      i++;
      return math.sqrt(_power());
    }
    final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i);
    if (m == null) throw FormatException('bad char "$c" at $i', s);
    i = m.end;
    return double.parse(m.group(0)!);
  }
}
