/// 「괄호 두 곳 고르기」 문항: 항이 4개인 식 `a ○ b ○ c ○ d`에 여는 괄호 `(` 한 곳과
/// 닫는 괄호 `)` 한 곳을 학생이 직접 눌러 넣고, 계산 결과가 목표값이 되는지 채점한다.
///
/// - 여는 자리: 1~3번째 항 앞 / 닫는 자리: 여는 자리보다 뒤 항의 뒤.
/// - 1항만 감싸는 `(a)`와 식 전체를 감싸는 `(a ○ b ○ c ○ d)`는 고를 수 없다.
/// - 학생이 넣은 괄호식의 **실제 계산 값 == 목표값**이면 정답이다(정답 자리가 여러 곳이어도 모두 정답).
/// - 생성기는 괄호가 없을 때의 값 ≠ 목표값, 그리고 목표값을 만드는 괄호 자리가 하나 이상 있음을 만들 때 확인한다.
///
/// 연습 화면은 `problem is ElemParenProblem`이면 수 자판 대신 괄호 자리 고르기 칸을 보여 준다.
/// 제출 값은 [render]로 만든 괄호식 글이다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// + − × ÷ 와 괄호만 있는 자연수 식 계산기. 나누어떨어지지 않거나 중간에 음수가 되면 null.
int? elemIntEval(String expr) => _IntEval(expr).run();

class _IntEval {
  _IntEval(String s) : _s = s.replaceAll(' ', '');
  final String _s;
  var _i = 0;

  int? run() {
    final v = _sum();
    return (v == null || _i != _s.length) ? null : v;
  }

  int? _sum() {
    var v = _prod();
    while (v != null && _i < _s.length && (_s[_i] == '+' || _s[_i] == '−' || _s[_i] == '-')) {
      final op = _s[_i++];
      final w = _prod();
      if (w == null) return null;
      v = op == '+' ? v + w : v - w;
      if (v < 0) return null;
    }
    return v;
  }

  int? _prod() {
    var v = _atom();
    while (v != null && _i < _s.length && (_s[_i] == '×' || _s[_i] == '÷')) {
      final op = _s[_i++];
      final w = _atom();
      if (w == null) return null;
      if (op == '×') {
        v = v * w;
      } else {
        if (w == 0 || v % w != 0) return null;
        v = v ~/ w;
      }
    }
    return v;
  }

  int? _atom() {
    if (_i >= _s.length) return null;
    if (_s[_i] == '(') {
      _i++;
      final v = _sum();
      if (_i >= _s.length || _s[_i] != ')') return null;
      _i++;
      return v;
    }
    final start = _i;
    while (_i < _s.length && _s.codeUnitAt(_i) >= 48 && _s.codeUnitAt(_i) <= 57) {
      _i++;
    }
    if (start == _i) return null;
    return int.parse(_s.substring(start, _i));
  }
}

class ElemParenProblem extends ElemProblem {
  ElemParenProblem({
    required this.terms,
    required this.ops,
    required this.target,
    required this.open,
    required this.close,
    required super.prompt,
    required super.explanation,
  })  : assert(terms.length == ops.length + 1),
        assert(isValidPair(terms.length, open, close)),
        super(answer: render(terms, ops, open, close));

  /// 항(왼쪽부터).
  final List<int> terms;

  /// 항 사이 연산 기호(+ − × ÷), 길이는 항 수 − 1.
  final List<String> ops;

  /// 만들어야 하는 값.
  final int target;

  /// 예시 정답의 여는 괄호 앞 항 번호(0부터)와 닫는 괄호 앞 항 번호.
  final int open;
  final int close;

  /// 괄호 없는 식.
  String get plain => render(terms, ops, null, null);

  /// 괄호가 없을 때의 값(나누어떨어지지 않으면 null).
  int? get plainValue => elemIntEval(plain);

  /// 고를 수 있는 (여는, 닫는) 자리 쌍 모두.
  List<(int, int)> get pairs => validPairs(terms.length);

  /// 목표값을 만드는 괄호 자리(정답) 모두.
  List<(int, int)> get solutions => [
        for (final (o, c) in pairs)
          if (elemIntEval(render(terms, ops, o, c)) == target) (o, c),
      ];

  static bool isValidPair(int n, int open, int close) =>
      open >= 0 && close < n && close > open && !(open == 0 && close == n - 1);

  static List<(int, int)> validPairs(int n) => [
        for (var o = 0; o < n - 1; o++)
          for (var c = o + 1; c < n; c++)
            if (isValidPair(n, o, c)) (o, c),
      ];

  /// 괄호식 글. [open] 항 앞에 `(`, [close] 항 뒤에 `)`를 넣는다(둘 다 null이면 괄호 없음).
  static String render(List<int> terms, List<String> ops, int? open, int? close) {
    final b = StringBuffer();
    for (var i = 0; i < terms.length; i++) {
      if (i > 0) b.write(' ${ops[i - 1]} ');
      if (i == open) b.write('(');
      b.write(terms[i]);
      if (i == close) b.write(')');
    }
    return b.toString();
  }

  /// 학생이 고른 자리의 제출 글.
  String submission(int open, int close) => render(terms, ops, open, close);

  @override
  String get key => 'paren|$plain|$target';

  /// 고를 수 있는 자리의 괄호식이고, 그 계산 값이 목표값이면 정답.
  @override
  bool isCorrect(String input) {
    final v = input.trim();
    final ok = pairs.any((p) => render(terms, ops, p.$1, p.$2) == v);
    return ok && elemIntEval(v) == target;
  }

  /// 계산 순서 설명: 「① 4 + 3 = 7 ② 7 × 5 = 35 ③ 35 − 6 = 29」.
  static String steps(List<int> terms, List<String> ops, int? open, int? close) {
    final nums = [...terms];
    final o = [...ops];
    final out = <String>[];
    // 괄호 안을 먼저 줄인다.
    int reduce(int from, int to) {
      // [from, to] 항 구간을 계산 순서대로 줄이고, 줄어든 뒤의 끝 번호를 돌려준다.
      var end = to;
      for (final group in [
        ['×', '÷'],
        ['+', '−'],
      ]) {
        var k = from;
        while (k < end) {
          if (group.contains(o[k])) {
            final a = nums[k], b = nums[k + 1];
            final v = switch (o[k]) {
              '×' => a * b,
              '÷' => b != 0 && a % b == 0 ? a ~/ b : -1,
              '+' => a + b,
              _ => a - b,
            };
            out.add('$a ${o[k]} $b = $v');
            nums[k] = v;
            nums.removeAt(k + 1);
            o.removeAt(k);
            end--;
          } else {
            k++;
          }
        }
      }
      return end;
    }

    if (open != null && close != null) reduce(open, close);
    reduce(0, nums.length - 1);
    const marks = ['①', '②', '③', '④', '⑤'];
    return [for (var i = 0; i < out.length; i++) '${marks[i % marks.length]} ${out[i]}'].join('  ');
  }
}
