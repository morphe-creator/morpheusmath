import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';

/// 합성함수의 역함수 보기 검산. H-FN-30 새 은행(rev_inv_of_comp)의
/// "(g∘f)⁻¹(x)는?" 문항에서 보기 다섯 개를 식으로 직접 계산해 정답이 하나뿐인지 본다.
class _Parser {
  _Parser(this.s, this.x);
  final String s;
  final double x;
  int pos = 0;

  double expr() {
    var v = term();
    while (pos < s.length && (s[pos] == '+' || s[pos] == '-')) {
      final op = s[pos++];
      final r = term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double term() {
    var v = factor();
    while (pos < s.length && (s[pos] == '/' || s[pos] == '*')) {
      final op = s[pos++];
      final r = factor();
      v = op == '/' ? v / r : v * r;
    }
    return v;
  }

  double factor() {
    if (s[pos] == '-') {
      pos++;
      return -factor();
    }
    double v;
    if (s[pos] == '(') {
      pos++;
      v = expr();
      pos++;
    } else if (s[pos] == 'x') {
      pos++;
      v = x;
    } else {
      final start = pos;
      while (pos < s.length && RegExp(r'[0-9.]').hasMatch(s[pos])) {
        pos++;
      }
      v = double.parse(s.substring(start, pos));
      if (pos < s.length && s[pos] == 'x') {
        pos++;
        v *= x;
      }
    }
    return v;
  }
}

double _eval(String text, double x) {
  final s = text.replaceAll('−', '-').replaceAll(' ', '');
  final parser = _Parser(s, x);
  final out = parser.expr();
  if (parser.pos != s.length) throw StateError('검산할 수 없는 보기: $text');
  return out;
}
void main() {
  test('H-FN-30 합성 역함수의 모든 보기를 독립 계산한다', () {
    var checked = 0;
    for (var seed = 0; seed < 6; seed++) {
      for (final p in HighFunctionProblemGenerator(
        random: Random(seed),
      ).generate('H-FN-30', 40)) {
        final m = RegExp(
          r'^일대일대응 f\(x\)=(.+), g\(x\)=(.+)에 대하여 \(g∘f\)⁻¹\(x\)는\?',
        ).firstMatch(p.question.split('\n').first);
        if (m == null) continue;
        checked++;
        double ev(String t, double x) => _eval(t, x);
        double comp(double x) => ev(m[2]!, ev(m[1]!, x));
        final opts = RegExp(r'^\d+\. (.+)$', multiLine: true)
            .allMatches(p.question)
            .map((o) => o[1]!)
            .toList();
        // y=comp(x)의 역함수는 h(comp(x))=x를 두 점에서 만족한다.
        final valid = <int>[
          for (var i = 0; i < opts.length; i++)
            if ([0.0, 1.0, 3.0].every(
              (x) => (ev(opts[i], comp(x)) - x).abs() < 1e-9,
            ))
              i + 1,
        ];
        expect(valid, [int.parse(p.answer)], reason: p.question);
      }
    }
    expect(checked, greaterThanOrEqualTo(3));
  });
}