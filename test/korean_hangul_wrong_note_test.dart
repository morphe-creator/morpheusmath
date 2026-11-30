import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_wrong_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const phone = Size(360, 640);
  const landscape = Size(800, 360);

  const speechItem = KoreanHangulWrongItem(
    ageId: 'grade2',
    source: KoreanHangulWrongSource.speech,
    questionId: 'EL12-EXPR-A-001',
    prompt: '선생님께 연필을 빌릴 때 가장 알맞은 말은 무엇일까요?',
    choices: ['연필 줘.', '연필 빌려도 돼요?', '연필 내놔.', '연필 있냐?'],
    correctIndex: 1,
    explanation: '선생님께 부탁할 때는 공손하게 말하면 좋아.',
  );

  test('틀린 문항은 그 나이에만 남고 연속 3번 맞히면 빠진다', () async {
    final note = await _note();
    await note.recordWrong(speechItem);
    await note.recordWrong(
      speechItem.copyWith(correctStreak: 2).butAge('preschool'),
    );
    expect(note.forAge('grade2'), hasLength(1));
    expect(note.forAge('preschool'), hasLength(1));
    expect(note.forAge('grade1'), isEmpty);
    expect(note.forAge('grade2').single.correctStreak, 0);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.mathWrongPool), isNull);
    expect(prefs.getString(StorageKeys.wordWrongPool), isNull);
    expect(prefs.getString(StorageKeys.hangulWrongPool), isNotNull);

    expect(
      await note.recordReviewCorrect(
        ageId: 'grade2',
        source: KoreanHangulWrongSource.speech,
        questionId: speechItem.questionId,
      ),
      isFalse,
    );
    expect(note.forAge('grade2').single.correctStreak, 1);
    await note.recordWrong(speechItem);
    expect(note.forAge('grade2').single.correctStreak, 0);

    for (var time = 0; time < 2; time++) {
      expect(
        await note.recordReviewCorrect(
          ageId: 'grade2',
          source: KoreanHangulWrongSource.speech,
          questionId: speechItem.questionId,
        ),
        isFalse,
      );
    }
    expect(
      await note.recordReviewCorrect(
        ageId: 'grade2',
        source: KoreanHangulWrongSource.speech,
        questionId: speechItem.questionId,
      ),
      isTrue,
    );
    expect(note.forAge('grade2'), isEmpty);
    expect(note.forAge('preschool'), hasLength(1));
  });

  test('틀린문제에서 다시 틀리면 연속 횟수는 처음부터다', () async {
    final note = await _note();
    await note.recordWrong(speechItem);
    await note.recordReviewCorrect(
      ageId: 'grade2',
      source: KoreanHangulWrongSource.speech,
      questionId: speechItem.questionId,
    );
    await note.recordReviewCorrect(
      ageId: 'grade2',
      source: KoreanHangulWrongSource.speech,
      questionId: speechItem.questionId,
    );
    await note.recordReviewWrong(
      ageId: 'grade2',
      source: KoreanHangulWrongSource.speech,
      questionId: speechItem.questionId,
    );
    expect(note.forAge('grade2').single.correctStreak, 0);
  });

  test('보기가 없는 문항은 저장하지 않는다', () async {
    final note = await _note();
    await note.recordWrong(
      const KoreanHangulWrongItem(
        ageId: 'preschool',
        source: KoreanHangulWrongSource.concept,
        questionId: 'broken',
        prompt: '고를 수 없는 문제',
        choices: ['하나'],
        correctIndex: 0,
        explanation: '없음',
      ),
    );
    expect(note.loadAll(), isEmpty);
  });

  for (final size in [phone, landscape]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} 빈 틀린문제는 안내만 보여 준다',
      (tester) async {
        final note = await _note();
        await _show(
          tester,
          size,
          KoreanHangulWrongScreen(ageId: 'preschool', note: note),
        );
        expect(find.byKey(const Key('hangul-wrong-empty')), findsOneWidget);
        expect(find.text('틀린 문제가 여기에 모여요.'), findsOneWidget);
        expect(find.textContaining('맞춤법'), findsNothing);
        expect(find.text('주격조사'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('옛 개념학습 틀린문제는 저장은 남고 목록·다시 풀기에는 나오지 않는다', (
    tester,
  ) async {
    final note = await _note();
    const conceptItem = KoreanHangulWrongItem(
      ageId: 'grade2',
      source: KoreanHangulWrongSource.concept,
      questionId: 'OLD-CONCEPT-1',
      prompt: '옛 개념학습 문제예요.',
      choices: ['가', '나'],
      correctIndex: 0,
      explanation: '가가 맞아요.',
    );
    await note.recordWrong(conceptItem);
    await note.recordWrong(speechItem);
    await _show(
      tester,
      const Size(1280, 800),
      KoreanHangulWrongScreen(note: note, playSounds: false),
    );
    expect(find.text(speechItem.prompt), findsOneWidget);
    expect(find.text(conceptItem.prompt), findsNothing);
    expect(
      note.loadAll().where(
        (item) => item.source == KoreanHangulWrongSource.concept,
      ),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
  });

  test('틀린문제 출처 이름은 지금 활동 이름을 쓰고 저장 값은 그대로다', () {
    expect(
      KoreanHangulWrongSource.label(KoreanHangulWrongSource.pronounce),
      '소리 듣기',
    );
    expect(KoreanHangulWrongSource.pronounce, 'pronounce');
    expect(
      KoreanHangulWrongSource.label(KoreanHangulWrongSource.dictation),
      '받아쓰기',
    );
    expect(
      KoreanHangulWrongSource.label(KoreanHangulWrongSource.word),
      '낱말찾기',
    );
    expect(
      KoreanHangulWrongSource.label(KoreanHangulWrongSource.speech),
      '상황에 맞는 말',
    );
    for (final source in [
      KoreanHangulWrongSource.concept,
      KoreanHangulWrongSource.dictation,
      KoreanHangulWrongSource.word,
      KoreanHangulWrongSource.pronounce,
      KoreanHangulWrongSource.speech,
    ]) {
      expect(KoreanHangulWrongSource.label(source), isNot('발음 연습'));
    }
  });

  testWidgets('소리 듣기에서 틀린 문제는 출처가 「소리 듣기」로 보인다', (tester) async {
    final note = await _note();
    await note.recordWrong(
      const KoreanHangulWrongItem(
        ageId: 'preschool',
        source: KoreanHangulWrongSource.pronounce,
        questionId: 'LISTEN-LABEL-1',
        prompt: '소리를 듣고 같은 글자를 골라 봐.',
        choices: ['가', '나', '다', '마'],
        correctIndex: 0,
        explanation: '들려준 소리는 가야.',
        audioText: '가',
      ),
    );
    await _show(
      tester,
      phone,
      KoreanHangulWrongScreen(ageId: 'preschool', note: note, playSounds: false),
    );
    expect(find.textContaining('소리 듣기'), findsOneWidget);
    expect(find.textContaining('발음 연습'), findsNothing);
    expect(
      note.forAge('preschool').single.source,
      KoreanHangulWrongSource.pronounce,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('개념학습 틀린문제만 있으면 빈 안내를 보여 준다', (tester) async {
    final note = await _note();
    await note.recordWrong(
      const KoreanHangulWrongItem(
        ageId: 'grade1',
        source: KoreanHangulWrongSource.concept,
        questionId: 'OLD-CONCEPT-2',
        prompt: '옛 개념학습 문제 둘째예요.',
        choices: ['가', '나'],
        correctIndex: 1,
        explanation: '나가 맞아요.',
      ),
    );
    await _show(
      tester,
      phone,
      KoreanHangulWrongScreen(ageId: 'grade1', note: note),
    );
    expect(find.byKey(const Key('hangul-wrong-empty')), findsOneWidget);
    expect(find.text('옛 개념학습 문제 둘째예요.'), findsNothing);
    expect(note.forAge('grade1'), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('다른 나이의 틀린문제는 비어 있다', (tester) async {
    final note = await _note();
    await note.recordWrong(speechItem);
    await _show(
      tester,
      phone,
      KoreanHangulWrongScreen(ageId: 'grade1', note: note),
    );
    expect(find.byKey(const Key('hangul-wrong-empty')), findsOneWidget);
    expect(find.text(speechItem.prompt), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('틀린문제 문은 빈 안내를 연다', (tester) async {
    await _note();
    await _show(tester, landscape, const KoreanHangulLearningScreen());
    // 한글 길은 위에서 아래로 스크롤되고, 틀린문제는 맨 아래 「도구」에 있다.
    await tester.scrollUntilVisible(
      find.byKey(const Key('hangul-door-wrong')),
      80,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('hangul-path-board')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('hangul-door-wrong')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('hangul-wrong-empty')), findsOneWidget);
    expect(find.textContaining('맞춤법'), findsNothing);
    expect(find.text('주격조사'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('같은 문제를 연속 3번 맞히면 목록에서 빠진다', (tester) async {
    final note = await _note();
    await note.recordWrong(speechItem);
    await _show(
      tester,
      const Size(1280, 800),
      KoreanHangulWrongScreen(ageId: 'grade2', note: note, playSounds: false),
    );
    for (var round = 0; round < 3; round++) {
      expect(find.text(speechItem.prompt), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('hangul-wrong-choice-1')));
      await tester.pump();
      if (round == 2) {
        expect(find.text('3번 맞혀서 목록에서 빠졌어요.'), findsOneWidget);
      } else {
        expect(find.textContaining('연속 ${round + 1}번'), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('hangul-wrong-next')));
      await tester.pump();
      if (round < 2) {
        await tester.tap(find.byKey(const Key('hangul-wrong-again')));
        await tester.pump();
      }
    }
    expect(find.byKey(const Key('hangul-wrong-empty')), findsOneWidget);
    expect(note.forAge('grade2'), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('개념 문제에서 틀린 답만 그 나이에 저장한다', (tester) async {
    final note = await _note();
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    final question = KoreanElementaryGrammar.conceptQuestions.firstWhere(
      (item) => item.id == 'EL12-EXPR-A-001',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanElementaryTopicScreen(
        topic: topic,
        conceptPages: const [KoreanElementaryGrammar.greetingPage],
        interactiveCards: const [],
        commonMistakes: const [],
        conceptQuestions: [question],
        practiceQuestions: const [],
        showPracticeTab: false,
        wrongAgeId: 'grade2',
        wrongSource: KoreanHangulWrongSource.speech,
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, '다음'));
    await tester.pump();
    await tester.tap(find.textContaining('연필 줘.'));
    await tester.pump();
    await tester.tap(find.text('정답·해설 보기'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    final saved = note.forAge('grade2');
    expect(saved, hasLength(1));
    expect(saved.single.questionId, 'EL12-EXPR-A-001');
    expect(saved.single.source, KoreanHangulWrongSource.speech);
    expect(saved.single.correctIndex, 1);
    expect(note.forAge('preschool'), isEmpty);
  });

  testWidgets('개념 문제는 정답을 두 번 눌러야 확정된다', (tester) async {
    await _note();
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    final question = KoreanElementaryGrammar.conceptQuestions.firstWhere(
      (item) => item.id == 'EL12-EXPR-A-001',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanElementaryTopicScreen(
        topic: topic,
        titleText: '상황에 맞는 말',
        conceptPages: const [KoreanElementaryGrammar.greetingPage],
        interactiveCards: const [],
        commonMistakes: const [],
        conceptQuestions: [question],
        showPracticeTab: false,
        wrongAgeId: 'grade1',
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, '다음'));
    await tester.pump();
    final answer = find.textContaining('연필 빌려도 돼요?');
    await tester.tap(answer);
    await tester.pump();
    expect(find.text('정답이면 한 번 더 눌러 줘요.'), findsOneWidget);
    expect(find.textContaining('공손하게'), findsNothing);
    await tester.tap(answer);
    await tester.pump();
    expect(find.textContaining('공손하게'), findsOneWidget);
  });

  testWidgets('상황에 맞는 말 학습창 제목은 어두운 테마에서도 진하다', (tester) async {
    await _note();
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: KoreanElementaryTopicScreen(
            topic: topic,
            titleText: '상황에 맞는 말',
            conceptPages: const [KoreanElementaryGrammar.greetingPage],
            showPracticeTab: false,
          ),
        ),
      ),
    );
    await tester.pump();
    final title = tester.element(
      find.descendant(of: find.byType(AppBar), matching: find.text('상황에 맞는 말')),
    );
    expect(DefaultTextStyle.of(title).style.color, const Color(0xFF12345B));
    final body = tester.widget<Text>(find.textContaining('사람을 만나면'));
    expect(body.style?.color, const Color(0xFF173D67));
  });

  testWidgets('개념 문제의 정답은 틀린문제에 들어가지 않는다', (tester) async {
    final note = await _note();
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    final question = KoreanElementaryGrammar.conceptQuestions.firstWhere(
      (item) => item.id == 'EL12-EXPR-A-001',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanElementaryTopicScreen(
        topic: topic,
        conceptPages: const [KoreanElementaryGrammar.greetingPage],
        interactiveCards: const [],
        commonMistakes: const [],
        conceptQuestions: [question],
        showPracticeTab: false,
        wrongAgeId: 'grade2',
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, '다음'));
    await tester.pump();
    await tester.tap(find.textContaining('연필 빌려도 돼요?'));
    await tester.pump();
    await tester.tap(find.text('정답·해설 보기'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    expect(note.loadAll(), isEmpty);
  });

  testWidgets('나이를 넘기지 않은 개념 화면은 틀린문제에 저장하지 않는다', (tester) async {
    final note = await _note();
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    final question = KoreanElementaryGrammar.conceptQuestions.firstWhere(
      (item) => item.id == 'EL12-EXPR-A-001',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanElementaryTopicScreen(
        topic: topic,
        conceptPages: const [KoreanElementaryGrammar.greetingPage],
        interactiveCards: const [],
        commonMistakes: const [],
        conceptQuestions: [question],
        showPracticeTab: false,
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, '다음'));
    await tester.pump();
    await tester.tap(find.textContaining('연필 줘.'));
    await tester.pump();
    await tester.tap(find.text('정답·해설 보기'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    expect(note.loadAll(), isEmpty);
  });

  testWidgets('소리 듣기(발음)에서 틀린 소리만 그 나이에 저장한다', (tester) async {
    final note = await _note();
    const question = KoreanHangulPracticeQuestion(
      id: 'LISTEN-001',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: '가',
      choices: ['가', '나', '다', '마'],
      answer: '가',
      explanation: '들려준 소리는 가야.',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanHangulPronunciationScreen(
        level: KoreanHangulLearningLevel.preschool,
        questions: const [question],
        wrongAgeId: 'preschool',
        playSounds: false,
        speakText: (_) async {},
      ),
    );
    await tester.tap(find.text('나'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    expect(note.forAge('preschool'), isEmpty);
    await tester.tap(find.text('나'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    final saved = note.forAge('preschool');
    expect(saved, hasLength(1));
    expect(saved.single.source, KoreanHangulWrongSource.pronounce);
    expect(saved.single.questionId, 'LISTEN-001');
    expect(saved.single.choices, contains('가'));
    expect(note.forAge('grade2'), isEmpty);
  });

  test('소리 듣기(발음)에서 틀린 소리는 그 나이 키로만 저장한다', () async {
    final note = await _note();
    await KoreanHangulWrongNote.remember(
      ageId: 'preschool',
      source: KoreanHangulWrongSource.pronounce,
      questionId: 'LISTEN-001',
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      choices: const ['가', '나', '다', '마'],
      correctIndex: 0,
      explanation: '들려준 소리는 가야.',
      audioText: '가',
    );
    final saved = note.forAge('preschool');
    expect(saved, hasLength(1));
    expect(saved.single.source, KoreanHangulWrongSource.pronounce);
    expect(saved.single.audioText, '가');
    expect(note.forAge('grade2'), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.mathWrongPool), isNull);
  });
}

Future<KoreanHangulWrongNote> _note() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return KoreanHangulWrongNote(prefs);
}

Future<void> _show(WidgetTester tester, Size size, Widget home) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: home)));
  await tester.pump();
}

extension on KoreanHangulWrongItem {
  KoreanHangulWrongItem butAge(String ageId) {
    return KoreanHangulWrongItem(
      ageId: ageId,
      source: source,
      questionId: questionId,
      prompt: prompt,
      choices: choices,
      correctIndex: correctIndex,
      explanation: explanation,
      audioText: audioText,
    );
  }
}
