import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  group('공수2 H-GEO-55~60 생성기', () {
    final geo = HighGeometryProblemGenerator(random: null);

    for (final id in [
      'H-GEO-55',
      'H-GEO-56',
      'H-GEO-57',
      'H-GEO-58',
      'H-GEO-59',
      'H-GEO-60',
    ]) {
      test('$id 문제 생성·해설', () {
        final ps = geo.generate(id, 8);
        expect(ps.length, 8, reason: id);
        for (final p in ps) {
          expect(p.question, isNotEmpty);
          expect(p.answer, isNotEmpty);
          expect(p.explanation.length, greaterThan(15));
        }
      });
    }

    test('MathProblemGenerator 연결', () {
      final g = MathProblemGenerator();
      final ps = g.generate('H-GEO-55', 5);
      expect(ps, isNotEmpty);
    });
  });

  group('공수2 집합·명제 생성기', () {
    final gen = HighSetPropositionGenerator();

    for (var n = 1; n <= 8; n++) {
      final setId = 'H-SET-${n.toString().padLeft(2, '0')}';
      final propId = 'H-PROP-${n.toString().padLeft(2, '0')}';
      test('$setId 생성', () {
        final ps = gen.generate(setId, 6);
        expect(ps.length, 6);
        expect(ps.first.explanation, isNotEmpty);
      });
      test('$propId 생성', () {
        final ps = gen.generate(propId, 6);
        expect(ps.length, 6);
      });
    }

    test('MathProblemGenerator H-SET 연결 (구 플레이스홀더 아님)', () {
      final g = MathProblemGenerator();
      final setPs = g.generate('H-SET-01', 12);
      expect(setPs, isNotEmpty);
      // 옛 placeholder: "공집합의 원소 개수와" 고정 문장 — 사용하지 않음
      expect(
        setPs.any((p) => p.question.contains('공집합의 원소 개수와')),
        isFalse,
      );
      final blob = setPs.map((p) => p.question).join('\n');
      expect(
        blob.contains('집합') || blob.contains('∈') || blob.contains('동아리'),
        isTrue,
      );

      final propPs = g.generate('H-PROP-05', 8);
      expect(propPs, isNotEmpty);
      expect(
        propPs.any((p) => p.question.contains('대우') || p.question.contains('역')),
        isTrue,
      );
    });

    test('H-SET-04 설문 응용 출현 가능', () {
      final g = MathProblemGenerator();
      final ps = g.generate('H-SET-04', 40);
      final blob = ps.map((p) => p.question).join('\n');
      expect(
        blob.contains('동아리') || blob.contains('n(A∪B)') || blob.contains('n(A)'),
        isTrue,
      );
    });
  });

  group('공수2 개념정리 (도형·설명)', () {
    test('집합·명제 이론 전부', () {
      void checkTheory(String id) {
        expect(HighCommonMath2TheoryPages.hasTheory(id), isTrue);
        final pages = HighCommonMath2TheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        final j = pages.join();
        expect(
          j.contains('【') || j.contains('그림'),
          isTrue,
          reason: id,
        );
        expect(j.length, greaterThan(80), reason: 'not too short: $id');
      }

      for (var n = 1; n <= 8; n++) {
        checkTheory('H-SET-${n.toString().padLeft(2, '0')}');
      }
      for (var n = 1; n <= 10; n++) {
        checkTheory('H-PROP-${n.toString().padLeft(2, '0')}');
      }
    });

    test('직선·이동 이론 도형 포함', () {
      for (final id in [
        'H-GEO-55',
        'H-GEO-56',
        'H-GEO-57',
        'H-GEO-58',
        'H-GEO-59',
        'H-GEO-60',
      ]) {
        final pages = HighCommonMath2TheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        final j = pages.join();
        expect(
          j.contains('그림') || j.contains('─') || j.contains('╱'),
          isTrue,
          reason: id,
        );
      }
    });

    test('H-SET-01은 특정 여부·원소 기호 객관식', () {
      final g = HighSetPropositionGenerator(random: Random(1));
      final ps = g.generate('H-SET-01', 24);
      expect(ps.length, 24);
      final blob = ps.map((p) => p.question).join('\n');
      expect(blob.contains('집합인 것') || blob.contains('집합이 아닌'), isTrue);
      expect(blob.contains('∈') || blob.contains('∉'), isTrue);
      expect(ps.any((p) => p.isOxQuiz), isTrue);
      for (final p in ps.where((p) => !p.isOxQuiz)) {
        expect(RegExp(r'^1\.').hasMatch(p.question) || p.question.contains('\n1.'), isTrue);
        expect(['1', '2', '3', '4'], contains(p.answer));
      }
    });

    test('H-SET-02는 나열·조건·만든 값 객관식', () {
      final g = HighSetPropositionGenerator(random: Random(2));
      final ps = g.generate('H-SET-02', 30);
      final blob = ps.map((p) => p.question).join('\n');
      expect(blob.contains('조건제시법') || blob.contains('원소나열법'), isTrue);
      expect(blob.contains('x+y') || blob.contains('2x') || blob.contains('x²'), isTrue);
      for (final p in ps) {
        expect(['1', '2', '3', '4'], contains(p.answer), reason: p.question);
      }
    });

    test('헤더 제목', () {
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-01'),
        contains('집합이란'),
      );
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-03'),
        contains('부분집합 개수'),
      );
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-03'),
        isNot(contains('멱집합')),
      );
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-04'),
        contains('설문'),
      );
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-GEO-55'),
        contains('점·기울기'),
      );
    });

    test('집합 이론에 벤 다이어그램 마커', () {
      for (final id in ['H-SET-03', 'H-SET-04', 'H-SET-05', 'H-SET-06', 'H-SET-08']) {
        final j = HighCommonMath2TheoryPages.pagesFor(id).join('\n');
        expect(j.contains('__DIAGRAM:venn_'), isTrue, reason: id);
      }
    });
  });
}
