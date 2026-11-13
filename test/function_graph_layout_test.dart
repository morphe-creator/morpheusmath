import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  MathProblem slopeSubjective(FunctionQuizKind kind) => MathProblem(
        question: '일차함수 그래프의 기울기를 구하세요.',
        answer: '2',
        explanation: 'test',
        functionExtras: FunctionProblemExtras(
          kind: kind,
          slopeNumerator: 2,
          slopeDenominator: 1,
          yIntercept: 1,
        ),
      );

  MathProblem mcTwoPoints() => MathProblem(
        question: '그래프의 두 점을 지나는 일차함수 식을 고르세요.\n'
            '(답: 번호 1~5)\n\n'
            '1. y=x\n'
            '2. y=2x\n'
            '3. y=3x\n'
            '4. y=x+1\n'
            '5. y=2x+1',
        answer: '2',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.linearFromTwoPoints,
          graphPoint1: GridPoint(1, 2),
          graphPoint2: GridPoint(2, 4),
        ),
      );

  MathProblem slopeRank() => MathProblem(
        question: '기울기가 가장 큰 직선은?',
        answer: '1',
        explanation: 'test',
        functionExtras: FunctionProblemExtras(
          kind: FunctionQuizKind.slopeRank,
          graphLines: [
            GraphLineDescriptor(
              index: 1,
              slopeNumerator: 2,
              slopeDenominator: 1,
              yIntercept: 0,
            ),
          ],
        ),
      );

  MathProblem quadraticACompareMc() => MathProblem(
        question: '좌표평면의 ①~④ 그래프 중 가장 a값이 큰 그래프를 고르세요.\n'
            '1. 그래프 ①\n'
            '2. 그래프 ②\n'
            '3. 그래프 ③\n'
            '4. 그래프 ④',
        answer: '1',
        explanation: 'test',
        functionExtras: FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticACompare,
          parabolas: [
            const ParabolaDescriptor(
              index: 1,
              aNumerator: 1,
              aDenominator: 1,
            ),
            const ParabolaDescriptor(
              index: 2,
              aNumerator: -1,
              aDenominator: 2,
            ),
          ],
        ),
      );

  MathProblem quadraticGraphChoiceMc() => MathProblem(
        question: '이차함수 y=x²+2x의 그래프를 고르세요.\n'
            '1. 그래프 ①\n'
            '2. 그래프 ②\n'
            '3. 그래프 ③\n'
            '4. 그래프 ④',
        answer: '2',
        explanation: 'test',
        functionExtras: FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticGraphChoice,
          parabolas: [
            const ParabolaDescriptor(
              index: 1,
              aNumerator: 1,
              aDenominator: 1,
              b: 2,
            ),
          ],
        ),
      );

  MathProblem quadraticIdentifyMc() => MathProblem(
        question: '다음 중 이차함수인 식을 고르세요.\n'
            '1. y = 3x²\n'
            '2. y = 2x + 1\n'
            '3. y = 4/x\n'
            '4. y = x³ - 1',
        answer: '1',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticIdentify,
        ),
      );

  MathProblem quadraticMaxMinMc() => MathProblem(
        question: 'y=-(x-1)²+3의 최댓값은?\n'
            '1. 3\n'
            '2. 1\n'
            '3. -3\n'
            '4. 없음',
        answer: '1',
        explanation: 'test',
        functionExtras: FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticGraphChoice,
          parabolas: [
            const ParabolaDescriptor(
              index: 1,
              aNumerator: -1,
              aDenominator: 1,
              b: 2,
              c: 2,
              showVertex: true,
            ),
          ],
        ),
      );

  MathProblem coordinateReadingKeypad() => MathProblem(
        question: '점 (3, -2)의 y좌표를 구하세요.\n(정수)',
        answer: '-2',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.linearFromTwoPoints,
          latticePoints: [GridPoint(3, -2)],
          targetPoint: GridPoint(3, -2),
          showLatticeDots: true,
          showPointCoordinates: true,
        ),
      );

  MathProblem coordinateReadingMc() => MathProblem(
        question: '점 (3, -2)은 어느 사분면에 있는가?\n'
            '1. 제1사분면\n'
            '2. 제2사분면\n'
            '3. 제3사분면\n'
            '4. 제4사분면',
        answer: '4',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.linearFromTwoPoints,
          latticePoints: [GridPoint(3, -2)],
          targetPoint: GridPoint(3, -2),
          showLatticeDots: true,
          showPointCoordinates: true,
        ),
      );

  group('주관식 → 문제 아래', () {
    for (final kind in [
      FunctionQuizKind.slopeFromGraph,
      FunctionQuizKind.slopeProportional,
      FunctionQuizKind.lineInterceptSingle,
      FunctionQuizKind.slopeFromIntercepts,
      FunctionQuizKind.linearFromIntercepts,
    ]) {
      test('$kind prefers left (below question)', () {
        final p = slopeSubjective(kind);
        expect(functionGraphPrefersLeft(p), isTrue);
        expect(functionGraphShowsOnRightTab(p), isFalse);
      });
    }

    test('좌표읽기 주관식은 문제 아래', () {
      final p = coordinateReadingKeypad();
      expect(functionGraphPrefersLeft(p), isTrue);
      expect(functionGraphShowsOnRightTab(p), isFalse);
    });
  });

  group('객관식 → 정답란 그래프 탭', () {
    test('linearFromTwoPoints MC on right tab', () {
      final p = mcTwoPoints();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });

    test('좌표읽기 객관식은 오른쪽 탭', () {
      final p = coordinateReadingMc();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });

    test('slopeRank on right tab', () {
      final p = slopeRank();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });

    test('quadraticACompare MC on right tab (not left)', () {
      final p = quadraticACompareMc();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });

    test('quadraticGraphChoice MC on right tab', () {
      final p = quadraticGraphChoiceMc();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });

    test('quadratic max/min with parabola on right tab', () {
      final p = quadraticMaxMinMc();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });
  });

  group('식·개념 → 그래프 없음', () {
    test('quadraticIdentify no graph', () {
      final p = quadraticIdentifyMc();
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isFalse);
    });

    test('quadraticAFromPoint without point data → no graph', () {
      final p = MathProblem(
        question: '이차함수 y=ax²의 그래프가 점 (2, 8)를 지날 때 a와 볼록 방향을 고르세요.\n'
            '1. a=2, 아래로 볼록\n'
            '2. a=-2, 위로 볼록\n'
            '3. a=2, 위로 볼록\n'
            '4. a=1, 아래로 볼록',
        answer: '1',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticAFromPoint,
        ),
      );
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isFalse);
    });

    test('quadraticAFromPoint with point → right tab', () {
      final p = MathProblem(
        question: '이차함수 y=ax²의 그래프가 점 (2, 8)를 지날 때 a와 볼록 방향을 고르세요.\n'
            '1. a=2, 아래로 볼록\n'
            '2. a=-2, 위로 볼록\n'
            '3. a=2, 위로 볼록\n'
            '4. a=1, 아래로 볼록',
        answer: '1',
        explanation: 'test',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticAFromPoint,
          graphPoint1: GridPoint(2, 8),
          showPointCoordinates: true,
        ),
      );
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    });
  });
}
