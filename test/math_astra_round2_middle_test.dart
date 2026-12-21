import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemStage _stage(int grade, String unit, String type) =>
    ElemCourses.forGrade(grade)!.units
        .singleWhere((u) => u.id == unit)
        .allTrees
        .expand((t) => t.stages)
        .singleWhere((s) => s.typeId == type);

const _conceptSnippets = <String, (String, List<String>)>{
  'm1-integer': ('중1-정유-01', ['0이 아닌 정수 b', '값은 1.5이므로 정수가 아니야']),
  'm1-geo': ('중1-도형-01', ['0°보다 크고 90°보다 작으면 예각', '반직선 하나로 평각을 두 각으로 나누면']),
  'm1-plane': (
    '중1-평면-01',
    ['볼록다각형', '같은 크기일 필요는 없어', '180° × n − 180° × (n − 2) = 360°'],
  ),
  'm2-expr': (
    '중2-식-01',
    ['a ≠ 0이어야 해', '0이 아닌 같은 식을 나누므로 1', 'x ≠ 0일 때', 'a^{−3}'],
  ),
  'm2-pyth': (
    '중2-피타고라스-01',
    [
      '제곱해서 2 또는 5가 되는 자연수는 없어',
      '√{2}와 √{5}는 정수의 비로 나타낼 수 없는 무리수',
      '길이의 제곱이 나와',
    ],
  ),
  'm3-circle': (
    '중3-원의성질-01',
    ['서로 평행하지 않은 두 현', '수직이등분선이 겹쳐서', '지름이면 중심 O가 바로 AB의 중점'],
  ),
  'm3-quadrel': ('중3-이차관계-01', ['x축 밖의 점을 대입', 'y절편은 −3이고 y축과 만나는 점은 (0, −3)']),
  'm3-radical': ('중3-근호계산-01', ['a, b는 자연수이고, 그중 b가 가장 작도록']),
};

void main() {
  for (final MapEntry(key: slug, value: (treeId, snippets))
      in _conceptSnippets.entries) {
    test('$slug parses the revised concept with the normal app parser', () {
      final text = File('docs/elementary_concepts/$slug.md').readAsStringSync();
      final lesson = ElemConceptMarkdown.parseDocument(
        text,
      ).singleWhere((lesson) => lesson.treeId == treeId);
      expect(lesson.plan!.steps, isNotEmpty);
      final parsed = lesson.plan!.steps
          .expand((s) => s.beats)
          .expand((b) => [b.speech, b.prompt?.question ?? ''])
          .join('\n');
      for (final s in snippets) {
        expect(text, contains(s));
      }
      expect(parsed, contains(snippets.first));
    });
  }

  test(
    'B025 retains the same value with a grammatical distance explanation',
    () {
      final p = _stage(7, 'm1-integer', 'M1-INT-01-C').gen(Random(20330156), 0);
      expect(p.prompt, '−5의 절댓값은?');
      expect(p.answer, '5');
      expect(p.explanation, contains('0과 −5 사이의 거리는 5칸'));
    },
  );

  test(
    'B029–B032 retain answers with explicit algebra and nonzero divisor',
    () {
      final products = _stage(8, 'm2-expr', 'M2-EXP-01-C');
      final division = _stage(8, 'm2-expr', 'M2-EXP-01-C2');
      final b29 = products.gen(Random(20340156), 0);
      final b30 = products.gen(Random(20340157), 1);
      final b31 = division.gen(Random(20340167), 0);
      final b32 = division.gen(Random(20340168), 1);
      expect(b29.prompt, contains('a^{3} × a^{3}'));
      expect(b29.answer, '6');
      expect(b30.prompt, contains('(b^{6})^{5}'));
      expect(b30.answer, '30');
      for (final p in [b29, b30]) {
        expect(p.prompt, contains('지수법칙으로 한 거듭제곱'));
        expect(p.prompt, isNot(contains('≠ 0')));
      }
      expect(b31.prompt, allOf(contains('a ≠ 0'), contains('a^{12} ÷ a^{6}')));
      expect(b31.answer, '6');
      expect(b32.prompt, allOf(contains('a ≠ 0'), contains('a^{7} ÷ a^{2}')));
      expect(b32.answer, 'a^{5}');
      expect(b32.choices!.where((c) => c == b32.answer), hasLength(1));
    },
  );

  test(
    'division variants retain their base restriction after cancellation',
    () {
      final div = _stage(8, 'm2-expr', 'M2-EXP-01-C2');
      final pattern = RegExp(r'([abxy])\^\{(\d+)\} ÷ \1\^\{(\d+)\}');
      var casesEqual = 0, casesSmaller = 0, fractions = 0;
      for (var seed = 0; seed < 160; seed++) {
        final p = div.gen(Random(seed), 1);
        final m = pattern.firstMatch(p.prompt)!;
        final base = m.group(1)!;
        final exp = int.parse(m.group(2)!) - int.parse(m.group(3)!);
        final magnitude = exp.abs();
        expect(p.prompt, contains('$base ≠ 0'));
        expect(p.explanation, contains('$base ≠ 0'));
        if (exp == 0) casesEqual++;
        if (exp < 0) casesSmaller++;
        expect(
          p.answer,
          exp == 0
              ? '1'
              : exp > 0
              ? '$base^{$exp}'
              : '{1/$base^{$magnitude}}',
        );
        final q = div.gen(Random(seed), 3);
        if (q.prompt.contains('/')) {
          final denom = RegExp(
            r'/([abxy])(?:\^\{\d+\})?\}',
          ).firstMatch(q.prompt)!.group(1)!;
          expect(q.prompt, contains('$denom ≠ 0'));
          fractions++;
        } else {
          expect(q.prompt, isNot(contains('≠ 0')));
        }
      }
      expect(casesEqual, greaterThan(0));
      expect(casesSmaller, greaterThan(0));
      expect(fractions, greaterThan(0));
    },
  );

  test('B035 and 160 variants demand the unique minimal natural radicand', () {
    final radical = _stage(9, 'm3-radical', 'M3-RAD-01-C2');
    final original = radical.gen(Random(20350167), 0);
    expect(original.prompt, contains('√{52}'));
    expect(original.answer, '2√{13}');
    for (final p in [
      original,
      for (var i = 0; i < 160; i++) radical.gen(Random(i), 0),
    ]) {
      expect(p.prompt, contains('a, b는 자연수이고, 그중 b가 가장 작도록'));
      final n = int.parse(
        RegExp(r'√\{(\d+)\}').firstMatch(p.prompt)!.group(1)!,
      );
      final result = RegExp(r'^(\d+)√\{(\d+)\}$').firstMatch(p.answer)!;
      final a = int.parse(result.group(1)!), b = int.parse(result.group(2)!);
      expect(a * a * b, n);
      final options = [
        for (var k = 1; k * k <= n; k++)
          if (n % (k * k) == 0) n ~/ (k * k),
      ];
      expect(options.reduce(min), b);
    }
  });

  test('applied speed division uses the same nonzero base restriction', () {
    final stage = _stage(8, 'm2-expr', 'M2-EXPX-A5');
    final pattern = RegExp(r'([abxy])\^\{(\d+)\} ÷ \1\^\{(\d+)\}');
    for (var n = 0; n < 160; n++) {
      final question = stage.gen(Random(n), 2);
      final match = pattern.firstMatch(question.prompt)!;
      final base = match.group(1)!;
      final answer = int.parse(match.group(2)!) - int.parse(match.group(3)!);
      expect(question.prompt, contains('$base ≠ 0'));
      expect(question.explanation, contains('$base ≠ 0'));
      expect(question.answer, answer.toString());
    }
  });
}
