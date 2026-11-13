import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/korean/data/cheonjiin_composer.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_review_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('천지인 키는 낱말과 받침을 만든다', () {
    expect(_type([CheonjiinKey.g, CheonjiinKey.g], cycles: {1}), 'ㅋ');
    expect(
      _type([
        CheonjiinKey.g,
        CheonjiinKey.i,
        CheonjiinKey.dot,
        CheonjiinKey.g,
        CheonjiinKey.dot,
        CheonjiinKey.i,
        CheonjiinKey.i,
      ]),
      '가게',
    );
    expect(
      _type(
        [
          CheonjiinKey.n,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.n,
          CheonjiinKey.n,
          CheonjiinKey.i,
          CheonjiinKey.dot,
        ],
        cycles: {4},
      ),
      '나라',
    );
    expect(
      _type(
        [
          CheonjiinKey.g,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.g,
          CheonjiinKey.dot,
          CheonjiinKey.i,
          CheonjiinKey.n,
          CheonjiinKey.m,
          CheonjiinKey.eu,
          CheonjiinKey.dot,
          CheonjiinKey.n,
          CheonjiinKey.n,
        ],
        cycles: {11},
      ),
      '가건물',
    );
    expect(
      _type(
        [
          CheonjiinKey.d,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.n,
          CheonjiinKey.n,
          CheonjiinKey.g,
        ],
        cycles: {4},
      ),
      '닭',
    );
    expect(
      _type([
        CheonjiinKey.g,
        CheonjiinKey.i,
        CheonjiinKey.dot,
        CheonjiinKey.b,
        CheonjiinKey.s,
      ]),
      '값',
    );
    expect(
      _type(
        [
          CheonjiinKey.s,
          CheonjiinKey.s,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.g,
          CheonjiinKey.g,
          CheonjiinKey.dot,
          CheonjiinKey.dot,
          CheonjiinKey.eu,
        ],
        cycles: {1},
      ),
      '학교',
    );
    expect(
      _type(
        [
          CheonjiinKey.n,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.m,
          CheonjiinKey.eu,
          CheonjiinKey.dot,
          CheonjiinKey.ieung,
          CheonjiinKey.eu,
          CheonjiinKey.dot,
          CheonjiinKey.i,
          CheonjiinKey.g,
          CheonjiinKey.g,
          CheonjiinKey.i,
        ],
        cycles: {11},
      ),
      '나무위키',
    );
    expect(
      _type(
        [
          CheonjiinKey.d,
          CheonjiinKey.d,
          CheonjiinKey.d,
          CheonjiinKey.i,
          CheonjiinKey.dot,
          CheonjiinKey.d,
          CheonjiinKey.d,
          CheonjiinKey.d,
          CheonjiinKey.eu,
          CheonjiinKey.s,
        ],
        cycles: {1, 2, 6, 7},
      ),
      '따뜻',
    );

    final composer = CheonjiinComposer();
    for (final key in [
      CheonjiinKey.g,
      CheonjiinKey.i,
      CheonjiinKey.dot,
      CheonjiinKey.g,
      CheonjiinKey.i,
      CheonjiinKey.dot,
      CheonjiinKey.i,
    ]) {
      composer.tap(key);
    }
    composer.backspace();
    expect(composer.text, '가가');
    expect(koreanVocabAnswersMatch('가 게', '가게'), isTrue);
    expect(
      normalizeInkRecognition('가 게!', mode: InkRecognitionMode.korean),
      '가게',
    );
  });

  test('객관식 보기는 같은 학년의 다른 낱말만 고른다', () {
    final answer = _entry('가건물', '임시로 지은 건물.', '명사');
    final pool = [
      answer,
      _entry('가게', '물건을 파는 집.', '명사'),
      _entry('가격', '물건의 값.', '명사'),
      _entry('가구', '집 안에서 쓰는 기구.', '명사'),
      _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
      _entry('건물', '사람이 머무는 곳.', '명사'),
      _entry('가옥', '임시로 지은 건물.', '명사'),
      _entry('가림', '임시로 지은', '명사'),
      _entry(
        '함수',
        '두 집합의 원소를 짝짓는 관계.',
        '명사',
        band: KoreanVocabularyTrainingBand.high1,
      ),
    ];
    final choices = meaningToWordChoices(
      answer: answer,
      distractorPool: pool,
      random: Random(1),
    );
    expect(choices, isNotNull);
    expect(choices, hasLength(4));
    expect(choices!.toSet(), hasLength(4));
    expect(choices, contains('가건물'));
    const allowed = {'가게', '가격', '가구', '가로'};
    expect(
      choices.where((word) => word != '가건물').toSet().difference(allowed),
      isEmpty,
    );

    final thin = meaningToWordChoices(
      answer: answer,
      distractorPool: [
        answer,
        _entry(
          '함수',
          '두 집합의 원소를 짝짓는 관계.',
          '명사',
          band: KoreanVocabularyTrainingBand.high1,
        ),
        _entry(
          '미분',
          '순간적인 변화의 비율.',
          '명사',
          band: KoreanVocabularyTrainingBand.high1,
        ),
        _entry(
          '적분',
          '잘게 나눈 양을 다시 모은 값.',
          '명사',
          band: KoreanVocabularyTrainingBand.high1,
        ),
      ],
      random: Random(1),
    );
    expect(thin, isNull);

    final many = [
      for (var index = 0; index < 12; index++)
        _entry('낱말$index', '서로 다른 뜻 $index.', '명사'),
    ];
    expect(sampleReviewEntries(many, Random(2)), hasLength(10));
  });

  test('활용형만 다른 뜻은 객관식 보기에서 중복으로 고르지 않는다', () {
    final answer = _entry('가결하다', '회의에서, 제출된 의안을 합당하다고 결정하다.', '동사');
    final choices = koreanVocabularyMeaningChoices(
      answer: answer,
      entries: [
        _entry('가결', '회의에서, 제출된 의안을 합당하다고 결정함.', '명사'),
        _entry('가결되다', '회의에서, 제출된 의안이 합당하다고 결정되다.', '동사'),
        answer,
        _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
        _entry('가구', '집 안에서 쓰는 기구.', '명사'),
        _entry('가격', '물건의 값.', '명사'),
        _entry('가게', '물건을 파는 집.', '명사'),
      ],
      random: Random(4),
    );
    final nounMeaning = _entry(
      '가결',
      '회의에서, 제출된 의안을 합당하다고 결정함.',
      '명사',
    ).shortMeaning;
    final passiveMeaning = _entry(
      '가결되다',
      '회의에서, 제출된 의안이 합당하다고 결정되다.',
      '동사',
    ).shortMeaning;

    expect(
      koreanVocabularyMeaningsAreTooSimilar(
        '회의에서, 제출된 의안을 합당하다고 결정하다.',
        '회의에서, 제출된 의안이 합당하다고 결정되다.',
      ),
      isTrue,
    );
    expect(choices, contains(answer.shortMeaning));
    expect(choices, isNot(contains(nounMeaning)));
    expect(choices, isNot(contains(passiveMeaning)));
    expect(choices.toSet(), hasLength(4));
  });

  test('짧은 줄기와 없다 없이 되다 하다는 객관식 보기에서 겹치지 않는다', () {
    expect(
      koreanVocabularyMeaningsAreTooSimilar('간절히 바라며 구함.', '간절히 바라며 구하다.'),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('끝이나 한량이 없다.', '끝이나 한량이 없이.'),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar(
        '햇볕이나 불, 연기 따위를 오래 쬐어 검게 되다.',
        '햇볕이나 불, 연기 따위를 오래 쬐어 검게 하다.',
      ),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('산성으로 변함.', '산성으로 변하다.'),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar(
        '몸과 마음을 바쳐 있는 힘을 다하는 것.',
        '몸과 마음을 바쳐 있는 힘을 다하다.',
      ),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('칠한 데에 겹쳐 칠하는 칠.', '칠한 데에 겹쳐 칠하다.'),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar(
        '육안이나 기계로 자연 현상이 관찰되어 측정되다.',
        '육안이나 기계로 자연 현상을 관찰하여 측정하다.',
      ),
      isTrue,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('사과를 포함.', '사과를 포장함.'),
      isFalse,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('결함을 지적함.', '모함을 지적함.'),
      isFalse,
    );
    expect(
      koreanVocabularyMeaningsAreTooSimilar('회의의 힘이.', '회의의 힘을.'),
      isFalse,
    );

    final answer = _entry('갈구하다', '간절히 바라며 구하다.', '동사');
    final noun = _entry('갈구', '간절히 바라며 구함.', '명사');
    final choices = koreanVocabularyMeaningChoices(
      answer: answer,
      entries: [
        noun,
        answer,
        _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
        _entry('가구', '집 안에서 쓰는 기구.', '명사'),
        _entry('가격', '물건의 값.', '명사'),
        _entry('가게', '물건을 파는 집.', '명사'),
      ],
      random: Random(4),
    );
    expect(choices, contains(answer.shortMeaning));
    expect(choices, isNot(contains(noun.shortMeaning)));
    expect(choices.toSet(), hasLength(4));
  });

  test('같은 일의 표제어와 품사 표지는 객관식에서 걷어 낸다', () {
    expect(koreanVocabularyWordsAreTooClose('보완되다', '보완하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('수출되다', '수출하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('시해하다', '시해되다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('내몰다', '내몰리다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('부스러뜨리다', '부스러지다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('곤두서다', '곤두세우다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('빠듯이', '빠듯하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('뜨듯이', '뜨뜻하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('끄덕끄덕', '끄떡끄떡'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('가득히', '가뜩하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('풀빛', '풀색'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('창제', '창조'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('방임', '방치'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('나지막하다', '나직하다'), isTrue);
    expect(koreanVocabularyWordsAreTooClose('남동쪽', '남서'), isFalse);
    expect(koreanVocabularyWordsAreTooClose('들새', '들소'), isFalse);
    expect(koreanVocabularyWordsAreTooClose('버들가지', '버들잎'), isFalse);
    expect(koreanVocabularyWordsAreTooClose('고산', '고온'), isFalse);
    expect(koreanVocabularyWordsAreTooClose('포함', '포장'), isFalse);

    final answer = _entry('보완하다', '모자라거나 부족한 것을 보충하여 완전하게 하다.', '동사');
    final passive = _entry('보완되다', '모자라거나 부족한 것이 보충되어 완전하게 되다.', '동사');
    final choices = koreanVocabularyMeaningChoices(
      answer: answer,
      entries: [
        passive,
        answer,
        _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
        _entry('가구', '집 안에서 쓰는 기구.', '명사'),
        _entry('가격', '물건의 값.', '명사'),
      ],
      fallbackEntries: [
        _entry('가게', '물건을 파는 집.', '명사'),
        _entry('가방', '물건을 넣어 드는 짐.', '명사'),
      ],
      random: Random(4),
    );
    expect(choices, contains(answer.shortMeaning));
    expect(choices, isNot(contains(passive.shortMeaning)));
    expect(choices.toSet(), hasLength(4));

    final alone = _entry('니코틴', '담배에 들어 있는 알칼로이드의 하나.', '명사');
    final filled = koreanVocabularyMeaningChoices(
      answer: alone,
      entries: [alone],
      fallbackEntries: [
        _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
        _entry('가구', '집 안에서 쓰는 기구.', '명사'),
        _entry('가격', '물건의 값.', '명사'),
      ],
      random: Random(1),
    );
    expect(filled.toSet(), hasLength(4));
    expect(
      _entry('순종적', '[Ⅰ]「명사」운명이나 남의 말 따위에 순순히 따르는 것.', '명사').shortMeaning,
      '운명이나 남의 말 따위에 순순히 따르는 것',
    );
  });

  test('주관식 힌트는 음절마다 초성을 그대로 보여 준다', () {
    expect(koreanVocabChoseong('가게'), 'ㄱ ㄱ');
    expect(koreanVocabChoseong('깜짝'), 'ㄲ ㅉ');
    expect(koreanVocabChoseong('따뜻'), 'ㄸ ㄸ');
    expect(koreanVocabChoseong('학교'), 'ㅎ ㄱ');
    expect(koreanVocabChoseong('가 게'), 'ㄱ ㄱ');
    expect(koreanVocabChoseong('가!'), 'ㄱ !');
  });

  test('익힌 낱말과 오답노트는 키를 나누어 저장한다', () async {
    SharedPreferences.setMockInitialValues({});
    await KoreanVocabularyStudyRecord.markSeen('seen-1');
    final note = (await KoreanVocabularyStudyRecord.open())!;
    expect(note.learnedIds(), ['seen-1']);
    expect(note.wrongIds(), isEmpty);

    await note.addWrong('wrong-1');
    expect(note.learnedIds(), ['seen-1', 'wrong-1']);
    expect(note.wrongItems().single.streak, 0);
    await note.addCorrect('wrong-1');
    await note.addWrong('wrong-1');
    expect(note.wrongItems().single.streak, 0);
    await note.addCorrect('wrong-1');
    await note.addCorrect('wrong-1');
    expect(await note.addCorrect('wrong-1'), isTrue);
    expect(note.wrongIds(), isEmpty);
    expect(note.learnedIds(), contains('wrong-1'));
  });

  testWidgets('개념학습을 열면 그 낱말이 복습 목록에 남는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final entries = _studyEntries();
    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: entries,
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.koreanVocabLearned), contains('가게'));
  });

  testWidgets('종합 복습훈련은 익힌 낱말의 뜻을 왼쪽에 두고 보기를 고른다', (tester) async {
    final entries = _studyEntries();
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabLearned: jsonEncode([
        for (final entry in entries)
          if (entry.band == KoreanVocabularyTrainingBand.elementary5to6)
            entry.id,
      ]),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: entries,
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('korean-vocab-review')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-review-pick-choice')),
    );
    await tester.pump();

    final meaning = tester
        .widget<Text>(find.byKey(const ValueKey('korean-vocab-review-meaning')))
        .data!;
    final word = entries
        .firstWhere((entry) => entry.shortMeaning == meaning)
        .word;
    expect(
      find.byKey(ValueKey('korean-vocab-review-word-$word')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-review-word-함수')),
      findsNothing,
    );

    await tester.tap(find.byKey(ValueKey('korean-vocab-review-word-$word')));
    await tester.pump();
    expect(find.text('맞았어.'), findsOneWidget);
    expect(find.text('객관식'), findsNothing);
    expect(find.text('주관식'), findsNothing);
    expect(find.text('천지인'), findsNothing);
    expect(find.text('필기'), findsNothing);
  });

  testWidgets('주관식은 초성을 보여주고 필기로 입력한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabLearned: jsonEncode(['id-가게']),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KoreanVocabularyReviewScreen(
          entries: _studyEntries(),
          wrongOnly: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.byKey(const ValueKey('korean-vocab-review-pick-written')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-review-meaning')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-review-pick-written')),
    );
    await tester.pump();

    expect(find.text('초성'), findsOneWidget);
    expect(find.text('ㄱ ㄱ'), findsOneWidget);
    expect(find.byType(HandwritingAnswerSurface), findsOneWidget);
    expect(find.text('물건을 파는 집'), findsOneWidget);
    expect(find.text('객관식'), findsNothing);
    expect(find.text('주관식'), findsNothing);
    expect(find.text('천지인'), findsNothing);
    expect(find.text('필기'), findsNothing);
    expect(
      find.byKey(const ValueKey('korean-vocab-cheonjiin-g')),
      findsNothing,
    );

    void expectChoseongLeftOfInk() {
      final choseong = tester.getRect(
        find.byKey(const ValueKey('korean-vocab-review-choseong')),
      );
      final ink = tester.getRect(find.byType(HandwritingAnswerSurface));
      final meaning = tester.getRect(
        find.byKey(const ValueKey('korean-vocab-review-meaning')),
      );
      expect(ink.left, greaterThan(choseong.right - 1));
      expect(ink.left, greaterThan(meaning.right - 1));
      expect(ink.top, lessThan(choseong.bottom));
      expect(choseong.top, lessThan(ink.bottom));
    }

    expectChoseongLeftOfInk();

    tester.view.physicalSize = const Size(400, 800);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expectChoseongLeftOfInk();
  });

  testWidgets('다시 풀기는 객관식과 주관식을 다시 고르게 한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabLearned: jsonEncode(['id-가게']),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyReviewScreen(
          entries: _studyEntries(),
          wrongOnly: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-review-pick-choice')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('korean-vocab-review-word-가게')));
    await tester.pump();
    await tester.tap(find.text('결과 보기'));
    await tester.pump();
    await tester.tap(find.text('다시 풀기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.byKey(const ValueKey('korean-vocab-review-pick-choice')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-review-pick-written')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-review-meaning')),
      findsNothing,
    );
  });

  testWidgets('오답노트가 비어 있으면 안내하고 틀린 낱말만 다시 낸다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _studyEntries(),
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('korean-vocab-wrong-note')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('틀린 낱말이 없어'), findsOneWidget);
  });

  testWidgets('오답노트는 틀린 낱말의 뜻을 다시 낸다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'id-가격', 'streak': 0},
      ]),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyReviewScreen(
          entries: _studyEntries(),
          wrongOnly: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('세 번 연속'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-vocab-wrong-list')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('korean-vocab-wrong-list')));
    await tester.pump();
    expect(find.text('오답 단어 목록'), findsOneWidget);
    expect(find.text('가격'), findsOneWidget);
    await tester.tap(find.text('닫기'));
    await tester.pump();
    expect(find.text('물건의 값'), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-review-pick-choice')),
    );
    await tester.pump();
    expect(find.text('물건의 값'), findsOneWidget);
    expect(find.textContaining('세 번 연속'), findsOneWidget);
    expect(find.text('객관식'), findsNothing);
    expect(find.text('천지인'), findsNothing);
  });
}

String _type(List<CheonjiinKey> keys, {Set<int> cycles = const {}}) {
  final composer = CheonjiinComposer();
  for (var index = 0; index < keys.length; index++) {
    composer.tap(keys[index], cycle: cycles.contains(index));
  }
  return composer.text;
}

KoreanVocabularyTrainingEntry _entry(
  String word,
  String meaning,
  String partOfSpeech, {
  KoreanVocabularyTrainingBand band =
      KoreanVocabularyTrainingBand.elementary5to6,
}) {
  return KoreanVocabularyTrainingEntry(
    id: 'id-$word',
    band: band,
    word: word,
    meaning: meaning,
    partOfSpeech: partOfSpeech,
    source: '시험',
    example: '$word는 시험 예문이다.',
  );
}

List<KoreanVocabularyTrainingEntry> _studyEntries() {
  return [
    _entry('가게', '물건을 파는 집.', '명사'),
    _entry('가격', '물건의 값.', '명사'),
    _entry('가구', '집 안에서 쓰는 기구.', '명사'),
    _entry('가로', '왼쪽에서 오른쪽으로 가는 방향.', '명사'),
    _entry('가방', '물건을 넣어 드는 짐.', '명사'),
    _entry('가슴', '배와 목 사이의 앞부분.', '명사'),
    _entry(
      '함수',
      '두 집합의 원소를 짝짓는 관계.',
      '명사',
      band: KoreanVocabularyTrainingBand.high1,
    ),
  ];
}
