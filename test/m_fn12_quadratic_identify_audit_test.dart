import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/quadratic_identify.dart';

bool _isQuadraticEquation(String eq) {
  final reading = readQuadraticIdentifyExpression(eq);
  expect(reading, isNotNull, reason: '판별 불가: $eq');
  return reading!.isQuadratic;
}

void main() {
  test('이차함수 보기 목록은 전개해서 차수가 갈린다', () {
    final catalog = quadraticIdentifyCatalog();
    expect(catalog.length, greaterThanOrEqualTo(80));
    expect(catalog.toSet().length, catalog.length);
    for (final equation in catalog) {
      expect(
        readQuadraticIdentifyExpression(equation),
        isNotNull,
        reason: equation,
      );
    }
    void expectDegree(String equation, int? degree, bool quadratic) {
      final reading = readQuadraticIdentifyExpression(equation);
      expect(reading, isNotNull, reason: equation);
      expect(reading!.degree, degree, reason: '${reading.note}\n$equation');
      expect(reading.isQuadratic, quadratic, reason: reading.note);
    }

    expectDegree('y = (x+1)² - x²', 1, false);
    expectDegree('y = (x²-4)/(x-2)  (x≠2)', 1, false);
    expectDegree('y = (x+1)(x²-x+1)', 3, false);
    expectDegree('y = 3x(x-2)-2x²', 2, true);
    expectDegree('y = (x+2)² - (x²+4x)', 0, false);
    expectDegree('y = 4/x', null, false);
    expectDegree('y = -2(x+1)² + 2x²', 1, false);
    expectDegree('y = (x²+x)/x  (x≠0)', 1, false);
  });

  final gen = FunctionProblemGenerator();

  List<String> optionsOf(String question) => question
      .split('\n')
      .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
      .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
      .toList();

  test('M-FN-12: 발문과 정답 유형이 일치하고 오답 유형이 반대', () {
    final ps = gen.generate('M-FN-12', 60);
    expect(ps.length, 60);

    var askIs = 0;
    var askNot = 0;
    var decoyCorrect = 0;
    var cubicCorrect = 0;
    var rationalCorrect = 0;
    var plainCorrect = 0;
    final equations = <String>{};
    final slots = <int>{};
    for (final p in ps) {
      final stem = p.question.split('\n').first;
      final opts = optionsOf(p.question);
      expect(opts.length, 4, reason: p.question);
      expect(opts.toSet().length, 4, reason: '중복 보기\n${p.question}');

      final ans = int.parse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
      slots.add(ans);
      final chosen = opts[ans - 1];
      equations.addAll(opts);
      final chosenIsQuad = _isQuadraticEquation(chosen);

      if (stem.contains('이차함수인')) {
        askIs++;
        expect(
          chosenIsQuad,
          isTrue,
          reason: '이차함수인 것을 물었는데 정답이 이차 아님: $chosen\n${p.question}',
        );
        final disguised = <String>[];
        for (var i = 0; i < opts.length; i++) {
          if (i == ans - 1) continue;
          expect(
            _isQuadraticEquation(opts[i]),
            isFalse,
            reason: '오답도 이차: ${opts[i]}\n${p.question}',
          );
          if (opts[i].contains('²')) disguised.add(opts[i]);
        }
        expect(disguised, isNotEmpty, reason: 'x²이 있는 오답이 없음\n${p.question}');
      } else if (stem.contains('이차함수가 아닌')) {
        askNot++;
        expect(
          chosenIsQuad,
          isFalse,
          reason: '이차가 아닌 것을 물었는데 정답이 이차: $chosen\n${p.question}',
        );
        if (chosen.contains('²')) decoyCorrect++;
        if (chosen.contains('³')) cubicCorrect++;
        if (chosen.contains('/')) rationalCorrect++;
        if (!chosen.contains('²') &&
            !chosen.contains('³') &&
            !chosen.contains('/') &&
            !chosen.contains('(')) {
          plainCorrect++;
        }
        for (var i = 0; i < opts.length; i++) {
          if (i == ans - 1) continue;
          expect(
            _isQuadraticEquation(opts[i]),
            isTrue,
            reason: '오답이 이차 아님: ${opts[i]}\n${p.question}',
          );
        }
      } else {
        fail('알 수 없는 발문: $stem');
      }

      expect(
        p.explanation.contains(chosen) || p.explanation.contains('정답:'),
        isTrue,
      );
    }
    expect(askIs, greaterThan(0));
    expect(askNot, greaterThan(0));
    expect(equations.length, greaterThanOrEqualTo(80));
    expect(slots, {1, 2, 3, 4});
    expect(decoyCorrect, greaterThan(0));
    expect(cubicCorrect, greaterThan(0));
    expect(rationalCorrect, greaterThan(0));
    expect(plainCorrect, greaterThan(0));
  });
}
