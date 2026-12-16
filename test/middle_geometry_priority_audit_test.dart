import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  final generator = MiddleGeometryProblemGenerator();
  const ids = ['M-GEO-04', 'M-GEO-05', 'M-GEO-06', 'M-GEO-07', 'M-GEO-08'];

  group('M-GEO-04~08 객관식·주관식 안전성', () {
    test('객관식은 선택지 5개가 서로 다르고 정답 번호가 유효하다', () {
      for (final id in ids) {
        final problems = generator.generate(id, 80);
        for (final problem in problems) {
          if (!problem.question.contains('(답: 번호 1~5)')) continue;
          final options = RegExp(r'^\d\. (.+)$', multiLine: true)
              .allMatches(problem.question)
              .map((match) => match.group(1)!.trim())
              .toList();
          expect(options, hasLength(5), reason: '$id: ${problem.question}');
          expect(options.toSet(), hasLength(5), reason: '$id 중복 선택지');
          expect(['1', '2', '3', '4', '5'], contains(problem.answer), reason: id);
        }
      }
    });

    test('주관식은 빈 답·단위 포함 답이 없고 객관식과 답 형식이 섞이지 않는다', () {
      for (final id in ids) {
        final problems = generator.generate(id, 80);
        final subjective = problems.where(
          (problem) => !problem.question.contains('(답: 번호 1~5)'),
        );
        expect(subjective, isNotEmpty, reason: '$id 주관식 없음');
        for (final problem in subjective) {
          expect(problem.answer.trim(), isNotEmpty, reason: id);
          expect(
            problem.answer,
            isNot(matches(RegExp(r'(cm|°|도)$'))),
            reason: id,
          );
          if (id == 'M-GEO-05' && !problem.question.contains('x의 값')) {
            expect(problem.answerPrefix, isNull, reason: problem.question);
          }
        }
      }
    });

    test('주관식 점 이름이 O가 아니라 0과 혼동되지 않는다', () {
      for (final id in ['M-GEO-04', 'M-GEO-05', 'M-GEO-07', 'M-GEO-13']) {
        final problems = generator.generate(id, 40);
        for (final problem in problems) {
          if (problem.isOxQuiz) continue;
          expect(
            problem.answer.trim().toUpperCase(),
            isNot(equals('O')),
            reason: '$id ${problem.question}',
          );
        }
      }
    });

    test('M-GEO-05 레벨 공통 x= 접두어가 없고 식 문항에만 개별 적용된다', () {
      final level = middleGeometrySkillLevels.singleWhere(
        (e) => e.id == 'M-GEO-05',
      );
      expect(level.answerPrefix, isNull);
      expect(level.answerSymbols, isEmpty);

      final problems = generator.generate('M-GEO-05', 80);
      final algebra = problems.where((p) => p.question.contains('x의 값'));
      expect(algebra, isNotEmpty);
      expect(algebra.every((p) => p.answerPrefix == 'x='), isTrue);
    });
  });

  group('문항 조건과 도형 계약', () {
    test('각·수선·점과 직선 문항은 전용 도형과 같은 라벨을 사용한다', () {
      final angleProblems = generator.generate('M-GEO-04', 40);
      expect(
        angleProblems.every(
          (p) => p.geometryExtras?.kind == GeometryDiagramKind.basicAngle,
        ),
        isTrue,
      );

      final distanceProblems = generator.generate('M-GEO-06', 80);
      expect(
        distanceProblems.every((p) => !p.question.contains('숫자만')),
        isTrue,
      );
      final betweenLines = distanceProblems.where(
        (p) => p.question.contains('l ∥ m'),
      );
      expect(betweenLines, isNotEmpty);
      for (final problem in betweenLines) {
        expect(problem.geometryExtras?.labels.first, 'parallelDistance');
        expect(problem.multipleChoiceGridLayout, isTrue);
        expect(problem.question, contains('PA ='));
        expect(problem.question, contains('PB ='));
        expect(problem.geometryExtras?.markedSides, hasLength(3));
        expect(int.tryParse(problem.answer), inInclusiveRange(1, 5));
      }
      final shortest = distanceProblems.where(
        (p) => p.question.contains('가장 짧은 것은'),
      );
      expect(shortest, isNotEmpty);
      expect(
        shortest.every((p) => p.geometryExtras?.labels.first == 'shortest'),
        isTrue,
      );

      final planeProblems = generator.generate('M-GEO-07', 80);
      for (final problem in planeProblems.where(
        (p) => p.question.contains('그림에서 점 A'),
      )) {
        expect(problem.geometryExtras?.labels, contains('pointOnLine'));
      }
      for (final problem in planeProblems.where(
        (p) => p.question.contains('교점 이름'),
      )) {
        expect(problem.geometryExtras?.labels, contains('P'));
        expect(problem.answer, 'P');
      }
    });

    test('직육면체 문항은 질문한 두 모서리를 그대로 강조한다', () {
      final problems = generator.generate('M-GEO-08', 80);
      final expected = <String, String>{
        'AB와 AD': 'pair:AB,AD',
        'AB와 CD': 'pair:AB,CD',
        'AB와 CG': 'pair:AB,CG',
      };
      for (final entry in expected.entries) {
        final matching = problems.where(
          (p) =>
              p.question.contains(entry.key) &&
              p.geometryExtras?.kind == GeometryDiagramKind.rectangularPrism,
        );
        expect(matching, isNotEmpty, reason: entry.key);
        expect(
          matching.every(
            (p) => p.geometryExtras?.labels.contains(entry.value) ?? false,
          ),
          isTrue,
          reason: entry.key,
        );
      }
    });

    test('개념서가 교정된 전용 그림 마커를 사용한다', () {
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-04'),
        contains('__DIAGRAM:mgeo_angle_parts__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-04'),
        contains('__DIAGRAM:mgeo_angle_types__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-05'),
        contains('__DIAGRAM:mgeo_angle_positions__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-05'),
        isNot(contains('__DIAGRAM:mgeo_parallel__')),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-06'),
        contains('__DIAGRAM:mgeo_parallel_distance__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-07'),
        contains('__DIAGRAM:mgeo_point_on_line__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-07'),
        contains('__DIAGRAM:mgeo_plane_lines_intersect__'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-08'),
        contains('__DIAGRAM:mgeo_skew_prism__'),
      );
    });
  });

  testWidgets('새 도형 모드와 라벨 조합이 예외 없이 렌더링된다', (tester) async {
    const extrasList = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.basicAngle,
        labels: ['right', '90', 'A', 'O', 'B'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.anglePositions,
        labels: ['corresponding'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.anglePositions,
        labels: ['alternate'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularFoot,
        labels: ['parallelDistance', 'P', 'H', 'l', 'm'],
        markedSides: ['6cm', '9cm', '12cm'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularFoot,
        labels: ['shortest', 'P', 'H', 'l'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.lineThroughPoint,
        labels: ['pointOnLine', 'A', 'B', 'l'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeLinesIntersect,
        labels: ['α', 'l', 'm', 'P'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rectangularPrism,
        labels: ['pair:AB,CG'],
      ),
    ];

    for (final extras in extrasList) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 280,
              child: GeometryDiagramPanel(extras: extras, expand: true),
            ),
          ),
        ),
      );
      expect(
        tester.takeException(),
        isNull,
        reason: '${extras.kind}/${extras.labels}',
      );
    }
  });
}
