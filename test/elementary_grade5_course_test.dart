import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

import 'elementary_upper_kit.dart';

void main() {
  upperCourseTests(
    5,
    units: const [
      ('g5-mix', 1, '자연수의 혼합 계산'),
      ('g5-factor', 1, '약수와 배수'),
      ('g5-corr', 1, '대응 관계'),
      ('g5-reduce', 1, '약분과 통분'),
      ('g5-fracadd', 1, '분수의 덧셈과 뺄셈'),
      ('g5-area', 1, '다각형의 둘레와 넓이'),
      ('g5-round', 2, '수의 범위와 어림하기'),
      ('g5-fracmul', 2, '분수의 곱셈'),
      ('g5-sym', 2, '합동과 대칭'),
      ('g5-decmul', 2, '소수의 곱셈'),
      ('g5-cuboid', 2, '직육면체와 정육면체'),
      ('g5-avg', 2, '평균과 가능성'),
    ],
  );

  test('도형의 합동 문제는 기준 도형과 합동인 도형을 함께 보여 준다', () {
    final stage = unitG5Sym.trees.first.stages.single;

    for (var type = 0; type < 4; type++) {
      final problem = stage.gen(Random(20261126 + type), type);
      expect(problem.figure, isA<ElemRowFigure>(), reason: '합동 문제 유형 $type');

      final pair = problem.figure! as ElemRowFigure;
      expect(pair.children, hasLength(2));
      expect(pair.children, everyElement(isA<ElemPolyFigure>()));
      expect(pair.joiner, '≡');
      expect(pair.caption, contains('서로 합동'));
    }
  });

  test('대응변과 대응각에 주어진 값과 물음표가 각각 표시된다', () {
    final stage = unitG5Sym.trees.first.stages.single;

    final sideProblem = stage.gen(Random(7), 0);
    final sidePair = sideProblem.figure! as ElemRowFigure;
    final sideSource = sidePair.children.first as ElemPolyFigure;
    final sideTarget = sidePair.children.last as ElemPolyFigure;
    expect(sideSource.vertexLabels, const ['ㄱ', 'ㄴ', 'ㄷ']);
    expect(sideSource.sideLabels.first, endsWith('cm'));
    expect(sideTarget.vertexLabels, const ['ㄹ', 'ㅁ', 'ㅂ']);
    expect(sideTarget.sideLabels.first, '?');

    final angleProblem = stage.gen(Random(8), 1);
    final anglePair = angleProblem.figure! as ElemRowFigure;
    final angleSource = anglePair.children.first as ElemPolyFigure;
    final angleTarget = anglePair.children.last as ElemPolyFigure;
    expect(angleSource.vertexLabels[1], contains('°'));
    expect(angleTarget.vertexLabels[1], contains('?'));
  });

  testWidgets('두 합동 도형이 학습 화면 크기에서 함께 그려진다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(920, 414);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final stage = unitG5Sym.trees.first.stages.single;
    final problem = stage.gen(Random(11), 0);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 560,
            height: 280,
            child: ElemFigureView(problem.figure!),
          ),
        ),
      ),
    );

    expect(find.byType(CustomPaint), findsAtLeastNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
