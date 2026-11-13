import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';

void main() {
  test('formatA1rPair and sequenceAnswersEqual (유틸 유지)', () {
    final ans = formatA1rPair(3, -2);
    expect(ans, 'a1:3,r:-2');
    expect(sequenceAnswersEqual(ans, 'a1:3,r:-2'), isTrue);
    expect(sequenceAnswersEqual(ans, '3,-2'), isTrue);
    expect(sequenceAnswersEqual(ans, 'a1:3,r:2'), isFalse);
  });

  test('SEQ-19는 a1d 이중 칸을 쓰지 않음 (객관식)', () {
    expect(needsA1dSequentialInput('SEQ-19', 'a1:2,r:3'), isFalse);
    expect(needsA1dSequentialInput('SEQ-19', '2'), isFalse);
    expect(needsA1dSequentialInput('SEQ-02', 'a1:2,d:3'), isTrue);
  });

  test('SEQ-19 생성: 4지 객관식 · a₁·r 짝', () {
    final problems =
        ArithmeticSequenceProblemGenerator().generate('SEQ-19', 20);
    expect(problems.length, 20);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    final pairRe = RegExp(r'a₁=(-?\d+),\s*r=(-?\d+)');

    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 4, reason: p.question);
      final ans = int.parse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
      final chosen = opts[ans - 1].group(2)!.trim();
      expect(pairRe.hasMatch(chosen), isTrue, reason: chosen);

      // 보기 네 개가 서로 다름
      final labels = opts.map((m) => m.group(2)!.trim()).toSet();
      expect(labels.length, 4);

      // 해설에 정답 짝이 포함
      expect(p.explanation.contains(chosen), isTrue, reason: p.explanation);
    }
  });

  test('SequenceA1dAnswerInput ratio mode combined (유틸)', () {
    final input = SequenceA1dAnswerInput()
      ..second = SequencePairSecond.r
      ..a1 = '5'
      ..d = '2';
    expect(input.isRatioMode, isTrue);
    expect(input.isComplete, isTrue);
    expect(input.combined, 'a1:5,r:2');
  });
}
