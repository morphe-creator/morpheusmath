import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';

import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_editor_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('7~8세는 짧은 인사와 고마움만 고른다', () {
    final questions = KoreanSituationSpeech.questionsFor(
      KoreanHangulLearningLevel.grade1,
    );
    expect(questions, hasLength(23));
    expect(questions.map((question) => question.id).toSet(), hasLength(23));
    final text = _joined(questions);
    expect(text.contains('선생님'), isFalse);
    expect(text.contains('연필'), isFalse);
    for (final question in questions) {
      _expectFour(question);
      expect(question.usesTwoByTwo, isTrue);
      expect(question.speakerLabel, endsWith('말해요.'));
    }
    expect(
      questions.firstWhere((question) => question.speaker == '동생').speakerLabel,
      '동생이 말해요.',
    );
    expect(
      questions.firstWhere((question) => question.speaker == '친구').speakerLabel,
      '친구가 말해요.',
    );
  });

  test('9세는 공손한 긴 답과 짧은 답을 함께 둔다', () {
    final questions = KoreanSituationSpeech.questionsFor(
      KoreanHangulLearningLevel.grade2,
    );
    expect(questions, hasLength(21));
    expect(questions.map((question) => question.id).toSet(), hasLength(21));
    expect(questions.where((question) => question.usesTwoByTwo), isNotEmpty);
    expect(questions.where((question) => !question.usesTwoByTwo), isNotEmpty);
    expect(_joined(questions).contains('선생님'), isTrue);
    expect(_joined(questions).contains('연필'), isTrue);
    expect(
      questions.firstWhere((question) => question.id == 'SPEECH-G2-01').answer,
      '선생님, 연필을 빌려도 돼요?',
    );
    final safety = questions.firstWhere(
      (question) => question.id == 'SPEECH-G2-09',
    );
    expect(safety.speaker, '모르는 사람');
    expect(safety.answer, contains('부모님께 먼저'));
    for (final question in questions) {
      _expectFour(question);
    }
    expect(
      KoreanSituationSpeech.questionsFor(KoreanHangulLearningLevel.preschool),
      isEmpty,
    );
  });

  test('9세 확장 문제도 20개 이상이고 보기가 올바르다', () {
    final advanced = KoreanSituationSpeech.advancedQuestionsFor(
      KoreanHangulLearningLevel.grade2,
    );
    expect(advanced.length, greaterThanOrEqualTo(20));
    expect(
      advanced.map((question) => question.id).toSet(),
      hasLength(advanced.length),
    );
    for (final question in advanced) {
      _expectFour(question);
    }
  });

  testWidgets('짧은 답은 2행 2열이고 질문 듣기가 그 말을 읽는다', (tester) async {
    final spoken = <String>[];
    const question = KoreanSituationSpeechQuestion(
      id: 'SPEECH-SHORT',
      speaker: '친구',
      line: '안녕!',
      choices: ['안녕!', '잘 자.', '배고파.', '몰라.'],
      answer: '안녕!',
      explanation: '안녕이라고 인사해.',
    );
    await _show(
      tester,
      const Size(800, 360),
      KoreanSituationSpeechScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: const [question],
        playSounds: false,
        speakText: (text) async => spoken.add(text),
      ),
    );
    expect(find.text('친구가 말해요.'), findsOneWidget);
    expect(find.text('뭐라고 말해야할까요?'), findsOneWidget);
    _expectTwoByTwo(tester);
    _expectOnScreen(
      tester,
      find.byKey(const Key('speech-speaker')),
      const Size(800, 360),
    );
    await tester.tap(find.byKey(const Key('speech-speaker')));
    await tester.pump();
    expect(spoken, ['안녕!']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('긴 답은 4행이고 360x640에서도 넘치지 않는다', (tester) async {
    const question = KoreanSituationSpeechQuestion(
      id: 'SPEECH-LONG',
      speaker: '선생님',
      line: '연필이 필요하니?',
      choices: ['선생님, 연필을 빌려도 돼요?', '연필 줘.', '연필 내놔.', '연필 있냐?'],
      answer: '선생님, 연필을 빌려도 돼요?',
      explanation: '빌려도 돼요라고 부탁해.',
    );
    const size = Size(360, 640);
    await _show(
      tester,
      size,
      const KoreanSituationSpeechScreen(
        level: KoreanHangulLearningLevel.grade2,
        questions: [question],
        playSounds: false,
        speakText: _silent,
      ),
    );
    _expectFourRows(tester);
    for (var index = 0; index < 4; index++) {
      _expectOnScreen(
        tester,
        find.byKey(ValueKey('speech-choice-$index')),
        size,
      );
    }
    _expectOnScreen(tester, find.byKey(const Key('speech-check')), size);
    expect(tester.takeException(), isNull);
  });

  testWidgets('틀린 답은 확인할 때 그 나이에 저장된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final note = KoreanHangulWrongNote(prefs);
    const question = KoreanSituationSpeechQuestion(
      id: 'SPEECH-G1-03',
      speaker: '친구',
      line: '가방 들어 줄게.',
      choices: ['고마워.', '싫어.', '몰라.', '잘 가.'],
      answer: '고마워.',
      explanation: '고마워라고 말해.',
    );
    await _show(
      tester,
      const Size(800, 640),
      const KoreanSituationSpeechScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: [question],
        wrongAgeId: 'grade1',
        playSounds: false,
        speakText: _silent,
      ),
    );
    await tester.tap(find.text('싫어.'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(note.forAge('grade1'), isEmpty);
    await tester.tap(find.byKey(const Key('speech-check')));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    final saved = note.forAge('grade1');
    expect(saved, hasLength(1));
    expect(saved.single.source, KoreanHangulWrongSource.speech);
    expect(saved.single.questionId, 'SPEECH-G1-03');
    expect(saved.single.audioText, '가방 들어 줄게.');
    expect(tester.takeException(), isNull);
  });

  testWidgets('상황에 맞는 말 개념에서 부모님 녹음을 연다', (tester) async {
    const size = Size(360, 640);
    await _show(tester, size, const KoreanHangulLearningScreen());
    await tester.tap(find.byKey(const Key('hangul-door-speech')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(
      find.byKey(const Key('hangul-extra-speech-concept')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('hangul-extra-speech-concept')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('인사하기'), findsOneWidget);
    _expectOnScreen(
      tester,
      find.byKey(const Key('speech-practice-open')),
      size,
    );
    await tester.tap(find.byKey(const Key('speech-practice-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KoreanSituationSpeechEditorScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('보호자 편집에서 문제 추가를 눌러도 오류 없이 저장된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: KoreanSituationSpeechEditorScreen(
            level: KoreanHangulLearningLevel.grade1,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('add-speech-question')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('speech-edit-dialog')), findsOneWidget);

    // 비어 있는 채로 저장하면 대화상자 안에 안내가 나온다.
    await tester.tap(find.byKey(const Key('speech-edit-save')));
    await tester.pump();
    expect(find.byKey(const Key('speech-edit-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('speech-field-speaker')), '친구');
    await tester.enterText(
      find.byKey(const Key('speech-field-line')),
      '같이 그림 그릴래?',
    );
    const choices = ['좋아.', '잘 자.', '배고파.', '몰라.'];
    for (var index = 0; index < choices.length; index++) {
      await tester.enterText(
        find.byKey(Key('speech-field-choice-$index')),
        choices[index],
      );
    }
    await tester.enterText(
      find.byKey(const Key('speech-field-explanation')),
      '같이 하자고 하면 좋아라고 답해.',
    );
    await tester.pump();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. 좋아.').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('speech-edit-save')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('문제를 추가했어요'), findsOneWidget);
    await tester.tap(find.byKey(const Key('speech-added-later')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('같이 그림 그릴래?'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('같이 그림 그릴래?'), findsOneWidget);
    expect(find.text('부모님 추가 문제'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('상황에 맞는 말 보기 글자는 어두운 테마에서도 진하다', (tester) async {
    const question = KoreanSituationSpeechQuestion(
      id: 'SPEECH-COLOR',
      speaker: '친구',
      line: '안녕!',
      choices: ['안녕!', '잘 자.', '배고파.', '몰라.'],
      answer: '안녕!',
      explanation: '안녕이라고 인사해.',
    );
    await _show(
      tester,
      const Size(800, 600),
      const KoreanSituationSpeechScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: [question],
        playSounds: false,
        speakText: _silent,
      ),
      theme: AppTheme.dark,
    );
    final title = tester.element(
      find.descendant(of: find.byType(AppBar), matching: find.text('상황에 맞는 말')),
    );
    expect(DefaultTextStyle.of(title).style.color, const Color(0xFF12345B));
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
      const Color(0xFFE8F4FC),
    );
    final choice = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('speech-choice-0')),
        matching: find.byType(Text),
      ),
    );
    expect(choice.style?.color, const Color(0xFF173D67));
  });

  testWidgets('상황에 맞는 말 상단에서 부모님 녹음 문제목록을 연다', (tester) async {
    const question = KoreanSituationSpeechQuestion(
      id: 'SPEECH-RECORDING-LINK',
      speaker: '친구',
      line: '안녕!',
      choices: ['안녕!', '잘 자.', '배고파.', '몰라.'],
      answer: '안녕!',
      explanation: '안녕이라고 인사해.',
    );
    await _show(
      tester,
      const Size(800, 600),
      const KoreanSituationSpeechScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: [question],
        playSounds: false,
        speakText: _silent,
      ),
    );
    expect(find.text('부모님 녹음'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('situation-speech-parent-recording')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KoreanSituationSpeechEditorScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

String _joined(List<KoreanSituationSpeechQuestion> questions) {
  return [
    for (final question in questions) ...[
      question.speaker,
      question.line,
      question.answer,
      question.explanation,
      ...question.choices,
    ],
  ].join('\n');
}

void _expectFour(KoreanSituationSpeechQuestion question) {
  expect(question.choices, hasLength(4));
  expect(question.choices.toSet(), hasLength(4));
  expect(question.choices, contains(question.answer));
  expect(question.choices.first, question.answer);
}

void _expectTwoByTwo(WidgetTester tester) {
  final topLeft = tester.getRect(find.byKey(const ValueKey('speech-choice-0')));
  final topRight = tester.getRect(
    find.byKey(const ValueKey('speech-choice-1')),
  );
  final bottomLeft = tester.getRect(
    find.byKey(const ValueKey('speech-choice-2')),
  );
  expect((topLeft.top - topRight.top).abs(), lessThan(2));
  expect((topLeft.left - bottomLeft.left).abs(), lessThan(2));
  expect(bottomLeft.top, greaterThan(topLeft.bottom - 1));
  expect(topRight.left, greaterThan(topLeft.right - 1));
}

void _expectFourRows(WidgetTester tester) {
  final rows = [
    for (var index = 0; index < 4; index++)
      tester.getRect(find.byKey(ValueKey('speech-choice-$index'))),
  ];
  for (var index = 1; index < rows.length; index++) {
    expect((rows[index].left - rows[0].left).abs(), lessThan(2));
    expect(rows[index].top, greaterThan(rows[index - 1].bottom - 1));
  }
}

void _expectOnScreen(WidgetTester tester, Finder finder, Size size) {
  final rect = tester.getRect(finder);
  expect(rect.width, greaterThan(0));
  expect(rect.left, greaterThanOrEqualTo(-0.5));
  expect(rect.top, greaterThanOrEqualTo(-0.5));
  expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
  expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
}

Future<void> _silent(String text) async {}

Future<void> _show(
  WidgetTester tester,
  Size size,
  Widget home, {
  ThemeData? theme,
}) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(theme: theme, home: home),
    ),
  );
  await tester.pump();
}
