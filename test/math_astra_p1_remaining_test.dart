import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

const _targets = [
  ('m3-quadfn', 9, '중3-이차함수-01', '그곳에서도 매끄러워'),
  ('m3-stat', 9, '중3-통계-01', '모자란 양과 넘친 양은 각각 5'),
  ('h1-absfn', 10, '고1-절댓값-01', '학교는 1 km 지점'),
  ('h2-explog', 11, '고2-지수로-01', 'a = 0이면 0 하나'),
  ('h2-absfn', 11, '고2-절댓값-01', '실수인 홑근에서만 꺾여요'),
  ('h3-conic', 12, '고3-이차곡선-01', '두'),
  ('h3-ai-opt', 12, '고3-AI최적-01', '모든 xᵢ가 0이면'),
];

String normalize(String text) => text.replaceAll('\r\n', '\n').trimRight();

void main() {
  for (final (id, grade, tree, phrase) in _targets) {
    test('$id: app source, asset and rendered lesson content agree', () {
      final manuscript = normalize(
        File('docs/elementary_concepts/$id.md').readAsStringSync(),
      );
      expect(
        normalize(File('assets/elementary_concepts/$id.md').readAsStringSync()),
        manuscript,
      );
      expect(normalize(elemConceptSources[id]!), manuscript);
      final courseTree = ElemCourses.forGrade(
        grade,
      )!.units.expand((u) => u.allTrees).singleWhere((t) => t.id == tree);
      final plan = ElemConceptBook.mustScreens(
        tree,
      ).map((screen) => screen.lessonPlan).whereType<ElemLessonPlan>().first;
      final speeches = plan.steps
          .expand((step) => step.beats)
          .map((beat) => beat.speech)
          .join('\n');
      expect(speeches, contains(phrase));
      if (id == 'h3-conic') {
        expect(speeches, contains('P(3, −2√{6})'));
        expect(speeches, contains('|x + p|'));
        expect(courseTree.summary, contains('p ≠ 0'));
      }
      if (id == 'h3-ai-opt') {
        expect(speeches, contains('오차가 0인 자료만 더하면 제곱합은 그대로'));
        expect(courseTree.summary, contains('∑xᵢ² > 0'));
      }
      if (id == 'm3-stat') {
        expect(courseTree.summary, contains('짝수 개면 가운데 두 값의 평균'));
      }
    });
  }

  test(
    'distance signs and completed-square examples independently recompute',
    () {
      double path(double x) => (x - 1).abs() + (x - 5).abs();
      expect([path(1), path(3), path(5)], [4, 4, 4]);
      expect(path(0), greaterThan(4));
      for (final p in [-2, 2]) {
        final x = p < 0 ? -3 : 3;
        final y = sqrt(4 * p * x);
        for (final sign in [-1, 1]) {
          final signedY = sign * y;
          final focalDistance = sqrt(pow(x - p, 2) + signedY * signedY);
          expect(focalDistance, closeTo((x + p).abs(), 1e-10));
        }
      }
      double loss(double w) => (pow(2 - w, 2) + pow(5 - 2 * w, 2)) / 2;
      expect(loss(12 / 5), closeTo(1 / 10, 1e-9));
      expect(loss(2.25), greaterThan(loss(12 / 5)));
      for (final w in [-3, 0, 4, 12 / 5]) {
        expect(
          loss(w.toDouble()),
          closeTo(2.5 * pow(w - 12 / 5, 2) + 0.1, 1e-9),
        );
      }
    },
  );
}
