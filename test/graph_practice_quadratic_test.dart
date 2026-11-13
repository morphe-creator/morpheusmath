import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_generators/quadratic.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_models.dart';

void main() {
  test('이차함수 그래프 고르기 은행은 재현 가능한 20문항 이상을 만든다', () {
    final first = QuadraticGraphPracticeGenerator.generate(
      setIndex: 7,
      type: GraphPracticeType.graphChoice,
    );
    final second = QuadraticGraphPracticeGenerator.generate(
      setIndex: 7,
      type: GraphPracticeType.graphChoice,
    );

    expect(first.length, greaterThanOrEqualTo(20));
    expect(first.map((item) => item.id), second.map((item) => item.id));
    expect(first.every(GraphPracticeValidator.isValid), isTrue);
    expect(first.map((item) => item.id).toSet().length, first.length);
    expect(first.every((item) => item.choices.every((choice) => choice.isGraph)), isTrue);
  });

  test('이차함수 말로 설명하기 은행은 정답 위치를 섞고 길이 단서를 피한다', () {
    final items = QuadraticGraphPracticeGenerator.generate(
      setIndex: 11,
      type: GraphPracticeType.explanationChoice,
    );
    final positions = <int>{};

    expect(items.length, greaterThanOrEqualTo(20));
    expect(items.every(GraphPracticeValidator.isValid), isTrue);
    expect(GraphPracticeValidator.isLengthBiasAcceptable(items), isTrue);
    for (final item in items) {
      positions.add(item.answerIndex);
      expect(item.choices.every((choice) => choice.isText), isTrue);
    }
    expect(positions.length, greaterThanOrEqualTo(3));
  });

  test('10문항 세트는 유형 A 5개와 유형 B 5개를 섞어 만든다', () {
    final items = [
      ...QuadraticGraphPracticeGenerator.generate(
        setIndex: 3,
        type: GraphPracticeType.graphChoice,
        count: 5,
      ),
      ...QuadraticGraphPracticeGenerator.generate(
        setIndex: 3,
        type: GraphPracticeType.explanationChoice,
        count: 5,
      ),
    ];

    expect(items, hasLength(10));
    expect(items.where((item) => item.type == GraphPracticeType.graphChoice), hasLength(5));
    expect(items.where((item) => item.type == GraphPracticeType.explanationChoice), hasLength(5));
  });
}
