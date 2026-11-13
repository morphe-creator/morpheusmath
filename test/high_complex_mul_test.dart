import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';

void main() {
  test('H-CPX-04 곱셈 객관식', () {
    final g = MathProblemGenerator();
    final ps = g.generate('H-CPX-04', 15);
    expect(ps.length, 15);
    final badOneI = RegExp(r'[+\-]1i|(?<![0-9])1i');
    for (final p in ps) {
      expect(p.question.contains('1.'), isTrue, reason: p.question);
      expect(p.question.contains('4.'), isTrue);
      final ans = int.tryParse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
      // 주관식 re/im 칸 미사용
      expect(needsA1dSequentialInput('H-CPX-04', p.answer), isFalse);
      expect(isReImExpectedAnswer(p.answer), isFalse);
      // 곱셈 문제
      expect(
        p.question.contains(')(') || p.question.contains(')×('),
        isTrue,
        reason: p.question,
      );
      expect(badOneI.hasMatch(p.question), isFalse, reason: p.question);
      // 정답 보기가 a+bi 꼴 (또는 실수/순허수)
      final lines = p.question.split('\n');
      final opt = lines
          .firstWhere((l) => l.startsWith('$ans.'))
          .replaceFirst(RegExp(r'^\d+\.\s*'), '')
          .trim();
      expect(opt, isNotEmpty);
      expect(opt.startsWith('re:'), isFalse);
    }
  });

  test('re/im 유틸(다른 용도) 유지', () {
    final input = SequenceA1dAnswerInput()..second = SequencePairSecond.reIm;
    expect(input.incompleteWarningMessage, contains('실수부분'));
    input.a1 = '3';
    expect(input.incompleteWarningMessage, contains('허수부분'));
    input.d = '-2';
    expect(input.isComplete, isTrue);
    expect(input.combined, 're:3,im:-2');
    expect(reImAnswersEqual('re:3,im:-2', input.combined), isTrue);
  });
}
