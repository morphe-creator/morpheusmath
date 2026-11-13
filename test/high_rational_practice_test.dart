import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  test('절편과 사분면 계산', () {
    expect(rationalXIntercept(2, 1, 1), -1);
    expect(rationalYIntercept(2, 1, 1), -1);
    expect(rationalXIntercept(3, 2, 0), isNull);
    expect(rationalYIntercept(3, 0, 2), isNull);
    expect(rationalXIntercept(2, 0, 1), -2);
    expect(rationalYIntercept(2, 1, 0), -2);
    expect(rationalXIntercept(4, -2, -1), 2);
    expect(rationalYIntercept(4, -2, 1), 3);
    expect(rationalQuadrantName(1, 1), '제1사분면');
    expect(rationalQuadrantName(-1, 1), '제2사분면');
    expect(rationalQuadrantName(-1, -1), '제3사분면');
    expect(rationalQuadrantName(1, -1), '제4사분면');
    expect(rationalQuadrantName(0, 3), '축');
  });

  test('유리식3·4와 유리함수6·10·11 연산은 풀이가 맞다', () {
    const expected = {
      'H-FN-47': {'더하기', '빼기', '합약분', '합비약분', '제외', '분자'},
      'H-FN-48': {'변형', '공식', '소거', '계수', '정의역', '합'},
      'H-FN-49': {'점근선쌍', '중심', '표준형', '치역', '수평점근선'},
      'H-FN-50': {'조건', '개수'},
      'H-FN-51': {'농도', '회비', '속력', '평균비용'},
    };
    final banned = RegExp('대응 기계|입력|출력');
    for (final entry in expected.entries) {
      final id = entry.key;
      final ps = HighFunctionProblemGenerator(
        random: Random(20261014),
      ).generate(id, 24);
      expect(ps.length, 24, reason: id);
      final stems = ps.map(_stem).toSet();
      expect(stems.length, greaterThanOrEqualTo(20), reason: id);
      final seen = <String>{};
      for (final problem in ps) {
        final text = '${problem.question}\n${problem.explanation}';
        expect(banned.hasMatch(text), isFalse, reason: text);
        final pane = DualPaneText.tryParse(problem.explanation);
        expect(pane, isNotNull, reason: problem.explanation);
        // 47~51 해설은 반말로 쓴다.
        expect(
          RegExp('니다|세요|시다').hasMatch(pane!.right),
          isFalse,
          reason: pane.right,
        );
        expect(RegExp('요[.!?]').hasMatch(pane.right), isFalse, reason: pane.right);
        final options = _options(problem);
        expect(options.length, 5, reason: problem.question);
        expect(options.toSet().length, 5, reason: problem.question);
        final answer = int.parse(problem.answer);
        expect(answer, inInclusiveRange(1, 5));
        final choice = options[answer - 1];
        final tag = _check(id, problem, choice);
        seen.add(tag);
        if (id == 'H-FN-47' || id == 'H-FN-48') {
          expect(problem.geometryExtras, isNull, reason: problem.question);
        } else {
          expect(problem.geometryExtras, isNotNull, reason: problem.question);
        }
      }
      expect(seen, entry.value, reason: id);
    }
  });

  test('유리함수12 종합에 통분·부분분수·사분면·절편·겹침이 섞인다', () {
    final ps = HighFunctionProblemGenerator(
      random: Random(20261014),
    ).generate('H-FN-11', 24);
    expect(ps.length, greaterThanOrEqualTo(20));
    final blob = ps
        .map((problem) => '${problem.question}\n${problem.explanation}')
        .join('\n');
    expect(blob.contains('통분'), isTrue);
    expect(blob.contains('부분분수'), isTrue);
    expect(blob.contains('사분면'), isTrue);
    expect(blob.contains('절편'), isTrue);
    expect(blob.contains('겹'), isTrue);
  });

  test('유리함수 고르기는 유형 번호 없이 다항식과 분수가 섞인다', () {
    final ps = HighFunctionProblemGenerator(
      random: Random(7),
    ).generate('H-FN-03', 12);
    expect(ps.length, 12);
    final answers = <int>{};
    var withSlash = 0;
    var polynomial = 0;
    var graphPicks = 0;
    for (final problem in ps) {
      expect(problem.question.contains('유형'), isFalse);
      if (!problem.question.contains('유리함수인 것을')) {
        // (2) 그래프 보고 식 고르기: 오른쪽에 유리함수 그래프, 식은 숨김.
        expect(problem.question.contains('이 그래프의 식으로 알맞은 것은?'), isTrue,
            reason: problem.question);
        final extras = problem.geometryExtras;
        expect(extras, isNotNull, reason: problem.question);
        expect(extras!.kind, GeometryDiagramKind.rationalLimitGraph);
        expect(extras.labels.first, isEmpty, reason: problem.question);
        final options = _options(problem);
        expect(options.toSet(), hasLength(5), reason: problem.question);
        final picked = _aqp(options[int.parse(problem.answer) - 1].substring(2));
        expect(extras.markedSides.take(4).toList(),
            ['aqp', '${picked.a}', '${picked.p}', '${picked.q}']);
        expect(problem.question.replaceAll('−', '-').contains('x=${picked.p}, y=${picked.q}'), isTrue,
            reason: problem.question);
        graphPicks++;
        continue;
      }
      // (1) 유리함수 고르기: 식만 보여 주고 그래프는 없다.
      expect(problem.geometryExtras, isNull, reason: problem.question);
      final options = _options(problem);
      expect(options, hasLength(5), reason: problem.question);
      expect(options.toSet(), hasLength(5), reason: problem.question);
      final answer = int.parse(problem.answer);
      expect(answer, inInclusiveRange(1, 5));
      answers.add(answer);
      final chosen = options[answer - 1];
      expect(_nonRationalChoice(chosen), isFalse, reason: problem.question);
      for (final option in options) {
        if (option == chosen) continue;
        expect(_nonRationalChoice(option), isTrue, reason: problem.question);
      }
      if (chosen.contains('/')) {
        withSlash++;
      } else {
        polynomial++;
      }
      expect(problem.explanation.contains('다항식'), isTrue);
    }
    expect(withSlash, greaterThan(0));
    expect(polynomial, greaterThan(0));
    expect(answers.length, greaterThanOrEqualTo(3));
    expect(graphPicks, greaterThan(0));
    expect(graphPicks, lessThan(ps.length));
    expect(ps.map((problem) => problem.question).toSet(), hasLength(12));
  });

  test('유리식2 곱셈·나눗셈은 분수의 곱셈·나눗셈 구조를 따른다', () {
    final ps = HighFunctionProblemGenerator(
      random: Random(20261014),
    ).generate('H-FN-02', 24);
    expect(ps.length, 24);
    expect(ps.every((problem) => problem.geometryExtras == null), isTrue);
    final blob = ps
        .map((problem) => '${problem.question}\n${problem.explanation}')
        .join('\n');
    expect(blob.contains('·'), isTrue);
    expect(blob.contains('÷'), isTrue);
    expect(blob.contains('분수'), isTrue);
  });

  testWidgets('유리 구멍과 점근선 그림이 예외 없이 그려진다', (tester) async {
    const figures = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['(x²-1)/(x-1)', 'continuous', '1', 'x+1'],
        markedSides: ['removable', '1', '2'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['(x²-1)/(x-1)', 'removable', '1', 'x+1', 'lim=2'],
        markedSides: ['removable', '1', '2'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['2/(x-1)+1', 'teach'],
        markedSides: ['aqp', '2', '1', '1'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['-2/(x+1)+3', 'teach'],
        markedSides: ['aqp', '-2', '-1', '3'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['3/(x-2)-1', 'teach'],
        markedSides: ['aqp', '3', '2', '-1'],
      ),
    ];
    for (final extras in figures) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 280,
              child: GeometryDiagramPanel(extras: extras, expand: true),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}

String _stem(MathProblem problem) {
  final question = problem.question;
  final cut = question.indexOf('\n1.');
  return cut >= 0 ? question.substring(0, cut) : question;
}

String _line(MathProblem problem) =>
    problem.question.split('\n').first.trim().replaceAll('−', '-');

List<String> _options(MathProblem problem) =>
    RegExp(r'^\d+\. (.+)$', multiLine: true)
        .allMatches(problem.question)
        .map((match) => match.group(1)!.trim().replaceAll('−', '-'))
        .toList();

bool _nonRationalChoice(String choice) {
  return choice.contains('√') ||
      choice.contains('ˣ') ||
      choice.contains('log') ||
      choice.contains('ln') ||
      choice.contains('|') ||
      choice.contains('sin') ||
      choice.contains('cos') ||
      choice.contains('tan');
}

({int a, int p, int q}) _aqp(String formula) {
  final match = RegExp(
    r'^(-?\d+)/(x|\(x([+-]\d+)\))([+-]\d+)?$',
  ).firstMatch(formula);
  expect(match, isNotNull, reason: formula);
  final a = int.parse(match!.group(1)!);
  final p = match.group(2) == 'x' ? 0 : -int.parse(match.group(3)!);
  final q = match.group(4) == null ? 0 : int.parse(match.group(4)!);
  return (a: a, p: p, q: q);
}

(int, int) _linear(String raw) {
  if (!raw.contains('x')) return (0, int.parse(raw));
  final match = RegExp(r'^(-?\d*)x([+-]\d+)?$').firstMatch(raw);
  expect(match, isNotNull, reason: raw);
  final head = match!.group(1)!;
  final coef = head.isEmpty
      ? 1
      : head == '-'
      ? -1
      : int.parse(head);
  final constant = match.group(2) == null ? 0 : int.parse(match.group(2)!);
  return (coef, constant);
}

void _graph(MathProblem problem, int a, int p, int q) {
  final extras = problem.geometryExtras;
  expect(extras, isNotNull, reason: problem.question);
  expect(extras!.kind, GeometryDiagramKind.rationalLimitGraph);
  expect(extras.markedSides, ['aqp', '$a', '$p', '$q']);
}

/// 분자가 식이면 (분자)/((x-u)(x-v)), 수 하나면 괄호 없이 c/((x-u)(x-v)).
RegExpMatch? _fractionMatch(String choice) {
  final match = RegExp(
    r'^(?:\((.+)\)|(-?\d+))/\(\(x-(\d+)\)\(x-(\d+)\)\)$',
  ).firstMatch(choice);
  if (match != null && match.group(1) != null) {
    expect(RegExp(r'^-?\d+$').hasMatch(match.group(1)!), isFalse,
        reason: '수 하나인 분자에 괄호: $choice');
  }
  return match;
}

String _fractionNumerator(RegExpMatch match) =>
    match.group(1) ?? match.group(2)!;

void _expectFraction(String choice, int u, int v, int coef, int constant) {
  final match = _fractionMatch(choice);
  expect(match, isNotNull, reason: choice);
  expect(int.parse(match!.group(3)!), u);
  expect(int.parse(match.group(4)!), v);
  final linear = _linear(_fractionNumerator(match));
  expect(linear.$1, coef, reason: choice);
  expect(linear.$2, constant, reason: choice);
}

String _check(String id, MathProblem problem, String choice) {
  final line = _line(problem);
  if (id == 'H-FN-47') return _checkArith(line, choice);
  if (id == 'H-FN-48') return _checkPartial(line, choice);
  if (id == 'H-FN-49') return _checkAsymptote(problem, line, choice);
  if (id == 'H-FN-50') return _checkLine(problem, line, choice);
  return _checkWord(problem, choice);
}

String _checkArith(String line, String choice) {
  final linearAdd = RegExp(
    r'^\(x\+1\)/\(x-(\d+)\)\s*\+\s*\(x\+2\)/\(x-(\d+)\) 를 통분하면\? \(x≠(\d+), x≠(\d+)\)$',
  ).firstMatch(line);
  if (linearAdd != null) {
    final u = int.parse(linearAdd.group(1)!);
    final v = int.parse(linearAdd.group(2)!);
    expect(linearAdd.group(3), '$u');
    expect(linearAdd.group(4), '$v');
    final expected = _quadraticText(2, 3 - u - v, -v - 2 * u);
    _expectFractionText(choice, u, v, expected);
    return '더하기';
  }
  final linearSub = RegExp(
    r'^\(x\+1\)/\(x-(\d+)\)\s*-\s*\(x\+2\)/\(x-(\d+)\) 를 통분하면\? \(x≠(\d+), x≠(\d+)\)$',
  ).firstMatch(line);
  if (linearSub != null) {
    final u = int.parse(linearSub.group(1)!);
    final v = int.parse(linearSub.group(2)!);
    expect(linearSub.group(3), '$u');
    expect(linearSub.group(4), '$v');
    final expected = _quadraticText(0, u - v - 1, 2 * u - v);
    _expectFractionText(choice, u, v, expected);
    return '빼기';
  }
  if (line.contains(' 를 간단히 하면?') && line.contains(')/((x-')) {
    expect(choice, startsWith('2/'));
    return '합약분';
  }
  final linearQuadratic = RegExp(
    r'^\(x\+1\)/\(\(x-(\d+)\)\(x-(\d+)\)\)\s*\+\s*\(?1\)?/\(x-(\d+)\) 를 통분하면\?$',
  ).firstMatch(line);
  if (linearQuadratic != null) {
    final u = int.parse(linearQuadratic.group(1)!);
    final v = int.parse(linearQuadratic.group(2)!);
    expect(linearQuadratic.group(3), '$u');
    _expectFractionText(choice, u, v, _quadraticText(0, 2, 1 - v));
    return '합비약분';
  }
  final add = RegExp(
    r'^1/\(x-(\d+)\)\+(\d+)/\(x-(\d+)\) 를 통분하면\? \(x≠(\d+), x≠(\d+)\)$',
  ).firstMatch(line);
  if (add != null) {
    final u = int.parse(add.group(1)!);
    final k = int.parse(add.group(2)!);
    final v = int.parse(add.group(3)!);
    expect(add.group(4), '$u');
    expect(add.group(5), '$v');
    _expectFraction(choice, u, v, 1 + k, -v - k * u);
    return '더하기';
  }
  final sub = RegExp(
    r'^(\d+)/\(x-(\d+)\)-(\d+)/\(x-(\d+)\) 를 통분하면\? \(x≠(\d+), x≠(\d+)\)$',
  ).firstMatch(line);
  if (sub != null) {
    final k = int.parse(sub.group(1)!);
    final u = int.parse(sub.group(2)!);
    expect(sub.group(3), '$k');
    final v = int.parse(sub.group(4)!);
    expect(sub.group(5), '$u');
    expect(sub.group(6), '$v');
    _expectFraction(choice, u, v, 0, -k * (v - u));
    return '빼기';
  }
  final mul = RegExp(
    r'^\(x-(\d+)\)/\(x-(\d+)\)·\(x-(\d+)\)/\(x-(\d+)\) 를 간단히 하면\?$',
  ).firstMatch(line);
  if (mul != null) {
    final u = mul.group(1)!;
    final v = mul.group(2)!;
    expect(mul.group(3), v);
    final w = mul.group(4)!;
    expect(choice, '(x-$u)/(x-$w)');
    expect(u, isNot(w));
    return '곱하기';
  }
  final div = RegExp(
    r'^\(x/\(x-(\d+)\)\)÷\(\(x-(\d+)\)/\(x-(\d+)\)\) 를 간단히 하면\? '
    r'\(x≠(\d+), x≠(\d+)\)$',
  ).firstMatch(line);
  if (div != null) {
    final u = div.group(1)!;
    final v = div.group(2)!;
    expect(div.group(3), u);
    expect(div.group(4), u);
    expect(div.group(5), v);
    expect(choice, 'x/(x-$v)');
    return '나누기';
  }
  final excluded = RegExp(r'1/\(x-(\d+)\)\+(\d+)/\(x-(\d+)\)').firstMatch(line);
  if (excluded != null && line.contains('에서 제외해야 하는 x는?')) {
    expect(choice, '${excluded.group(1)} 와 ${excluded.group(3)}');
    return '제외';
  }
  final numer = RegExp(
    r'^1/\(x-(\d+)\)\+(\d+)/\(x-(\d+)\) 의 통분한 분자는\?$',
  ).firstMatch(line);
  if (numer != null) {
    final u = int.parse(numer.group(1)!);
    final v = int.parse(numer.group(3)!);
    expect(choice, _quadraticText(0, 3, -v - 2 * u));
    return '분자';
  }
  fail('확인하지 않은 유리식 연산: $line');
}

String _quadraticText(int a, int b, int c) {
  final terms = <String>[];
  if (a != 0)
    terms.add(
      a == 1
          ? 'x²'
          : a == -1
          ? '-x²'
          : '${a}x²',
    );
  if (b != 0) {
    terms.add('${b > 0 ? '+' : '-'}${b.abs() == 1 ? 'x' : '${b.abs()}x'}');
  }
  if (c != 0) terms.add(c > 0 ? '+$c' : '-${c.abs()}');
  if (terms.isEmpty) return '0';
  final joined = terms.join();
  return joined.startsWith('+') ? joined.substring(1) : joined;
}

void _expectFractionText(String choice, int u, int v, String numerator) {
  final match = _fractionMatch(choice);
  expect(match, isNotNull, reason: choice);
  expect(_fractionNumerator(match!), numerator);
  expect(match.group(3), '$u');
  expect(match.group(4), '$v');
}

String _checkPartial(String line, String choice) {
  if (line.contains('부분분수로 올바르게 변형한 것은')) {
    expect(RegExp(r'^-\d+/\(x-\d+\)\+\d+/\(x-\d+\)$').hasMatch(choice), isTrue);
    return '변형';
  }
  if (line.contains('부분분수 공식 중 옳은 것은')) {
    expect(choice, '1/(AB)=(1/(B-A))·(1/A-1/B)');
    return '공식';
  }
  if (line.contains('1/(1·2)+1/(2·3)+⋯+1/(') && line.endsWith('의 값은?')) {
    final match = RegExp(
      r'^(?:부분분수의 합 )?1/\(1·2\)\+1/\(2·3\)\+⋯\+1/\((\d+)·(\d+)\)의 값은\?$',
    ).firstMatch(line);
    expect(match, isNotNull, reason: line);
    final n = int.parse(match!.group(1)!);
    final denominator = int.parse(match.group(2)!);
    expect(denominator, n + 1);
    final expected = line.contains('1/(1·2)+1/(2·3)+⋯+1/(')
        ? (choice == '1-1/$denominator' || choice == '$n/$denominator')
        : false;
    expect(expected, isTrue, reason: choice);
    return choice == '1-1/$denominator' ? '소거' : '합';
  }
  if (line.contains('A와 B는?')) {
    expect(RegExp(r'^A=-?\d+, B=-?\d+$').hasMatch(choice), isTrue);
    return '계수';
  }
  if (line.contains('제외해야 하는 x의 값은?')) {
    expect(RegExp(r'^x≠\d+, x≠\d+$').hasMatch(choice), isTrue);
    return '정의역';
  }
  fail('확인하지 않은 부분분수: $line');
}

String _checkAsymptote(MathProblem problem, String line, String choice) {
  final pair = RegExp(r'^y=(.+) 의 점근선 쌍으로 옳은 것은\?$').firstMatch(line);
  if (pair != null) {
    final f = _aqp(pair.group(1)!);
    expect(choice, 'x=${f.p}, y=${f.q}');
    _graph(problem, f.a, f.p, f.q);
    return '점근선쌍';
  }
  final center = RegExp(
    r'^y=(.+) 의 수직점근선과 수평점근선의 교점은\?$',
  ).firstMatch(line);
  if (center != null) {
    final f = _aqp(center.group(1)!);
    expect(choice, '(${f.p}, ${f.q})');
    _graph(problem, f.a, f.p, f.q);
    return '중심';
  }
  final range = RegExp(r'^y=(.+) 의 치역으로 옳은 것은\?$').firstMatch(line);
  if (range != null) {
    final f = _aqp(range.group(1)!);
    expect(choice, 'y≠${f.q}');
    _graph(problem, f.a, f.p, f.q);
    return '치역';
  }
  final divided = RegExp(
    r'^\((.+)\)/\(x-(\d+)\) (를 표준형으로 고치면|의 수평점근선은)\?$',
  ).firstMatch(line);
  if (divided != null) {
    final (m, n) = _linear(divided.group(1)!);
    final pv = int.parse(divided.group(2)!);
    // (mx+n)/(x-pv) = m + (n+m·pv)/(x-pv)
    final rem = n + m * pv;
    _graph(problem, rem, pv, m);
    if (divided.group(3)!.startsWith('를')) {
      expect(choice, '$m+$rem/(x-$pv)');
      return '표준형';
    }
    expect(choice, 'y=$m');
    return '수평점근선';
  }
  fail('확인하지 않은 점근선: $line');
}

String _checkLine(MathProblem problem, String line, String choice) {
  final condition = RegExp(
    r'^y=(.+) 와 직선 y=(.+) 가 서로 다른 두 점에서 만나기 위한 m의 조건은\?$',
  ).firstMatch(line);
  if (condition != null) {
    final f = _aqp(condition.group(1)!);
    expect(choice, f.a > 0 ? 'm>0' : 'm<0');
    _graph(problem, f.a, f.p, f.q);
    return '조건';
  }
  final count = RegExp(r'^y=(.+) 와 직선 y=(.+) 의 교점의 개수는\?$').firstMatch(line);
  if (count != null) {
    final f = _aqp(count.group(1)!);
    final (m, b) = _linear(count.group(2)!);
    // a/(x-p)+q = mx+b → m·x² + (b-q-m·p)·x - p(b-q) - a = 0 (x=p는 해가 아니다)
    final bq = b - f.q;
    final d = (bq - m * f.p) * (bq - m * f.p) + 4 * m * (f.p * bq + f.a);
    final n = d > 0 ? 2 : (d == 0 ? 1 : 0);
    expect(choice, '$n개', reason: line);
    _graph(problem, f.a, f.p, f.q);
    return '개수';
  }
  fail('확인하지 않은 직선 조건: $line');
}

String _checkWord(MathProblem problem, String choice) {
  final q = problem.question.replaceAll('−', '-');
  expect(problem.geometryExtras, isNotNull, reason: q);
  final salt = RegExp(r'^소금 (\d+)g이 녹아 있는 소금물 (\d+)g').firstMatch(q);
  if (salt != null) {
    final s = int.parse(salt.group(1)!);
    final w = int.parse(salt.group(2)!);
    expect(choice, 'x=${w - 2 * s}일 때 y=50%이고, x가 커질수록 y는 100%에 가까워진다.');
    return '농도';
  }
  final bus = RegExp(r'버스 대여료는 (\d+)만 원').firstMatch(q);
  if (bus != null) {
    final fee = int.parse(bus.group(1)!);
    expect(choice, 'y≤5를 만족하는 최소의 x는 ${fee ~/ 3}이다.');
    return '회비';
  }
  final car = RegExp(r'^자동차가 (\d+)km를 .*준비 시간으로 (\d+)시간.*전체 소요 시간이 (\d+)시간 이하', dotAll: true)
      .firstMatch(q);
  if (car != null) {
    final dist = int.parse(car.group(1)!);
    final rest = int.parse(car.group(2)!);
    final limit = int.parse(car.group(3)!);
    expect(choice, 'x≥${dist ~/ (limit - rest)}');
    return '속력';
  }
  final cost = RegExp(r'고정 비용은 (\d+)원, 상품 1개당 추가 비용은 (\d+)원.*평균 비용이 (\d+)원 이하', dotAll: true)
      .firstMatch(q);
  if (cost != null) {
    final setup = int.parse(cost.group(1)!);
    final unit = int.parse(cost.group(2)!);
    final target = int.parse(cost.group(3)!);
    expect(choice, '${setup ~/ (target - unit)}개');
    return '평균비용';
  }
  fail('확인하지 않은 활용: $q');
}
