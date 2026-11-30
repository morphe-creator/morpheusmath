import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  group('special equation answer grader', () {
    test('표준 토큰과 기존 저장 문자열을 같은 특수해로 본다', () {
      expect(
        specialEquationAnswersEqual(kNoSolutionToken, '해 없음'),
        isTrue,
      );
      expect(specialEquationAnswersEqual('해 없음', '해가 없다'), isTrue);
      expect(specialEquationAnswersEqual('해 없음', '불능'), isTrue);
      expect(
        specialEquationAnswersEqual(kInfiniteSolutionsToken, '모든 수'),
        isTrue,
      );
      expect(specialEquationAnswersEqual('모든 수', '무수히 많음'), isTrue);
      expect(specialEquationAnswersEqual('모든 실수', '무수히 많다'), isTrue);
      expect(specialEquationAnswersEqual('모든 수', '부정'), isTrue);
    });

    test('서로 다른 특수해나 숫자 답은 다르다', () {
      expect(specialEquationAnswersEqual('해 없음', '모든 수'), isFalse);
      expect(
        specialEquationAnswersEqual(kNoSolutionToken, kInfiniteSolutionsToken),
        isFalse,
      );
      expect(specialEquationAnswersEqual('해 없음', '0'), isFalse);
      expect(specialEquationAnswersEqual('3', '모든 수'), isFalse);
    });

    test('numericAnswersEqual도 토큰과 기존 문자열을 받는다', () {
      expect(numericAnswersEqual('해 없음', kNoSolutionToken), isTrue);
      expect(numericAnswersEqual('모든 수', kInfiniteSolutionsToken), isTrue);
      expect(numericAnswersEqual('해 없음', '해가 없다'), isTrue);
      expect(numericAnswersEqual('모든 수', '무수히 많음'), isTrue);
      expect(numericAnswersEqual('해 없음', '3'), isFalse);
      expect(numericAnswersEqual('3', '무수히 많음'), isFalse);
      expect(numericAnswersEqual('2', '2'), isTrue);
    });

    test('토큰은 한글로 보여 주고 기존 문구는 유지한다', () {
      expect(formatSpecialEquationAnswer(kNoSolutionToken), '해 없음');
      expect(
        formatSpecialEquationAnswer(kInfiniteSolutionsToken),
        '무수히 많음',
      );
      expect(formatSpecialEquationAnswer('해 없음'), '해 없음');
      expect(formatSpecialEquationAnswer('모든 수'), '모든 수');
      expect(formatSpecialEquationAnswer('12'), '12');
    });
  });

  group('특수해 버튼 표시 여부', () {
    test('레벨 플래그에서는 꺼지고, 옛 문항 문구가 있으면 켜진다', () {
      expect(allowsSpecialEquationAnswers('M-EQ-14'), isFalse);
      expect(allowsSpecialEquationAnswers('M-EQ-01'), isFalse);
      expect(allowsSpecialEquationAnswers('M-EQ-03'), isFalse);
      expect(allowsSpecialEquationAnswers('M-EQ-07'), isFalse);
      expect(allowsSpecialEquationAnswers('M-INEQ-09'), isFalse);
      expect(allowsSpecialEquationAnswers('M-QUAD-11'), isFalse);
      expect(allowsSpecialEquationAnswers(null), isFalse);
      expect(
        allowsSpecialEquationAnswers(
          'M-EQ-14',
          question: '2x+3=2x+3 의 해는?\n(답: 모든 수 또는 해 없음)',
        ),
        isTrue,
      );
      expect(
        allowsSpecialEquationAnswers(
          null,
          question: '2x+3=2x+5 의 해는?\n(답: 모든 수 또는 해 없음)',
        ),
        isTrue,
      );
    });
  });

  group('AnswerKeypad 특수해 버튼', () {
    testWidgets('플래그가 켜지면 해 없음·무수히 많음 버튼이 보인다', (tester) async {
      String value = '';
      await tester.pumpWidget(
        _keypadHarness(
          value: value,
          showSpecial: true,
          onChanged: (next) => value = next,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('해 없음'), findsOneWidget);
      expect(find.text('무수히 많음'), findsOneWidget);

      await tester.tap(find.text('해 없음'));
      await tester.pump();
      expect(value, kNoSolutionToken);

      await tester.tap(find.text('무수히 많음'));
      await tester.pump();
      expect(value, kInfiniteSolutionsToken);
    });

    testWidgets('플래그가 꺼지면 특수해 버튼이 없다', (tester) async {
      await tester.pumpWidget(
        _keypadHarness(
          value: '',
          showSpecial: false,
          onChanged: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('해 없음'), findsNothing);
      expect(find.text('무수히 많음'), findsNothing);
    });
  });
}

Widget _keypadHarness({
  required String value,
  required bool showSpecial,
  required ValueChanged<String> onChanged,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('ko'),
    home: Scaffold(
      body: SizedBox(
        width: 360,
        height: 400,
        child: AnswerKeypad(
          value: value,
          onChanged: onChanged,
          showSpecialSolutionKeys: showSpecial,
        ),
      ),
    ),
  );
}
