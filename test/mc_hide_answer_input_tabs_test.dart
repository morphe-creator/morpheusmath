import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  group('hidesAnswerInputTabs', () {
    test('numbered multiple-choice hides ink/keypad tabs', () {
      final p = MathProblem(
        question: 'y = sin x 의 주기는?\n1. 2π\n2. 4π\n3. π/2\n4. π',
        answer: '1',
        explanation: '주기 2π',
      );
      expect(multipleChoiceOptionCount(p), 4);
      expect(hidesAnswerInputTabs(p), isTrue);
    });

    test('OX quiz hides ink/keypad tabs', () {
      final p = MathProblem(
        question: '√2는 무리수이다.',
        answer: 'O',
        explanation: '무리수',
        isOxQuiz: true,
      );
      expect(hidesAnswerInputTabs(p), isTrue);
    });

    test('slopeRank (전용 객관식 UI) hides ink/keypad tabs', () {
      final p = MathProblem(
        question: '기울기가 가장 큰 그래프를 고르세요.',
        answer: '2',
        explanation: 'm 비교',
        functionExtras: const FunctionProblemExtras(
          kind: FunctionQuizKind.slopeRank,
          graphLines: [],
        ),
      );
      // 번호 줄 형식 아님 → option count null, 그래도 입력 탭 숨김
      expect(multipleChoiceOptionCount(p), isNull);
      expect(hidesAnswerInputTabs(p), isTrue);
    });

    test('subjective numeric keeps ink/keypad tabs', () {
      final p = MathProblem(
        question: '2 + 3 = ?',
        answer: '5',
        explanation: '5',
      );
      expect(multipleChoiceOptionCount(p), isNull);
      expect(hidesAnswerInputTabs(p), isFalse);
    });

    test('numeric answer without options is not treated as MC', () {
      final p = MathProblem(
        question: '기울기를 구하시오.',
        answer: '3',
        explanation: 'm=3',
      );
      expect(multipleChoiceOptionCount(p), isNull);
      expect(hidesAnswerInputTabs(p), isFalse);
    });
  });
}
