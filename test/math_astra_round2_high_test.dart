import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const targets = [
  ('h1-equation', 10, '고1-방정식-01', '분모 z = a + bi가 0이 아닐 때'),
  ('h1-line', 10, '고1-직선-01', '한 좌표가 같으면 다른 좌표 차의 절댓값'),
  ('h2-trig', 11, '고2-삼각-01', '반원의 둥근 호의 길이가 πr'),
  ('h2-diff', 11, '고2-미분-01', 'h에는 양수와 음수가'),
  ('h2-integ', 11, '고2-적분-01', '같은 한 구간'),
  ('h3-prob', 12, '고3-확률-01', '0.8 가까이 안정돼요'),
  ('h3-vec', 12, '고3-벡터-01', '가까운 끝점의 위치벡터에 더 큰 계수'),
  ('h3-ai-pred', 12, '고3-AI예측-01', '직선상에 있으면 0'),
];

String norm(String s) => s.replaceAll('\r\n', '\n').trimRight();

ElemTree tree(int grade, String id) => ElemCourses.forGrade(
  grade,
)!.units.expand((unit) => unit.allTrees).singleWhere((tree) => tree.id == id);

ElemProblem problem(int grade, String id, String mode, int seed, int index) =>
    tree(grade, id).stages
        .singleWhere((stage) => stage.id.endsWith('/$mode'))
        .gen(Random(seed), index);

void main() {
  for (final (slug, grade, id, wording) in targets) {
    test('$slug: source, bundle, parsed lesson and course agree', () {
      final doc = norm(
        File('docs/elementary_concepts/$slug.md').readAsStringSync(),
      );
      expect(
        norm(File('assets/elementary_concepts/$slug.md').readAsStringSync()),
        doc,
      );
      expect(norm(elemConceptSources[slug]!), doc);
      final lesson = ElemConceptMarkdown.parseDocument(
        doc,
      ).singleWhere((v) => v.treeId == id);
      expect(lesson.plan, isNotNull);
      expect(ElemConceptBook.mustScreens(id), isNotEmpty);
      expect(tree(grade, id).summary, isNotEmpty);
      expect(doc, contains(wording));
      if (slug == 'h3-vec') {
        expect(doc, isNot(contains('가까운 쪽 점의 계수가 작아요')));
        expect(doc, contains('0 < t < 1'));
      }
    });
  }

  test('B061: same-interval prompt and O key preserved', () {
    final q = problem(11, '고2-적분-01', 'check', 20370368, 0);
    expect(q.prompt, contains('같은 한 구간'));
    expect(q.answer, 'O');
    expect(q.explanation, contains('미분하면 0'));
  });

  test('B066 and B067: explicitly fair, independent dice', () {
    final ox = problem(12, '고3-확률-01', 'check', 20380157, 1);
    final q = problem(12, '고3-확률-01', 'compute', 20380167, 0);
    for (final p in [ox, q]) {
      expect(p.prompt, contains('공정한 6면'));
      expect(p.prompt, contains('독립적으로'));
    }
    final pairs = [
      for (var a = 1; a <= 6; a++)
        for (var b = 1; b <= 6; b++)
          if ((a + b) % 3 == 0) (a, b),
    ];
    expect(pairs.length, 12);
    expect(q.answer, '4');
  });

  test(
    'B073, B074, B076: intercept model written without changing intended keys',
    () {
      final qs = [
        problem(12, '고3-AI예측-01', 'check', 20380686, 0),
        problem(12, '고3-AI예측-01', 'check', 20380687, 1),
        problem(12, '고3-AI예측-01', 'compute', 20380698, 1),
      ];
      for (final q in qs) {
        expect(q.prompt, contains('절편을 포함'));
        expect(q.prompt, contains('ŷ = ax + b'));
      }
      expect(qs[0].answer, 'O');
      expect(qs[1].answer, 'O');
      expect(qs[2].answer, '2.4');
    },
  );
}
