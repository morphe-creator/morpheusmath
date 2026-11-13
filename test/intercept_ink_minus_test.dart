import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';

void main() {
  group('normalizeInkRecognition 마이너스', () {
    test('유니코드 마이너스·대시 → ASCII -', () {
      expect(normalizeInkRecognition('−3'), '-3');
      expect(normalizeInkRecognition('–3'), '-3');
      expect(normalizeInkRecognition('—3'), '-3');
      expect(normalizeInkRecognition('－3'), '-3');
      expect(normalizeMathMinusChars('−2'), '-2');
    });

    test('선행 오인식 t/l/_ 를 마이너스로', () {
      expect(normalizeInkRecognition('t3'), '-3');
      expect(normalizeInkRecognition('l5'), '-5');
      expect(normalizeInkRecognition('_2'), '-2');
    });
  });

  group('InterceptAnswerInput 필기', () {
    test('y절편 문항: singleAskX=false 이면 y 필드에 기록', () {
      final input = InterceptAnswerInput();
      input.applyInkRecognition('-2', singleAskX: false);
      expect(input.y, '-2');
      expect(input.x, isEmpty);
      expect(
        singleInterceptCombined(input, askX: false),
        'y:-2',
      );
    });

    test('x절편 문항: singleAskX=true 이면 x 필드에 기록', () {
      final input = InterceptAnswerInput();
      input.applyInkRecognition('−4', singleAskX: true);
      expect(input.x, '-4');
      expect(singleInterceptCombined(input, askX: true), 'x:-4');
    });

    test('유니코드 마이너스 필기 채점 동치', () {
      expect(
        functionAnswersEqual(
          'y:-2',
          '−2',
          FunctionQuizKind.interceptFromEquation,
        ),
        isTrue,
      );
      expect(
        functionAnswersEqual(
          'x:-3',
          '–3',
          FunctionQuizKind.lineInterceptSingle,
        ),
        isTrue,
      );
      expect(
        functionAnswersEqual(
          'y:-1',
          'y:−1',
          FunctionQuizKind.interceptFromEquation,
        ),
        isTrue,
      );
    });

    test('기울기 음수 분수 필기 동치', () {
      expect(
        functionAnswersEqual(
          '-1/2',
          '−1/2',
          FunctionQuizKind.slopeFromGraph,
        ),
        isTrue,
      );
      expect(
        functionAnswersEqual(
          '-2',
          '−2',
          FunctionQuizKind.slopeFromIntercepts,
        ),
        isTrue,
      );
    });
  });
}
