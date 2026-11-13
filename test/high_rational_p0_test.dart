import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_rational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 유리식 문항의 정답을 x에 수를 넣어 직접 확인한다.
void main() {
  group('H-FN-47 덧셈·뺄셈 정답을 수치 대입으로 확인', () {
    for (final seed in [1, 7, 20261016, 42, 99]) {
      test('seed $seed', () {
        final ps = HighFunctionProblemGenerator(
          random: Random(seed),
        ).generate('H-FN-47', 24);
        expect(ps, isNotEmpty);
        for (final p in ps) {
          _checkByValue(p);
        }
      });
    }
  });

  test('유리식 덧셈·뺄셈은 두 분수 사이 연산 부호를 독립적으로 표시한다', () {
    final ps = HighFunctionProblemGenerator(
      random: Random(20261019),
    ).generate('H-FN-47', 24);
    final questions = ps.map((p) => p.question).toList();
    expect(questions.any((q) => q.contains(') + (')), isTrue);
    expect(questions.any((q) => q.contains(') − (')), isTrue);
    expect(
      questions.any((q) => RegExp(r'/[+−]\(').hasMatch(q)),
      isFalse,
      reason: '연산 부호가 두 번째 분수의 분자에 붙으면 안 됩니다.',
    );
    expect(questions.any((q) => RegExp(r'\)\s*[+−]\s*\(').hasMatch(q)), isTrue);
  });

  test('H-FN-02 곱셈·나눗셈 정답을 수치 대입으로 확인', () {
    for (final seed in [3, 11, 2026]) {
      final ps = HighFunctionProblemGenerator(
        random: Random(seed),
      ).generate('H-FN-02', 24);
      for (final p in ps) {
        _checkByValue(p);
      }
    }
  });

  test('유리 칸 보기: 5개·서로 다른 값·표기 정리·맥락 없는 보기 없음', () {
    for (final id in HighFunctionProblemGenerator.rationalLevelIds) {
      final ps = HighFunctionProblemGenerator(
        random: Random(5),
      ).generate(id, 20);
      for (final p in ps) {
        final options = _options(p);
        expect(options.length, 5, reason: p.question);
        final keys = options.map(choiceValueKey).toSet();
        expect(keys.length, 5, reason: '같은 값의 보기: ${p.question}');
        final text = '${p.question}\n${p.explanation}';
        expect(
          RegExp(r'\+\s?[−-]|[−-]\s?[−-]|x−0|\)\+0(?![\d.,/])').hasMatch(text),
          isFalse,
          reason: text,
        );
        expect(
          p.question.contains('-'),
          isFalse,
          reason: '빼기 기호 통일: ${p.question}',
        );
        expect(p.question.contains('적분'), isFalse);
        for (final o in options) {
          expect(
            RegExp(r'^\d+/\d+$').hasMatch(o) && _isReducible(o),
            isFalse,
            reason: '약분 안 된 분수: $o',
          );
        }
      }
    }
  });

  test('정답이 혼자 가장 긴 보기인 비율은 30% 이하', () {
    var total = 0;
    var longest = 0;
    for (final id in HighFunctionProblemGenerator.rationalLevelIds) {
      for (final seed in [1, 2, 3]) {
        final ps = HighFunctionProblemGenerator(
          random: Random(seed),
        ).generate(id, 20);
        for (final p in ps) {
          final options = _options(p);
          final i = int.parse(p.answer) - 1;
          final len = options[i].length;
          total++;
          if (options.asMap().entries.every(
            (e) => e.key == i || e.value.length < len,
          )) {
            longest++;
          }
        }
      }
    }
    expect(total, greaterThan(100));
    expect(longest / total, lessThanOrEqualTo(0.30), reason: '$longest/$total');
  });

  test('표기 정리 함수', () {
    expect(tidyMathNotation('y=2/(x−1)+-1'), 'y=2/(x−1)−1');
    expect(tidyMathNotation('y=2/(x-1)+0', unifyMinus: true), 'y=2/(x−1)');
    expect(tidyMathNotation('y=2/(x−-1)'), 'y=2/(x+1)');
    expect(tidyMathNotation('(x−0)'), 'x');
    expect(reduceStandaloneFractions('4/2'), '2');
    expect(reduceStandaloneFractions('3/−6'), '−1/2');
    expect(reduceStandaloneFractions('1/(x−2)'), '1/(x−2)');
    expect(choiceValueKey('4/2'), choiceValueKey('2'));
  });

  test('칠판: 그림은 한 장, 단원에 맞는 그림', () {
    const expected = {
      3: 'hfn_rat_base',
      4: 'hfn_rat_a',
      5: 'hfn_rat_std',
      6: 'hfn_rat_intercept',
      7: 'hfn_rat_quad',
      49: 'hfn_rat_convert',
      8: 'hfn_rat_overlap',
      9: 'hfn_rat_std',
      10: null,
      50: null,
      51: 'hfn_rat_std',
    };
    expected.forEach((n, marker) {
      final diagrams = HighRationalTheoryPages.pages(
        n,
      ).where((page) => page.startsWith('__DIAGRAM:')).toList();
      if (marker == null) {
        expect(diagrams, isEmpty, reason: '$n');
      } else {
        expect(diagrams, ['__DIAGRAM:${marker}__'], reason: '$n');
      }
    });
  });

  test('재시도 문항은 같은 칸의 OX 자리에만 붙는다', () {
    for (final (id, n, idx) in [
      ('H-FN-01', 1, 2),
      ('H-FN-01', 1, 3),
      ('H-FN-01', 1, 4),
      ('H-FN-02', 2, 4),
      ('H-FN-02', 2, 5),
      ('H-FN-02', 2, 6),
      ('H-FN-02', 2, 7),
      ('H-FN-03', 3, 2),
      ('H-FN-03', 3, 3),
    ]) {
      final page = HighRationalTheoryPages.pages(n)[idx];
      expect(page.startsWith('__DIAGRAM'), isFalse, reason: '$id $idx');
      expect(
        page.contains('맞다') || page.contains('개념문제'),
        isTrue,
        reason: '$id $idx 는 문제 칸이어야 함',
      );
      expect(
        HighRationalTheoryPages.retryProblem(id, idx, previousStem: ''),
        isNotNull,
        reason: '$id $idx',
      );
    }
  });
}

bool _isReducible(String f) {
  final parts = f.split('/').map(int.parse).toList();
  // 분모 0은 약분할 수 있는 분수가 아니다. a/0은 값이 없는 식이다.
  if (parts[1] == 0) return false;
  int g(int a, int b) => b == 0 ? a : g(b, a % b);
  return g(parts[0], parts[1]) != 1 || parts[1] == 1;
}

List<String> _options(MathProblem problem) => RegExp(
  r'^\d+\. (.+)$',
  multiLine: true,
).allMatches(problem.question).map((m) => m.group(1)!.trim()).toList();

void _checkByValue(MathProblem p) {
  final line = p.question.split('\n').first;
  final options = _options(p);
  final choice = options[int.parse(p.answer) - 1];
  final m = RegExp(r'^(.+?) (?:를|에서|의) ').firstMatch(line);
  expect(m, isNotNull, reason: line);
  final expr = m!.group(1)!;
  final poles = RegExp(
    r'x[−-](\d+)',
  ).allMatches(expr).map((e) => int.parse(e.group(1)!)).toSet();
  if (line.contains('제외해야 하는 x')) {
    final nums = RegExp(
      r'\d+',
    ).allMatches(choice).map((e) => int.parse(e.group(0)!)).toSet();
    expect(nums, poles, reason: line);
    return;
  }
  for (final x in [7.5, -3.25, 11.0, 0.5]) {
    final lhs = _Eval(expr).value(x);
    if (line.contains('통분한 분자')) {
      var den = 1.0;
      for (final u in poles) {
        den *= x - u;
      }
      expect(
        _Eval(choice).value(x),
        closeTo(lhs * den, 1e-6),
        reason: '$line → $choice',
      );
    } else {
      expect(
        _Eval(choice).value(x),
        closeTo(lhs, 1e-6),
        reason: '$line → $choice',
      );
    }
  }
  // 오답 보기는 정답과 값이 달라야 한다.
  for (final o in options) {
    if (o == choice) continue;
    if (!RegExp(r'^[\dx()+−\-/²·]+$').hasMatch(o)) continue;
    final same = [7.5, -3.25, 11.0].every((x) {
      final lhs = _Eval(expr).value(x);
      var target = lhs;
      if (line.contains('통분한 분자')) {
        for (final u in poles) {
          target *= x - u;
        }
      }
      return (_Eval(o).value(x) - target).abs() < 1e-9;
    });
    expect(same, isFalse, reason: '오답이 정답과 같은 값: $line → $o');
  }
}

/// + − · / ( ) x ² 와 생략된 곱셈을 다루는 작은 계산기.
class _Eval {
  _Eval(String raw) : s = raw.replaceAll('−', '-').replaceAll(' ', '');
  final String s;
  int i = 0;
  late double x;

  double value(double at) {
    x = at;
    i = 0;
    final v = _sum();
    if (i != s.length) throw FormatException('남은 글자: ${s.substring(i)} in $s');
    return v;
  }

  double _sum() {
    var v = _term();
    while (i < s.length && (s[i] == '+' || s[i] == '-')) {
      final op = s[i++];
      final t = _term();
      v = op == '+' ? v + t : v - t;
    }
    return v;
  }

  double _term() {
    var v = _unary();
    while (i < s.length) {
      final c = s[i];
      if (c == '/' || c == '÷') {
        i++;
        v /= _unary();
      } else if (c == '·' || c == '×') {
        i++;
        v *= _unary();
      } else if (c == '(' || c == 'x' || RegExp(r'\d').hasMatch(c)) {
        v *= _unary();
      } else {
        break;
      }
    }
    return v;
  }

  double _unary() {
    if (s[i] == '-') {
      i++;
      return -_unary();
    }
    return _power();
  }

  double _power() {
    var v = _atom();
    while (i < s.length && s[i] == '²') {
      i++;
      v = v * v;
    }
    return v;
  }

  double _atom() {
    final c = s[i];
    if (c == '(') {
      i++;
      final v = _sum();
      expect(s[i], ')', reason: s);
      i++;
      return v;
    }
    if (c == 'x') {
      i++;
      return x;
    }
    final m = RegExp(r'\d+').matchAsPrefix(s, i);
    if (m == null) throw FormatException('읽을 수 없음: ${s.substring(i)} in $s');
    i = m.end;
    return double.parse(m.group(0)!);
  }
}
