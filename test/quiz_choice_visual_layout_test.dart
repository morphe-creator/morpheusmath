import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  test('자료가 있을 수 있는 객관식은 자료를 오른쪽으로 보낸다', () {
    const mc = MathProblem(
      question:
          '(-1)+(3)+(-4)+(6)에서 양수끼리와 음수끼리 먼저 묶어 계산할 수 있는 이유로 가장 알맞은 것은?\n'
          '(답: 번호 1~4)\n'
          '1. 음수는 항상 마지막에 계산해야 하기 때문이다\n'
          '2. 덧셈에서는 항의 순서와 묶는 방법을 바꾸어도 결과가 같기 때문이다\n'
          '3. 괄호가 있는 수는 모두 먼저 계산해야 하기 때문이다\n'
          '4. 양수의 절댓값이 항상 음수의 절댓값보다 크기 때문이다',
      answer: '2',
      explanation: '',
    );
    expect(multipleChoiceOptionCount(mc), 4);
    expect(hidesAnswerInputTabs(mc), isTrue, reason: '객관식에는 필기·키패드 탭이 없다');
    expect(choiceVisualGoesRight(mc), isTrue);
  });

  test('OX도 자료를 오른쪽으로 보낸다', () {
    const ox = MathProblem(
      question: '√4는 무리수이다.',
      answer: 'X',
      explanation: '',
      isOxQuiz: true,
    );
    expect(choiceVisualGoesRight(ox), isTrue);
  });

  test('계산 주관식은 수직선을 문제 아래에 그대로 둔다', () {
    const calc = MathProblem(
      question: '(-1)+(3)+(-4)+(6) = ',
      answer: '4',
      explanation: '',
      horizontalLayout: true,
    );
    expect(multipleChoiceOptionCount(calc), isNull);
    expect(choiceVisualGoesRight(calc), isFalse);
  });
}
