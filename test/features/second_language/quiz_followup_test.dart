import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/vocab_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<ReadingQuizItem> _sample() => List.generate(
  3,
  (i) => ReadingQuizItem(
    id: 'test$i',
    prompt: '읽기 문제 $i',
    choices: const ['책', '집', '학교', '사과'],
    correctIndex: i,
    explanation: '글자와 뜻을 연결해요.',
  ),
);

Future<SharedPreferences> _open(WidgetTester tester, Widget screen) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push<bool>(MaterialPageRoute<bool>(builder: (_) => screen)),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
  return prefs;
}

Future<void> _confirm(WidgetTester tester, int choice) async {
  final button = find.byKey(ValueKey('second-lang-choice-$choice'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  expect(find.textContaining('한 번 더 눌러 확정'), findsOneWidget);
  await tester.tap(button);
  await tester.pumpAndSettle();
  expect(find.text('해설'), findsOneWidget);
  final next = find.byKey(const ValueKey('second-lang-quiz-next'));
  await tester.ensureVisible(next);
  await tester.tap(next);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('가로 문제·보기 좌우, 보스 콤보·별·오답 복습 및 최고 점수 보존', (tester) async {
    tester.view.physicalSize = const Size(880, 410);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await _open(
      tester,
      ReadingQuizScreen(
        title: '미니 보스',
        unitId: 'sample_boss',
        bossMode: true,
        items: _sample(),
      ),
    );
    final left = find.byKey(const ValueKey('second-lang-question-pane'));
    final right = find.byKey(const ValueKey('second-lang-answer-pane'));
    expect(tester.getTopLeft(left).dx, lessThan(tester.getTopLeft(right).dx));
    await tester.tap(find.byTooltip('글자 크기 키우기'));
    await tester.pumpAndSettle();
    await _confirm(tester, 0);
    expect(find.text('🔥 1 콤보'), findsOneWidget);
    await _confirm(tester, 3);
    expect(find.text('🔥 0 콤보'), findsOneWidget);
    await _confirm(tester, 2);
    expect(find.text('★ ☆ ☆'), findsOneWidget);
    expect(
      SecondLanguageProgress.bestScore(
        prefs,
        'sample_boss',
        SecondLanguageProgress.partQuiz,
      ),
      67,
    );
    await tester.ensureVisible(find.text('오답 복습'));
    await tester.tap(find.text('오답 복습'));
    await tester.pumpAndSettle();
    expect(find.text('읽기 문제 1'), findsOneWidget);
    await _confirm(tester, 1);
    expect(find.text('오답 복습을 마쳤어요.'), findsOneWidget);
    expect(
      SecondLanguageProgress.bestScore(
        prefs,
        'sample_boss',
        SecondLanguageProgress.partQuiz,
      ),
      67,
    );
    await tester.ensureVisible(find.text('돌아가기'));
    await tester.tap(find.text('돌아가기'));
    await tester.pumpAndSettle();
    expect(find.text('열기'), findsOneWidget);
  });

  testWidgets('닮은 글자 가이드 후 좁은 화면 문제와 보기 세로 배치', (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(
      tester,
      ReadingQuizScreen(
        title: '닮은 글자',
        unitId: 'sample_twins',
        items: _sample(),
        comparisonCards: const [
          LanguageGuideCard(
            title: 'シ와 ツ',
            text: '점과 마지막 획 방향을 보세요.',
            glyphs: ['シ', 'ツ'],
          ),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.text('シ')).dx,
      lessThan(tester.getTopLeft(find.text('ツ')).dx),
    );
    await tester.tap(find.text('비교 퀴즈 시작'));
    await tester.pumpAndSettle();
    final left = find.byKey(const ValueKey('second-lang-question-pane'));
    final right = find.byKey(const ValueKey('second-lang-answer-pane'));
    expect(tester.getTopLeft(left).dy, lessThan(tester.getTopLeft(right).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('학교 개념 카드 뒤에 표현 연습과 완료 버튼', (tester) async {
    final prefs = await _open(
      tester,
      const VocabPracticeScreen(
        unit: VocabConversationUnit(
          id: 'school_test',
          number: 1,
          title: '학교 일본어',
          summary: '',
          words: [
            LanguageExampleWord(
              word: '学生です',
              reading: '가쿠세이데스',
              romaji: 'gakusei desu',
              meaningKo: '학생입니다',
            ),
          ],
          conceptCards: [
            LanguageGuideCard(title: '정중한 です', text: '명사 뒤에 붙어요.'),
          ],
        ),
      ),
    );
    expect(find.text('정중한 です'), findsOneWidget);
    final complete = find.widgetWithText(TextButton, '학습 완료');
    expect(tester.widget<TextButton>(complete).onPressed, isNull);
    await tester.tap(find.text('듣고 말하기 연습'));
    await tester.pumpAndSettle();
    expect(find.text('学生です'), findsOneWidget);
    expect(tester.widget<TextButton>(complete).onPressed, isNull);
    final practice = find.text('발음 표기를 보고 따라 말했어요');
    await tester.ensureVisible(practice);
    await tester.tap(practice);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(complete).onPressed, isNotNull);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(
      SecondLanguageProgress.bestScore(
        prefs,
        'school_test',
        SecondLanguageProgress.partStudy,
      ),
      100,
    );
  });
}
