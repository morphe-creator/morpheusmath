import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';

/// 중등 함수에 고등 전용 개념이 섞이지 않았는지,
/// 이론 참고 그래프가 식·점과 맞는지 검증.
const _highSchoolOnly = [
  '라디안',
  '호도법',
  '공역',
  '치역',
  '합성함수',
  '역함수',
  '단위원',
  '자연로그',
];

Iterable<String> _allMiddleFnIds() => [
      ...middleCoordinatePlaneLevelIds,
      ...middleLinearFunctionLevelIds,
      ...middleQuadraticFunctionLevelIds,
    ];

void main() {
  final gen = FunctionProblemGenerator();

  bool hasHighSchoolTerm(String text) {
    for (final term in _highSchoolOnly) {
      if (text.contains(term)) return true;
    }
    if (RegExp(r'\bmod\b').hasMatch(text)) return true;
    return false;
  }

  test('중등 함수 개념 정리에 고등 전용 용어가 없다', () {
    for (final id in _allMiddleFnIds()) {
      if (!MiddleFunctionTheoryPages.hasTheory(id)) continue;
      final blob = MiddleFunctionTheoryPages.pagesFor(id).join('\n');
      expect(
        hasHighSchoolTerm(blob),
        isFalse,
        reason: '$id theory: $blob',
      );
    }
  });

  test('중등 함수 문항에 고등 전용 용어가 없다', () {
    for (final id in _allMiddleFnIds()) {
      final ps = gen.generate(id, 24);
      expect(ps, isNotEmpty, reason: id);
      for (final p in ps) {
        final blob = '${p.question}\n${p.answer}\n${p.explanation}';
        expect(
          hasHighSchoolTerm(blob),
          isFalse,
          reason: '$id\n$blob',
        );
      }
    }
  });

  test('M-FN-05: 식을 정리해 일차함수를 구분하고 고등 용어가 없다', () {
    final ps = gen.generate('M-FN-05', 80);
    final blob = ps.map((p) => '${p.question}\n${p.explanation}').join('\n');
    expect(blob.contains('라디안'), isFalse);
    expect(blob.contains('호의 중심각'), isFalse);
    expect(blob.contains('중심과 직선'), isFalse);
    expect(blob.contains('y=ax+b'), isTrue);
    expect(blob.contains('정리하면') || blob.contains('정리한'), isTrue);
    expect(blob.contains('반비례'), isTrue);
  });

  test('graphChoiceMark는 1~5만 ①~⑤, 0은 라벨 없음', () {
    expect(graphChoiceMark(1), '①');
    expect(graphChoiceMark(5), '⑤');
    expect(graphChoiceMark(0), isNull);
    expect(graphChoiceMark(6), isNull);
    expect(
      () => graphLineOptionLabel(
        const GraphLineDescriptor(
          index: 0,
          slopeNumerator: 1,
          slopeDenominator: 1,
          yIntercept: 1,
        ),
      ),
      returnsNormally,
    );
  });

  testWidgets('이론 참고 그래프: index 0 직선·Δ 힌트·쌍곡선이 예외 없이 그려진다',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 320,
            child: CoordinateGrid(
              mode: CoordinateGridMode.slopeGraph,
              enabled: false,
              minCoord: -7,
              maxCoord: 7,
              graphLines: [
                GraphLineDescriptor(
                  index: 0,
                  slopeNumerator: 1,
                  slopeDenominator: 1,
                  yIntercept: 1,
                ),
              ],
              hintPoints: [GridPoint(1, 2), GridPoint(4, 5)],
              showDeltaHints: true,
              showPointCoordinates: true,
              hyperbolaProducts: [6],
              latticePoints: [
                GridPoint(2, 3),
                GridPoint(-2, -3),
              ],
              showLatticeDots: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(CoordinateGrid), findsOneWidget);
  });

  test('기울기 참고 점 A(1,2) B(4,5)는 y=x+1 위이고 y=x 위가 아니다', () {
    expect(
      gridPointOnLine(
        const GridPoint(1, 2),
        slopeNumerator: 1,
        slopeDenominator: 1,
        yIntercept: 1,
      ),
      isTrue,
    );
    expect(
      gridPointOnLine(
        const GridPoint(4, 5),
        slopeNumerator: 1,
        slopeDenominator: 1,
        yIntercept: 1,
      ),
      isTrue,
    );
    expect(
      gridPointOnLine(
        const GridPoint(1, 2),
        slopeNumerator: 1,
        slopeDenominator: 1,
        yIntercept: 0,
      ),
      isFalse,
    );
  });

  test('반비례 참고점 xy=6 은 1·3사분면에 대칭이다', () {
    const pts = [
      GridPoint(2, 3),
      GridPoint(3, 2),
      GridPoint(-2, -3),
      GridPoint(-3, -2),
    ];
    for (final p in pts) {
      expect(p.x * p.y, 6, reason: '(${p.x},${p.y})');
    }
    expect(pts.any((p) => p.x > 0 && p.y > 0), isTrue);
    expect(pts.any((p) => p.x < 0 && p.y < 0), isTrue);
  });

  test('판별식 참고 포물선 교점 개수가 D 부호와 맞다', () {
    const dPos = ParabolaDescriptor(
      index: 0,
      aNumerator: 1,
      aDenominator: 1,
      c: -4,
    );
    const dZero = ParabolaDescriptor(
      index: 1,
      aNumerator: 1,
      aDenominator: 1,
      b: -2,
      c: 1,
    );
    const dNeg = ParabolaDescriptor(
      index: 2,
      aNumerator: 1,
      aDenominator: 1,
      c: 2,
    );
    expect(dPos.realRoots().length, 2);
    expect(dZero.realRoots().length, 1);
    expect(dNeg.realRoots(), isEmpty);
    expect(dPos.realRoots(), [-2, 2]);
    expect(dZero.vertexX, 1);
    expect(dZero.vertexY, 0);
  });

  test('꼭짓점형 참고 포물선 y=-(x-1)²+3 의 꼭짓점·한 점이 맞다', () {
    const p = ParabolaDescriptor(
      index: 0,
      aNumerator: -1,
      aDenominator: 1,
      b: 2,
      c: 2,
    );
    expect(p.vertexX, 1);
    expect(p.vertexY, 3);
    expect(p.yAt(3), -1);
  });
}
