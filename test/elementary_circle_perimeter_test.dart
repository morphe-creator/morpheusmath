import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';

void main() {
  test('E-CIR-01은 원주율에 따라 객관식·주관식과 도형 위치를 나눈다', () {
    final problems = MathProblemGenerator().generate('E-CIR-01', 20);

    expect(problems, hasLength(20));
    var hasThree = false;
    var hasThreePointFourteen = false;
    for (final problem in problems) {
      expect(problem.question, isNot(contains('□')));
      expect(problem.question, isNot(contains('π ≈')));
      expect(problem.question, isNot(contains('반올림')));
      expect(problem.explanation, isNot(contains('≈')));
      expect(problem.geometryExtras?.kind, GeometryDiagramKind.elementaryCircle);
      final isMultipleChoice = problem.question.contains('(원주율 3.14)');
      if (isMultipleChoice) {
        hasThreePointFourteen = true;
        expect(problem.question, contains('(답: 번호만 1~4)'));
        expect(
          problem.question
              .split('\n')
              .where((line) => RegExp(r'^\d+\.').hasMatch(line)),
          hasLength(4),
        );
        expect(problem.multipleChoiceGridLayout, isTrue);
        expect(
          geometryDiagramShowsOnRightTab(
            problem,
            levelId: 'E-CIR-01',
            elementaryGeometry: true,
          ),
          isTrue,
        );
      } else {
        hasThree = true;
        expect(problem.question, isNot(contains('(답: 번호만')));
        expect(problem.multipleChoiceGridLayout, isFalse);
        expect(
          geometryDiagramPrefersLeft(
            problem,
            levelId: 'E-CIR-01',
            elementaryGeometry: true,
          ),
          isTrue,
        );
      }
    }
    expect(hasThree, isTrue);
    expect(hasThreePointFourteen, isTrue);
  });

  test('초등 원·원기둥 설명은 π 대신 원주율을 사용한다', () {
    final generator = MathProblemGenerator();
    const levelIds = [
      'E-CIR-01',
      'E-CIR-02',
      'E-CIR-03',
      'E-CIR-04',
      'E-CIR-05',
      'E-CIR-06',
      'E-CIR-07',
      'E-CIR-08',
      'E-CIR-09',
      'E-CIR-10',
      'E-SOL-03',
      'E-SOL-04',
      'E-SOL-05',
      'E-SOL-08',
      'E-SOL-10',
      'E-SOL-11',
      'E-SOL-12',
    ];

    for (final levelId in levelIds) {
      for (final problem in generator.generate(levelId, 5)) {
        expect(problem.explanation, isNot(contains('π')), reason: levelId);
      }
    }
  });
}
