import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/mixed_number_choice.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 대분수 답 문항 → 5지선다 (2026-11-13 사용자 결정)
const _mixedLevels = ['add_16', 'add_20', 'sub_20', 'E-FM-02', 'E-FM-05'];

final _optionLine = RegExp(r'^\s*(\d+)\.\s*(.+?)\s*$');

List<String> _options(MathProblem p) => [
  for (final line in p.question.split('\n'))
    if (_optionLine.firstMatch(line) case final m?) m.group(2)!,
];

(int, int) _value(String s) {
  final t = s.trim();
  final mixed = RegExp(r'^(\d+)\s+(\d+)/(\d+)$').firstMatch(t);
  if (mixed != null) {
    final d = int.parse(mixed.group(3)!);
    return (
      int.parse(mixed.group(1)!) * d + int.parse(mixed.group(2)!),
      d,
    );
  }
  final frac = RegExp(r'^(\d+)/(\d+)$').firstMatch(t);
  if (frac != null) {
    return (int.parse(frac.group(1)!), int.parse(frac.group(2)!));
  }
  return (int.parse(t), 1);
}

bool _sameValue((int, int) a, (int, int) b) => a.$1 * b.$2 == b.$1 * a.$2;

void _expectValidChoice(MathProblem p, {String? expectedCorrect}) {
  expect(multipleChoiceOptionCount(p), 5, reason: p.question);
  final options = _options(p);
  expect(options.length, 5, reason: p.question);
  expect(options.toSet().length, 5, reason: '보기 글자 중복: $options');
  final idx = int.parse(p.answer);
  expect(idx, inInclusiveRange(1, 5));
  final correct = options[idx - 1];
  if (expectedCorrect != null) {
    expect(correct, expectedCorrect, reason: p.question);
  } else {
    // 생성기 문항: 정답 보기는 풀이에 적힌 답과 같다.
    expect(p.explanation.contains(correct), isTrue, reason: '${p.question}\n${p.explanation}');
  }
  final cv = _value(correct);
  final sameAsCorrect = [
    for (final o in options)
      if (_sameValue(_value(o), cv)) o,
  ];
  // 값이 같은 보기는 정답 하나뿐. 「대분수로」 문항만 같은 값 가분수 1개 허용.
  if (MixedNumberChoice.asksMixedForm(p.question)) {
    expect(sameAsCorrect.length, lessThanOrEqualTo(2), reason: '$options');
    for (final o in sameAsCorrect) {
      if (o != correct) expect(o, matches(RegExp(r'^\d+/\d+$')));
    }
  } else {
    expect(sameAsCorrect, [correct], reason: '$options');
  }
  // 오답끼리도 값이 겹치지 않는다.
  final values = <(int, int)>[];
  for (final o in options) {
    final v = _value(o);
    final r = (v.$1 ~/ gcd(v.$1, v.$2), v.$2 ~/ gcd(v.$1, v.$2));
    if (o != correct && _sameValue(v, cv)) continue;
    expect(values.contains(r), isFalse, reason: '값 중복: $options');
    values.add(r);
  }
  // 모든 보기는 깔끔한 수: 양수, 분수 부분 기약, 분모 2 이상.
  for (final o in options) {
    final v = _value(o);
    expect(v.$1, greaterThan(0), reason: o);
    expect(v.$2, lessThanOrEqualTo(20), reason: '분모 20 이하: $o');
    final mixed = RegExp(r'^(\d+)\s+(\d+)/(\d+)$').firstMatch(o);
    if (mixed != null) {
      final n = int.parse(mixed.group(2)!);
      final d = int.parse(mixed.group(3)!);
      expect(n, lessThan(d), reason: o);
      expect(gcd(n, d), 1, reason: o);
    }
  }
}

void main() {
  group('MixedNumberChoice.convert', () {
    test('대분수 답 → 5지선다, 정답 1개, 중복 없음', () {
      final r = Random(7);
      for (var i = 0; i < 400; i++) {
        final d = 2 + r.nextInt(11);
        var n = 1 + r.nextInt(d - 1);
        while (gcd(n, d) != 1) {
          n = 1 + r.nextInt(d - 1);
        }
        final w = 1 + r.nextInt(12);
        final tag = i.isEven ? ' (대분수로)' : '';
        final p = MathProblem(
          question: '어떤 수 = ?$tag',
          answer: '$w $n/$d',
          explanation: '풀이',
        );
        final c = MixedNumberChoice.convert(p, r);
        _expectValidChoice(c, expectedCorrect: '$w $n/$d');
        expect(c.explanation, '풀이');
        expect(c.multipleChoiceGridLayout, isTrue);
      }
    });

    test('대분수가 아닌 답은 그대로 (키패드 유지)', () {
      for (final a in ['3', '7/4', '2/5', '12']) {
        final p = MathProblem(question: '?', answer: a, explanation: '');
        expect(identical(MixedNumberChoice.convert(p, Random(1)), p), isTrue);
      }
    });

    test('식에서 읽은 실수 보기: 분모끼리 더함·자연수만 곱함', () {
      final add = MixedNumberChoice.distractors(
        whole: 5,
        numerator: 2,
        denominator: 7,
        question: '2 4/7 + 2 5/7 = ?',
        random: Random(3),
      );
      // 분모끼리 더함: 4 9/14
      expect(add, contains('4 9/14'));
      // 분모가 20을 넘는 실수 보기는 빠진다: 1 8/11 + 2 7/11 → 3 15/22 제외
      final big = MixedNumberChoice.distractors(
        whole: 4,
        numerator: 4,
        denominator: 11,
        question: '1 8/11 + 2 7/11 = ?',
        random: Random(3),
      );
      expect(big, isNot(contains('3 15/22')));
      expect(big.length, greaterThanOrEqualTo(4));
      final mul = MixedNumberChoice.distractors(
        whole: 17,
        numerator: 1,
        denominator: 3,
        question: '2 1/6 × 8 = ?',
        random: Random(3),
      );
      // 2 1/6 × 8 = 17 1/3, 자연수만 곱하면 16 1/6
      expect(mul, contains('16 1/6'));
    });
  });

  group('초등 대분수 답 단원 → 생성기 결과', () {
    final g = MathProblemGenerator();
    for (final id in _mixedLevels) {
      test('$id: 대분수 답이 키패드로 남지 않고 모두 5지선다', () {
        var mc = 0;
        for (var round = 0; round < 5; round++) {
          for (final p in g.generate(id, 40)) {
            expect(
              MixedNumberChoice.isMixedAnswer(p.answer),
              isFalse,
              reason: '$id ${p.question} → ${p.answer}',
            );
            if (multipleChoiceOptionCount(p) == 5 &&
                p.question.contains('(답: 번호만 1~5)')) {
              _expectValidChoice(p);
              mc++;
            }
          }
        }
        expect(mc, greaterThan(0), reason: id);
      });
    }
  });

  group('대분수 꼴 요구 판정', () {
    test('「대분수 2 5/6를 2로 나누면」은 꼴 요구가 아님 → 가분수 모범답 맞음', () {
      const q = '대분수 2 5/6를 2로 나누면 얼마인가요?';
      final f = numericAnswerFormatFromQuestion(q);
      expect(f?.requireMixed ?? false, isFalse);
      expect(numericAnswersEqual('17/12', '17/12', format: f), isTrue);
    });

    test('「(대분수로)」는 꼴 요구 유지', () {
      final f = numericAnswerFormatFromQuestion('7/3 × 5 = ? (대분수로)');
      expect(f?.requireMixed, isTrue);
      expect(numericAnswersEqual('11 2/3', '35/3', format: f), isFalse);
      expect(numericAnswersEqual('11 2/3', '11 2/3', format: f), isTrue);
    });

    test('모범답안 글자는 꼴 검사로 틀리지 않음', () {
      final f = numericAnswerFormatFromQuestion('합을 대분수로 나타내세요.');
      expect(numericAnswersEqual('17/12', '17/12', format: f), isTrue);
      expect(numericAnswersEqual('2/9', '2/9', format: f), isTrue);
    });
  });

  testWidgets('보기 글자는 분수 꼴로 조판(빗금 글자 없음)', (tester) async {
    for (final option in ['2 1/3', '17/12', '3 15/22', '5']) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MathExpressionDisplay(
                expression: option,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
      );
      final texts = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((w) => w.text.toPlainText())
          .join('|');
      expect(texts.contains('/'), isFalse, reason: '$option → $texts');
    }
  });
}
