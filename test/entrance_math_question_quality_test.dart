import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/abs_inequality_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/abs_inequality_diagram_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inequality_region_choice_panel.dart';

void main() {
  test('고차 인수분해는 모호한 f(k) 안내 대신 표준 인수 문항을 쓴다', () {
    final problems = HighPolynomialProblemGenerator().generate('H-POLY-26', 30);
    expect(
      problems.any((p) => p.question.contains('고차식은 곱셈공식의 역만으로')),
      isFalse,
    );
    expect(
      problems.where((p) => p.question.contains('다음 중 f(x)의 인수인 것은?')),
      isNotEmpty,
    );
  });

  testWidgets('영역 문항은 말 보기 대신 2행 2열 그래프를 제시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 500,
            child: InequalityRegionChoicePanel(
              question:
                  '부등식 y≥x, 0≤x≤8 이 나타내는 영역을 고르세요.\n'
                  '1. 아래쪽\n2. 제4사분면\n3. x=8\n4. 위쪽 띠',
              enabled: true,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    for (var i = 1; i <= 4; i++) {
      expect(
        find.byKey(ValueKey('inequality-region-graph-$i')),
        findsOneWidget,
      );
    }
    expect(find.textContaining('직선 y=x 아래쪽 전체'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('절댓값 부등식 그래프는 진단 해설 높이에서 넘치지 않는다', (tester) async {
    final data = parseAbsInequalityDiagram('|x - 3| + |x - 7| < x - 1 의 해는?')!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 560,
            height: 210,
            child: Align(
              alignment: Alignment.topCenter,
              child: AbsInequalityDiagramPanel(data: data),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AbsInequalityDiagramPanel)).height,
      lessThanOrEqualTo(200),
    );
  });
}
