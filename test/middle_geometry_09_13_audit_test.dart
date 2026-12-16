import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  final generator = MiddleGeometryProblemGenerator();
  const ids = ['M-GEO-09', 'M-GEO-10', 'M-GEO-11', 'M-GEO-12', 'M-GEO-13'];

  List<String> optionsOf(String question) => RegExp(
    r'^\d\. (.+)$',
    multiLine: true,
  ).allMatches(question).map((m) => m.group(1)!.trim()).toList();

  group('M-GEO-09~13 객관식과 오른쪽 도형 계약', () {
    test('모든 객관식은 서로 다른 선택지 5개와 오른쪽 도형을 가진다', () {
      for (final id in ids) {
        final problems = generator.generate(id, 80);
        expect(problems, hasLength(80), reason: id);
        for (final problem in problems.where(
          (p) => p.question.contains('(답: 번호 1~5)'),
        )) {
          final options = optionsOf(problem.question);
          expect(options, hasLength(5), reason: '$id ${problem.question}');
          expect(options.toSet(), hasLength(5), reason: '$id 중복 선택지');
          expect(['1', '2', '3', '4', '5'], contains(problem.answer), reason: id);
          expect(
            problem.geometryExtras,
            isNotNull,
            reason: '$id 객관식 오른쪽 도형 누락',
          );
        }
      }
    });

    test('M-GEO-10은 문자 입력 주관식 없이 전부 도형 객관식이다', () {
      final problems = generator.generate('M-GEO-10', 80);
      expect(problems.every((p) => p.question.contains('(답: 번호 1~5)')), isTrue);
      expect(problems.every((p) => p.geometryExtras != null), isTrue);
      expect(problems.any((p) => p.question.contains('교선은?')), isTrue);
    });

    test('M-GEO-09 교점 문항의 보기는 그림에 있는 점이다', () {
      final problems = generator.generate('M-GEO-09', 40);
      final target = problems.where(
        (p) => p.question.contains('교점은 어느 점'),
      );
      expect(target, isNotEmpty);
      for (final problem in target) {
        expect(problem.geometryExtras?.labels.first, 'intersect');
        final options = optionsOf(problem.question);
        expect(options, hasLength(5));
        expect(options.toSet(), containsAll({'A', 'Q', 'P', 'R'}));
        expect(options[int.parse(problem.answer) - 1], 'P');
      }
    });

    test('M-GEO-09의 네 관계가 서로 다른 정확한 도형 모드를 사용한다', () {
      final problems = generator.generate('M-GEO-09', 80);
      final modes = problems
          .where(
            (p) =>
                p.geometryExtras?.kind ==
                GeometryDiagramKind.linePlaneIntersection,
          )
          .map((p) => p.geometryExtras!.labels.first)
          .toSet();
      expect(
        modes,
        containsAll(['included', 'intersect', 'parallel', 'perpendicular']),
      );
    });

    test('M-GEO-11은 세 계산 유형과 평행 판정 유형을 모두 가진다', () {
      final level = middleGeometrySkillLevels.singleWhere(
        (e) => e.id == 'M-GEO-11',
      );
      expect(level.answerPrefix, isNull);
      expect(level.answerSymbols, isEmpty);

      final problems = generator.generate('M-GEO-11', 80);
      expect(
        problems.any(
          (p) => p.question.contains('동위각') && p.question.contains('x의 값'),
        ),
        isTrue,
      );
      expect(
        problems.any(
          (p) => p.question.contains('엇각') && p.question.contains('x의 값'),
        ),
        isTrue,
      );
      expect(
        problems.any(
          (p) => p.question.contains('동측내각') && p.question.contains('x의 값'),
        ),
        isTrue,
      );
      expect(problems.any((p) => p.question.contains('관계를 판단하면')), isTrue);
      for (final problem in problems.where(
        (p) => p.question.contains('x의 값'),
      )) {
        expect(problem.question, contains('l ∥ m'));
        expect(problem.answerPrefix, 'x=');
      }
    });

    test('M-GEO-13의 주관식은 숫자 답만 사용한다', () {
      final problems = generator.generate('M-GEO-13', 80);
      final subjective = problems.where(
        (p) => !p.question.contains('(답: 번호 1~5)'),
      );
      expect(subjective, isNotEmpty);
      expect(subjective.every((p) => int.tryParse(p.answer) != null), isTrue);
      expect(
        subjective.every(
          (p) =>
              p.geometryExtras?.kind ==
              GeometryDiagramKind.bisectorConstruction,
        ),
        isTrue,
      );
    });
  });

  group('개념서 공통 구성', () {
    test('다섯 레벨 모두 유형별 예제와 최종정리를 포함한다', () {
      for (final id in ids) {
        final joined = MiddleGeometryTheoryPages.pagesFor(id).join('\n');
        expect(joined, contains('유형 1·2 예제'), reason: id);
        expect(joined, contains('최종정리'), reason: id);
        expect(joined, contains('문제 풀이 순서'), reason: id);
      }
    });

    test('관계·작도별 전용 그림 마커가 빠짐없이 연결된다', () {
      final expected = <String, List<String>>{
        'M-GEO-09': [
          '__DIAGRAM:mgeo_line_plane_included__',
          '__DIAGRAM:mgeo_line_plane_intersect__',
          '__DIAGRAM:mgeo_line_plane_parallel__',
          '__DIAGRAM:mgeo_line_plane_perpendicular__',
        ],
        'M-GEO-10': [
          '__DIAGRAM:mgeo_planes_intersect__',
          '__DIAGRAM:mgeo_planes_parallel__',
          '__DIAGRAM:mgeo_planes_perpendicular__',
          '__DIAGRAM:mgeo_planes_distance__',
        ],
        'M-GEO-11': [
          '__DIAGRAM:mgeo_parallel_corresponding__',
          '__DIAGRAM:mgeo_parallel_alternate__',
          '__DIAGRAM:mgeo_parallel_consecutive__',
          '__DIAGRAM:mgeo_parallel_judgment__',
        ],
        'M-GEO-12': [
          '__DIAGRAM:mgeo_construction_tools__',
          '__DIAGRAM:mgeo_construction_segment__',
          '__DIAGRAM:mgeo_construction_angle__',
          '__DIAGRAM:mgeo_construction_parallel__',
        ],
        'M-GEO-13': [
          '__DIAGRAM:mgeo_perpendicular_bisector__',
          '__DIAGRAM:mgeo_angle_bisector__',
        ],
      };
      for (final entry in expected.entries) {
        final pages = MiddleGeometryTheoryPages.pagesFor(entry.key);
        expect(pages, containsAll(entry.value), reason: entry.key);
      }
    });
  });

  testWidgets('새 관계·작도 도형 모드가 예외 없이 렌더링된다', (tester) async {
    const extrasList = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.linePlaneIntersection,
        labels: ['included'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.linePlaneIntersection,
        labels: ['intersect'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.linePlaneIntersection,
        labels: ['parallel'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.linePlaneIntersection,
        labels: ['perpendicular'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeIntersection,
        labels: ['intersect'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeIntersection,
        labels: ['parallel'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeIntersection,
        labels: ['perpendicular'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeIntersection,
        labels: ['distance'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.planeIntersection,
        labels: ['coincident'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rectangularPrism,
        labels: ['face:ABCD', 'face:ABFE', 'pair:AB'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.basicConstruction,
        labels: ['tools'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.basicConstruction,
        labels: ['segmentCopy'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.basicConstruction,
        labels: ['angleCopy'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.basicConstruction,
        labels: ['parallelCopy'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.bisectorConstruction,
        labels: ['perpendicularBisector'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.bisectorConstruction,
        labels: ['angleBisector'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.anglePositions,
        labels: ['consecutive'],
        markedAngles: ['110°', '70°'],
      ),
    ];

    for (final extras in extrasList) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 420,
              height: 300,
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
