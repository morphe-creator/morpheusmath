import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_pronunciation.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

const _gieok = KoreanHangulPracticeQuestion(
  id: 'PRON-NAME-ㄱ',
  type: KoreanHangulPracticeType.listening,
  prompt: '발음을 듣고 글자를 골라 봐.',
  audioText: '기역',
  choices: ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'],
  answer: 'ㄱ',
  explanation: '이름은 기역이야.',
);

void main() {
  test('5~6세는 기본 자모와 받침 없는 한 글자를 듣는다', () {
    final questions = KoreanHangulPronunciation.questionsFor(
      KoreanHangulLearningLevel.preschool,
    );
    expect(questions.map((question) => question.answer).toList(), [
      ...KoreanHangulPronunciation.consonants,
      ...KoreanHangulPronunciation.vowels,
      '가',
      '나',
      '모',
      '바',
      '다',
    ]);
    expect(
      questions
          .take(KoreanHangulPronunciation.consonants.length)
          .map((question) => question.audioText)
          .toList(),
      [
        '기역',
        '니은',
        '디귿',
        '리을',
        '미음',
        '비읍',
        '시옷',
        '이응',
        '지읒',
        '치읓',
        '키읔',
        '티읕',
        '피읖',
        '히읗',
      ],
    );
    expect(
      questions
          .where((question) => question.id == 'PRON-PRESCHOOL-ㄱ')
          .single
          .choices,
      ['ㄱ', 'ㅁ', 'ㅈ', 'ㅏ'],
    );
    expect(
      questions
          .where((question) => question.id == 'PRON-PRESCHOOL-ㅏ')
          .single
          .choices,
      ['ㅏ', 'ㅕ', 'ㅜ', 'ㄱ'],
    );
    expect(questions.map((question) => question.id), contains('LISTEN-001'));
    expect(questions.map((question) => question.id), contains('LISTEN-005'));
    for (final banned in ['밥', '집', '공', '밥이', '같이', '국수', 'ㄲ']) {
      expect(questions.any((question) => question.answer == banned), isFalse);
    }
    expect(KoreanHangulPronunciation.spokenLabel('ㄱ'), '기역');
    expect(KoreanHangulPronunciation.spokenLabel('ㄴ'), '니은');
    expect(KoreanHangulPronunciation.spokenLabel('ㄷ'), '디귿');
    _expectNamesNotSoundValues(questions);
    _expectPlainPronunciation(questions);
  });

  test('7~8세는 기본 자모와 이중 모음, 낱말 듣기를 담는다', () {
    expect(KoreanHangulPronunciation.consonantNames, {
      'ㄱ': '기역',
      'ㄴ': '니은',
      'ㄷ': '디귿',
      'ㄹ': '리을',
      'ㅁ': '미음',
      'ㅂ': '비읍',
      'ㅅ': '시옷',
      'ㅇ': '이응',
      'ㅈ': '지읒',
      'ㅊ': '치읓',
      'ㅋ': '키읔',
      'ㅌ': '티읕',
      'ㅍ': '피읖',
      'ㅎ': '히읗',
    });
    expect(KoreanHangulPronunciation.vowelNames, {
      'ㅏ': '아',
      'ㅑ': '야',
      'ㅓ': '어',
      'ㅕ': '여',
      'ㅗ': '오',
      'ㅛ': '요',
      'ㅜ': '우',
      'ㅠ': '유',
      'ㅡ': '으',
      'ㅣ': '이',
    });
    final questions = KoreanHangulPronunciation.questionsFor(
      KoreanHangulLearningLevel.grade1,
    );
    expect(
      questions
          .where((question) => question.id.startsWith('PRON-NAME-'))
          .length,
      14,
    );
    expect(
      questions.where((question) => question.id.startsWith('PRON-SOUND-')),
      isEmpty,
    );
    expect(
      questions
          .where((question) => question.id.startsWith('PRON-VOWEL-'))
          .length,
      10,
    );
    expect(
      questions
          .where((question) => question.id.startsWith('PRON-DIPH-'))
          .length,
      KoreanHangulPronunciation.compoundVowels.length,
    );
    expect(
      questions
          .firstWhere((question) => question.id == 'PRON-NAME-ㄱ')
          .audioText,
      '기역',
    );
    expect(
      questions.firstWhere((question) => question.id == 'PRON-NAME-ㄱ').choices,
      ['ㄱ', 'ㄹ', 'ㅅ', 'ㅊ'],
    );
    expect(
      questions
          .firstWhere((question) => question.id == 'PRON-DIPH-ㅐ')
          .audioText,
      '애',
    );
    expect(KoreanHangulPronunciation.spokenLabel('ㅐ'), '애');
    expect(KoreanHangulPronunciation.spokenLabel('ㅢ'), '의');
    expect(questions.map((question) => question.answer), contains('간'));
    expect(questions.map((question) => question.answer), contains('나비'));
    expect(questions.any((question) => question.id == 'PRON-SOUND-ㅇ'), isFalse);
    expect(KoreanHangulPronunciation.spokenLabel('ㅇ'), '이응');
    expect(KoreanHangulPronunciation.consonantSounds['ㅇ'], '응');
    for (final banned in ['밥이', '같이', '국수', '공', 'ㄲ', '꽃']) {
      expect(
        questions.any((question) => question.answer == banned),
        isFalse,
        reason: banned,
      );
    }
    _expectNamesNotSoundValues(questions);
    _expectPlainPronunciation(questions);
  });

  test('9세는 받침 낱말, 쌍자음, 소리와 다른 적기를 고른다', () {
    final questions = KoreanHangulPronunciation.questionsFor(
      KoreanHangulLearningLevel.grade2,
    );
    expect(questions.map((question) => question.id), contains('LISTEN-006'));
    expect(questions.map((question) => question.id), contains('LISTEN-008'));
    expect(questions.map((question) => question.id), contains('PRON-SYL-각'));
    expect(questions.map((question) => question.id), contains('PRON-TENSE-ㄲ'));
    expect(questions.map((question) => question.id), contains('PRON-SYL-꼬'));
    expect(questions.map((question) => question.id), contains('PRON-SPELL-밥이'));
    expect(questions.map((question) => question.id), contains('PRON-SPELL-꽃이'));
    expect(questions.map((question) => question.id), contains('PRON-SPELL-닭'));
    expect(KoreanHangulPronunciation.spokenLabel('ㄲ'), '쌍기역');
    expect(
      questions
          .firstWhere((question) => question.id == 'PRON-TENSE-ㄲ')
          .audioText,
      '쌍기역',
    );
    expect(
      questions.firstWhere((question) => question.answer == '밥이').audioText,
      '바비',
    );
    expect(
      questions.firstWhere((question) => question.answer == '같이').audioText,
      '가치',
    );
    expect(
      questions.firstWhere((question) => question.answer == '국수').audioText,
      '국쑤',
    );
    _expectNamesNotSoundValues(questions);
    _expectPlainPronunciation(questions);
  });

  test('한 판은 종류를 섞어 12문제를 뽑고 다시 하면 다른 글자도 나온다', () {
    expect(KoreanHangulPronunciation.roundSize, 12);
    for (final level in KoreanHangulLearningLevel.values) {
      final rounds = [
        for (final seed in [1, 2, 3, 4, 5])
          KoreanHangulPronunciation.drawRound(level, Random(seed)),
      ];
      for (final round in rounds) {
        expect(round, hasLength(KoreanHangulPronunciation.roundSize));
        expect(round.map((question) => question.id).toSet(), hasLength(12));
        expect(round.map((question) => question.answer).toSet(), hasLength(12));
      }
      final union = <String>{
        for (final round in rounds)
          for (final question in round) question.answer,
      };
      expect(union.length, greaterThan(KoreanHangulPronunciation.roundSize));
    }

    final preschool = KoreanHangulPronunciation.drawRound(
      KoreanHangulLearningLevel.preschool,
      Random(7),
    );
    expect(
      preschool.any(
        (question) =>
            KoreanHangulPronunciation.consonants.contains(question.answer),
      ),
      isTrue,
    );
    expect(
      preschool.any(
        (question) =>
            KoreanHangulPronunciation.vowels.contains(question.answer),
      ),
      isTrue,
    );
    expect(
      preschool.any((question) => question.id.startsWith('LISTEN-')),
      isTrue,
    );
    expect(preschool.any((question) => question.answer == '밥'), isFalse);

    final grade1 = KoreanHangulPronunciation.drawRound(
      KoreanHangulLearningLevel.grade1,
      Random(7),
    );
    expect(
      grade1.any((question) => question.id.startsWith('PRON-NAME-')),
      isTrue,
    );
    expect(
      grade1.any((question) => question.id.startsWith('PRON-VOWEL-')),
      isTrue,
    );
    expect(
      grade1.any((question) => question.id.startsWith('PRON-DIPH-')),
      isTrue,
    );
    expect(
      grade1.any(
        (question) =>
            question.id.startsWith('LISTEN-') ||
            question.id.startsWith('PRON-SYL-'),
      ),
      isTrue,
    );

    final grade2 = KoreanHangulPronunciation.drawRound(
      KoreanHangulLearningLevel.grade2,
      Random(7),
    );
    expect(
      grade2.any((question) => question.id.startsWith('PRON-SPELL-')),
      isTrue,
    );
    expect(
      grade2.any(
        (question) => const {
          'ㄲ',
          'ㄸ',
          'ㅃ',
          'ㅆ',
          'ㅉ',
          '꼬',
          '따',
          '뿌',
          '쏘',
          '짜',
        }.contains(question.answer),
      ),
      isTrue,
    );
    expect(
      grade2.any(
        (question) => const {
          '밥',
          '집',
          '공',
          '간',
          '문',
          '산',
          '손',
          '발',
          '눈',
          '별',
          '곰',
          '달',
          '밤',
          '물',
          '불',
          '각',
        }.contains(question.answer),
      ),
      isTrue,
    );
  });

  testWidgets('첫 터치는 발음을 읽고 같은 보기를 한 번 더 누르면 확정된다', (tester) async {
    final spoken = <String>[];
    await _showPronounce(
      tester,
      KoreanHangulPronunciationScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: const [_gieok],
        playSounds: false,
        choicePreview: true,
        speakText: (text) async => spoken.add(text),
      ),
    );
    await tester.tap(find.byKey(const Key('pronounce-speaker')));
    await tester.pump();
    expect(spoken, ['기역']);

    await tester.tap(find.text('ㄴ'));
    await tester.pump();
    expect(spoken, ['기역', '니은']);
    expect(find.textContaining('정답이면 한 번 더 눌러 줘요.'), findsOneWidget);
    expect(_nextEnabled(tester), isFalse);

    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, ['기역', '니은', '기역']);
    expect(_nextEnabled(tester), isFalse);

    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, ['기역', '니은', '기역']);
    expect(_nextEnabled(tester), isTrue);
    expect(find.text('이름은 기역이야.'), findsOneWidget);
  });

  testWidgets('보기 듣기를 끄면 첫 터치에서 발음이 나오지 않는다', (tester) async {
    final spoken = <String>[];
    await _showPronounce(
      tester,
      KoreanHangulPronunciationScreen(
        level: KoreanHangulLearningLevel.grade1,
        questions: const [_gieok],
        playSounds: false,
        choicePreview: false,
        speakText: (text) async => spoken.add(text),
      ),
    );
    await tester.tap(find.byKey(const Key('pronounce-speaker')));
    await tester.pump();
    expect(spoken, ['기역']);

    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, ['기역']);
    expect(_nextEnabled(tester), isFalse);

    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, ['기역']);
    expect(_nextEnabled(tester), isTrue);
  });

  testWidgets('발음 연습 설정에서 보기 듣기를 끄면 첫 터치가 조용하다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final spoken = <String>[];
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(800, 640);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: KoreanHangulPronunciationScreen(
            level: KoreanHangulLearningLevel.grade1,
            questions: const [_gieok],
            playSounds: false,
            speakText: (text) async => spoken.add(text),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('pronounce-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('배경음'), findsOneWidget);
    expect(find.text('보기 듣기'), findsOneWidget);
    expect(find.text('첫 터치에 보기 소리를 들려요'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pronounce-preview-switch')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(prefs.getBool(StorageKeys.hangulChoicePreview), isFalse);
    expect(find.text('첫 터치에 보기 소리가 없어요'), findsOneWidget);

    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, isEmpty);
    expect(_nextEnabled(tester), isFalse);
    await tester.tap(find.text('ㄱ'));
    await tester.pump();
    expect(spoken, isEmpty);
    expect(_nextEnabled(tester), isTrue);
  });
}

Future<void> _showPronounce(WidgetTester tester, Widget home) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = const Size(800, 640);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: home)));
  await tester.pump();
}

bool _nextEnabled(WidgetTester tester) {
  return tester
          .widget<FilledButton>(find.byKey(const Key('pronounce-next')))
          .onPressed !=
      null;
}

void _expectNamesNotSoundValues(List<KoreanHangulPracticeQuestion> questions) {
  for (final sound in KoreanHangulPronunciation.consonantSounds.values) {
    expect(
      questions.any((question) => question.audioText == sound),
      isFalse,
      reason: sound,
    );
  }
}

void _expectPlainPronunciation(List<KoreanHangulPracticeQuestion> questions) {
  final text = [
    for (final question in questions) ...[
      question.prompt,
      question.audioText ?? '',
      question.explanation,
      ...question.choices,
    ],
  ].join('\n');
  expect(text.contains('주격조사'), isFalse);
  expect(text.contains('마침표'), isFalse);
  expect(text.contains('물음표'), isFalse);
  expect(text.contains('느낌표'), isFalse);
  expect(text.contains('쉼표'), isFalse);
  expect(text.contains('띄어'), isFalse);
  expect(text.contains('은/는'), isFalse);
  expect(text.contains('이/가'), isFalse);
  for (final question in questions) {
    expect(question.choices, hasLength(4));
    expect(question.choices.toSet(), hasLength(4));
    expect(question.choices, contains(question.answer));
  }
}
