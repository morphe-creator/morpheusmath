import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/domain/word_theme_progression.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/previous_unit_test_dialog.dart';

WordTheme _theme(String id, {int words = 8, String name = '단어장'}) {
  return WordTheme(
    id: id,
    gradeBand: GradeBand.elementary,
    nameKo: name,
    nameEn: name,
    words: [for (var i = 0; i < words; i++) WordEntry(en: 'w$i', ko: '뜻$i')],
  );
}

void main() {
  test('previous curriculum theme skips user wordbooks', () {
    final themes = [
      _theme('elem_a', name: '가족'),
      _theme('my_note', name: '내 단어'),
      _theme('user_extra', name: '추가'),
      _theme('elem_b', name: '학교'),
    ];

    expect(previousCurriculumWordTheme(themes, 0), isNull);
    expect(previousCurriculumWordTheme(themes, 3)?.id, 'elem_a');
    expect(previousCurriculumWordTheme(themes, 1)?.id, 'elem_a');
  });

  test('default test count matches the launch dialog', () {
    expect(defaultWordTestCount(_theme('short', words: 8)), 8);
    expect(defaultWordTestCount(_theme('long', words: 25)), 10);
    expect(defaultWordTestCount(_theme('edge', words: 20)), 20);

    final cloze = WordTheme(
      id: 'cloze',
      gradeBand: GradeBand.middle,
      nameKo: '빈칸',
      nameEn: 'Cloze',
      words: const [],
      quizType: WordQuizType.clozeHandwriting,
      groups: [
        for (var i = 0; i < 21; i++)
          WordGroup(
            essentialEn: 'w$i',
            essentialKo: '뜻$i',
            synonyms: const [],
            antonyms: const [],
            mainExample: 'ex',
            difference: '',
          ),
      ],
    );
    expect(cloze.vocabCountFor(WordVocabMode.basic), 21);
    expect(defaultWordTestCount(cloze), 10);
  });

  testWidgets('locked wordbook asks to enter the previous test', (
    tester,
  ) async {
    PreviousUnitTestChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                choice = await showPreviousUnitTestDialog(
                  context,
                  previousTitle: '가족',
                  starCost: 2,
                  canSpendStars: true,
                );
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    expect(
      find.text('이전 단원의 테스트를 완료해야 진행할 수 있습니다.\n\n바로 이전 단원 「가족」 테스트로 들어갈까요?'),
      findsOneWidget,
    );

    await tester.tap(find.text('테스트로 들어가기'));
    await tester.pumpAndSettle();
    expect(choice, PreviousUnitTestChoice.enterTest);
  });

  testWidgets('cancel leaves the next wordbook closed', (tester) async {
    PreviousUnitTestChoice? choice = PreviousUnitTestChoice.enterTest;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                choice = await showPreviousUnitTestDialog(
                  context,
                  previousTitle: '학교',
                  starCost: 3,
                  canSpendStars: false,
                );
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    final starButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '만능별 3개로 열기'),
    );
    expect(starButton.onPressed, isNull);

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(choice, isNull);
    expect(find.text('테스트로 들어가기'), findsNothing);
  });

  testWidgets('star unlock stays available from the same popup', (
    tester,
  ) async {
    PreviousUnitTestChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                choice = await showPreviousUnitTestDialog(
                  context,
                  previousTitle: '학교',
                  starCost: 2,
                  canSpendStars: true,
                );
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('만능별 2개로 열기'));
    await tester.pumpAndSettle();
    expect(choice, PreviousUnitTestChoice.unlockWithStars);
  });
}
