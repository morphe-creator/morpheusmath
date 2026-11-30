import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/practice_unlock_policy.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/slope_rank_question_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  test('100% 정답은 시간이 느려 계산 등급이 C여도 B를 보장한다', () {
    expect(
      GradingCalculator.applyPerfectAccuracyFloor(
        grade: MathGrade.c,
        correctCount: 20,
        totalCount: 20,
      ),
      MathGrade.b,
    );
    expect(
      GradingCalculator.applyPerfectAccuracyFloor(
        grade: MathGrade.c,
        correctCount: 19,
        totalCount: 20,
      ),
      MathGrade.c,
    );
  });

  test('전체 20문항 100%는 B등급이어도 다음 경로를 연다', () {
    expect(
      PracticeUnlockPolicy.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.b,
        perfectAccuracy: true,
      ),
      isTrue,
    );
    expect(
      PracticeUnlockPolicy.recordsLevelUnlock(
        typeId: null,
        questionCount: 20,
        grade: MathGrade.b,
      ),
      isFalse,
    );
  });

  test('100% 정답으로 보장된 B등급은 별을 환급하지 않는다', () {
    expect(mathGradeRefundsStar(MathGrade.b), isFalse);
    expect(mathGradeRefundsStar(MathGrade.a), isTrue);
    expect(mathGradeRefundsStar(MathGrade.s), isTrue);
  });

  test('O/X 문제의 본문에는 중복 입력 안내가 표시되지 않는다', () {
    const problem = MathProblem(
      question: '“x > 2 이다.” 이 문장은 명제인가? (O/X)',
      answer: 'X',
      explanation: 'x의 값에 따라 달라진다.',
      isOxQuiz: true,
    );
    expect(visibleQuestionStem(problem), '“x > 2 이다.” 이 문장은 명제인가?');
  });

  testWidgets('진단평가 기울기 문항은 보기에 함수식을 함께 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SlopeRankQuestionPanel(
            stem: '기울기가 가장 큰 것은?',
            graphLines: const [
              GraphLineDescriptor(
                index: 1,
                slopeNumerator: 2,
                slopeDenominator: 1,
                yIntercept: 0,
              ),
            ],
            enabled: true,
            showEquations: true,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.textContaining('y=2x'), findsOneWidget);
  });
}
