import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade4_term2.dart'
    show fracAnsQ;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';

ElemUnit _unit(int grade, String id) =>
    ElemCourses.forGrade(grade)!.units.singleWhere((u) => u.id == id);

Iterable<ElemStage> _stages(ElemUnit unit) =>
    [...unit.trees, unit.applied].expand((t) => t.stages);

// Read the displayed elementary form independently of the input grader.
(int, int) _fraction(String text) {
  final m = RegExp(r'^(?:(\d+)[과와]\s+)?(\d+)/(\d+)$').firstMatch(text);
  if (m == null) return (int.parse(text), 1);
  final denominator = int.parse(m[3]!);
  return (
    (int.tryParse(m[1] ?? '') ?? 0) * denominator + int.parse(m[2]!),
    denominator,
  );
}

bool _same((int, int) a, (int, int) b) => a.$1 * b.$2 == b.$1 * a.$2;

void _uniqueFractionOptions(ElemProblem p) {
  final choices = p.choices!;
  expect(choices.length, 3, reason: p.prompt);
  final answer = _fraction(p.answer);
  final values = choices.map(_fraction).toList();
  expect(values.where((v) => _same(v, answer)), hasLength(1), reason: p.prompt);
  for (var i = 0; i < values.length; i++) {
    for (var j = 0; j < i; j++) {
      expect(_same(values[i], values[j]), isFalse, reason: p.prompt);
    }
  }
}

bool _isRootPair(ElemProblem p) => p.answer.startsWith('±');
final _pairMarker = RegExp(r'^[±]\s*(?:√\{(\d+)\}|(\d+))$');
int? _pairSquared(String choice) {
  final m = _pairMarker.firstMatch(choice);
  if (m == null) return null;
  if (m[1] case final radicand?) return int.parse(radicand);
  final magnitude = int.parse(m[2]!);
  return magnitude * magnitude;
}

void _validRootPair(ElemProblem p) {
  expect(p.prompt, contains('두 제곱근을 모두 나타낸 것은?'));
  final radicand = int.parse(p.prompt.split('의 ').first);
  final options = p.choices!;
  expect(options, hasLength(5), reason: p.prompt);
  expect(options.toSet(), hasLength(5), reason: p.prompt);
  expect(options.where((x) => _pairSquared(x) == radicand), [p.answer]);
  for (final choice in options) {
    expect(choice, isNot(matches(RegExp(r'[−+-]\s*±|±\s*[−+-]'))));
  }
}

void main() {
  final fractions = _unit(4, 'g4-fracadd');
  final fractionStage = _stages(
    fractions,
  ).singleWhere((s) => s.typeId == 'E4-FRA-01-C');
  final squareRoots = _unit(9, 'm3-root');
  final rootStages = _stages(squareRoots)
      .where((s) => const ['M3-ROOT-01-C', 'M3-ROOT-01-C2'].contains(s.typeId))
      .toList();

  test(
    'Astra Q021: one correct value even with different fraction notation',
    () {
      final p = fractionStage.gen(Random(20291443), 0);
      expect(p.prompt, '9/10 + 2/10 = ?');
      expect(p.answer, '1과 1/10');
      expect(p.choices, isNot(contains('11/10')));
      _uniqueFractionOptions(p);
    },
  );

  test('Astra Q023: accepted reduced and unreduced inputs are unchanged', () {
    final p = fractionStage.gen(Random(20291445), 2);
    expect(p.prompt, '9/15 − 3/15 = ?');
    expect(p.answer, '6/15');
    expect(p.choices, isNull);
    for (final answer in ['6/15', '2/5']) {
      expect(
        ElemFractionPolicy.accepts(grade: 4, problem: p, input: answer),
        isTrue,
      );
    }
    expect(
      ElemFractionPolicy.accepts(grade: 4, problem: p, input: '2/15'),
      isFalse,
    );
  });

  test(
    'Astra Q056: no malformed signs; all handwritten distractors remain',
    () {
      final p = rootStages.first.gen(Random(20341223), 2);
      expect(p.prompt, '26의 두 제곱근을 모두 나타낸 것은?');
      expect(p.answer, '±√{26}');
      expect(p.choices, containsAll(['√{26}', '−√{26}', '±676', '±26']));
      _validRootPair(p);
      final inferred = choicesWith(
        Random(56),
        '±√{26}',
        ['√{26}', '−√{26}', '±676'],
        count: 5,
        padComputed: true,
      );
      expect(inferred, hasLength(5));
      expect(inferred, containsAll(['√{26}', '−√{26}', '±676']));
      expect(inferred, isNot(contains('−±√{26}')));
    },
  );

  test(
    '512 seeds × 4 operation forms: exact values and unchanged choice count',
    () {
      var multiple = 0;
      for (var seed = 0; seed < 512; seed++) {
        for (var form = 0; form < 4; form++) {
          final p = fractionStage.gen(Random(seed), form);
          if (p.choices != null) {
            _uniqueFractionOptions(p);
            multiple++;
          }
        }
      }
      expect(multiple, greaterThan(200));
    },
  );

  test(
    '512 seeds × 2 root stages: unique pairs and preserved principal roots',
    () {
      var pairs = 0;
      for (var seed = 0; seed < 512; seed++) {
        final p = rootStages[0].gen(Random(seed), 2);
        _validRootPair(p);
        final extension = rootStages[1].gen(Random(seed), 3);
        if (_isRootPair(extension)) {
          _validRootPair(extension);
          pairs++;
        }
        final principal = rootStages[1].gen(Random(seed), 0);
        expect(principal.prompt, contains('의 값은?'));
        expect(principal.answer, isNot(startsWith('±')));
      }
      expect(pairs, greaterThan(200));
    },
  );

  test(
    'common-denominator choices stay distinct at whole and mixed boundaries',
    () {
      for (var d = 1; d <= 32; d++) {
        for (var whole = 1; whole <= 4; whole++) {
          for (var remainder = 0; remainder < d; remainder++) {
            final n = whole * d + remainder;
            final p = fracAnsQ(Random(n), '경계 점검', n, d, '값을 확인해요.');
            expect(_same(_fraction(p.answer), (n, d)), isTrue);
            _uniqueFractionOptions(p);
          }
        }
      }
    },
  );

  test('real stage buildSet preserves valid fraction and root choices', () {
    var fractionsSeen = 0;
    var rootsSeen = 0;
    for (var seed = 0; seed < 50; seed++) {
      for (final stage in [fractionStage, ...rootStages]) {
        final set = stage.buildSet(Random(seed), count: 10);
        expect(set, hasLength(10), reason: stage.typeId);
        for (final p in set) {
          if (stage == fractionStage && p.choices != null) {
            _uniqueFractionOptions(p);
            fractionsSeen++;
          }
          if (stage != fractionStage && _isRootPair(p)) {
            _validRootPair(p);
            rootsSeen++;
          }
        }
      }
    }
    expect(fractionsSeen, greaterThan(50));
    expect(rootsSeen, greaterThan(100));
  });
}
