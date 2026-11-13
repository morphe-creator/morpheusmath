import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  MathProblem coord({
    required String question,
    required String answer,
  }) =>
      MathProblem(
        question: question,
        answer: answer,
        explanation: 't',
        geometryExtras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.coordinateDivision,
          labels: ['midpoint', 'M', '중점'],
        ),
      );

  test('객관식 좌표 도형은 왼쪽이 아니라 오른쪽 탭', () {
    final p = coord(
      question: '중점 공식으로 알맞은 것은?\n1. A\n2. B\n3. C\n4. D',
      answer: '1',
    );
    expect(multipleChoiceOptionCount(p), 4);
    expect(geometryDiagramPrefersLeft(p, levelId: 'H-GEO-32'), isFalse);
    expect(geometryDiagramShowsOnRightTab(p, levelId: 'H-GEO-32'), isTrue);
  });

  test('주관식 좌표 도형은 문제 아래(왼쪽)', () {
    final p = coord(
      question: 'A(1, 2), B(5, 8)의 중점의 x좌표는?',
      answer: '3',
    );
    expect(multipleChoiceOptionCount(p), isNull);
    expect(geometryDiagramPrefersLeft(p, levelId: 'H-GEO-32'), isTrue);
    expect(geometryDiagramShowsOnRightTab(p, levelId: 'H-GEO-32'), isFalse);
  });

  test('객관식 원·두 원 도형도 오른쪽 탭', () {
    final circle = MathProblem(
      question: '중심은?\n1. (2, −3)\n2. (2, 3)\n3. (−2, −3)\n4. (−2, 3)',
      answer: '1',
      explanation: 't',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', '원'],
      ),
    );
    final two = MathProblem(
      question: '위치는?\n1. δ=r₁+r₂\n2. δ=|r₁−r₂|\n3. δ>r₁+r₂\n4. δ<|r₁−r₂|',
      answer: '1',
      explanation: 't',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['ext', '외접'],
      ),
    );
    expect(geometryDiagramPrefersLeft(circle, levelId: 'H-GEO-40'), isFalse);
    expect(geometryDiagramShowsOnRightTab(circle, levelId: 'H-GEO-40'), isTrue);
    expect(geometryDiagramPrefersLeft(two, levelId: 'H-GEO-46'), isFalse);
    expect(geometryDiagramShowsOnRightTab(two, levelId: 'H-GEO-46'), isTrue);
  });

  test('수직선 내분 터치는 정적 패널을 왼쪽에 두지 않음', () {
    final p = MathProblem(
      question: '수직선 위 내분점 P를 고르세요.',
      answer: '4',
      explanation: 't',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.numberLineInternalDivision,
      ),
    );
    expect(geometryDiagramPrefersLeft(p, levelId: 'H-GEO-66'), isFalse);
    expect(geometryDiagramShowsOnRightTab(p, levelId: 'H-GEO-66'), isFalse);

    final fill = MathProblem(
      question: '수직선 위 A(2), B(8), 내분점 P(4)일 때 AP:PB에서 앞의 수는?',
      answer: '1',
      explanation: 't',
      geometryExtras: const GeometryDiagramExtras(
        kind: GeometryDiagramKind.numberLineDistance,
        labels: ['2', '8', 't1'],
      ),
    );
    expect(geometryDiagramPrefersLeft(fill, levelId: 'H-GEO-66'), isTrue);
    expect(geometryDiagramShowsOnRightTab(fill, levelId: 'H-GEO-66'), isFalse);
  });

  test('고등 도형 은행 객관식 그래프는 모두 오른쪽', () {
    final gen = HighGeometryProblemGenerator();
    const ids = [
      'H-GEO-22',
      'H-GEO-23',
      'H-GEO-24',
      'H-GEO-32',
      'H-GEO-34',
      'H-GEO-40',
      'H-GEO-44',
      'H-GEO-45',
      'H-GEO-46',
      'H-GEO-48',
      'H-GEO-49',
      'H-GEO-50',
      'H-GEO-51',
      'H-GEO-55',
      'H-GEO-71',
    ];
    var mcWithDiagram = 0;
    for (final id in ids) {
      for (final p in gen.generate(id, 24)) {
        if (p.geometryExtras == null) continue;
        final mc = multipleChoiceOptionCount(p) != null;
        if (!mc) {
          if (p.geometryExtras!.kind ==
              GeometryDiagramKind.numberLineInternalDivision) {
            expect(geometryDiagramPrefersLeft(p, levelId: id), isFalse);
          } else {
            expect(geometryDiagramPrefersLeft(p, levelId: id), isTrue, reason: id);
          }
          continue;
        }
        mcWithDiagram++;
        expect(
          geometryDiagramPrefersLeft(p, levelId: id),
          isFalse,
          reason: '$id MC left? ${p.question.split('\n').first}',
        );
        expect(
          geometryDiagramShowsOnRightTab(p, levelId: id),
          isTrue,
          reason: id,
        );
      }
    }
    expect(mcWithDiagram, greaterThan(8));
  });
}
