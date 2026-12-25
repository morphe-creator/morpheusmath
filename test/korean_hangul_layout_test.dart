import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_concept_levels.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_practice_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_word_choice_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';
import 'package:morpheusmath/features/main/presentation/children_learning_annex_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const phone = Size(360, 640);
  const landscape = Size(800, 360);
  const desktop = Size(1280, 800);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('한글 교실 홈', () {
    for (final size in [phone, landscape, desktop]) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}은 활동 판부터 보여 준다', (
        tester,
      ) async {
        await _show(tester, size, const KoreanHangulLearningScreen());
        expect(find.textContaining('1·2학년 한글 길'), findsWidgets);
        expect(find.textContaining('소리 듣기 · 0/6'), findsOneWidget);
        expect(find.byKey(const Key('hangul-door-concept')), findsNothing);
        expect(find.textContaining('개념'), findsNothing);
        for (final key in [..._levelDoors, 'hangul-door-wrong']) {
          await _revealDoor(tester, key);
          expect(find.byKey(Key(key)), findsOneWidget);
        }
        await _revealDoor(tester, 'hangul-door-word');
        expect(find.textContaining('낱말찾기 · 0/4'), findsOneWidget);
        expect(find.text('1단계 · 소리와 모양'), findsNothing);
        expect(find.byKey(const Key('hangul-age-preschool')), findsNothing);
        expect(find.byTooltip('설정'), findsOneWidget);
        _expectNoUpperGradeTopics(tester);
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in [landscape, desktop]) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()}에서는 길을 따라 내려가며 모든 활동 문을 볼 수 있다',
        (tester) async {
          await _show(tester, size, const KoreanHangulLearningScreen());
          for (final key in [
            ..._levelDoors,
            'hangul-door-wrong',
            'hangul-door-vocab-stats',
          ]) {
            await _revealDoor(tester, key);
            _expectOnScreen(tester, find.byKey(Key(key)), size);
          }
          expect(find.textContaining('다음에 하면 좋아요'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final size in [landscape, desktop]) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()} 1·2학년 어휘는 14단계이고 처음 두 단계가 열려 있다',
        (tester) async {
          await _show(tester, size, const KoreanHangulLearningScreen());
          await _openLevels(tester, 'annex_vocab');
          final grid = find.byKey(const Key('hangul-level-grid-annex_vocab'));
          expect(grid, findsOneWidget);
          expect(find.byKey(const Key('hangul-level-annex_vocab-1')), findsOneWidget);
          expect(find.byKey(const Key('hangul-extra-annex-vocab-album')), findsOneWidget);
          expect(find.text('도전'), findsNWidgets(2));
          expect(find.text('통과'), findsNothing);
          expect(find.textContaining('공공누리 제1유형'), findsOneWidget);
          final last = find.byKey(const Key('hangul-level-annex_vocab-14'));
          if (last.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              last,
              80,
              scrollable: find.descendant(
                of: grid,
                matching: find.byType(Scrollable),
              ),
            );
          }
          expect(last, findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    const counts = {
      'pronounce': 6,
      'dictation': 17,
      'word': 4,
      'speech': 3,
      'sentence_dictation': 12,
    };
    for (final size in [phone, landscape, desktop]) {
      for (final entry in counts.entries) {
        testWidgets(
          '${size.width.toInt()}x${size.height.toInt()} ${entry.key}에는 ${entry.value}단계가 있고 1단계만 열려 있다',
          (tester) async {
            await _show(tester, size, const KoreanHangulLearningScreen());
            await _openLevels(tester, entry.key);
            final grid = find.byKey(Key('hangul-level-grid-${entry.key}'));
            expect(grid, findsOneWidget);
            expect(find.text('도전'), findsOneWidget);
            expect(find.text('통과'), findsNothing);
            if (size.width >= 760) {
              _expectOnScreen(
                tester,
                find.byKey(Key('hangul-level-${entry.key}-1')),
                size,
              );
            }
            for (var level = 1; level <= entry.value; level++) {
              final card = find.byKey(Key('hangul-level-${entry.key}-$level'));
              if (card.evaluate().isEmpty) {
                await tester.scrollUntilVisible(
                  card,
                  80,
                  scrollable: find.descendant(
                    of: grid,
                    matching: find.byType(Scrollable),
                  ),
                );
              }
              expect(card, findsOneWidget);
            }
            expect(
              find.byKey(Key('hangul-level-${entry.key}-${entry.value + 1}')),
              findsNothing,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    for (final size in [phone, landscape, desktop]) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()} 활동 묶음마다 작은 추천 나이가 넘치지 않게 붙고 도구에는 없다',
        (tester) async {
          await _show(tester, size, const KoreanHangulLearningScreen());
          const hints = {
            1: '추천 6~7세',
            2: '추천 6~7세',
            3: '추천 1학년부터',
            4: '추천 1~2학년',
            5: '추천 2학년 무렵',
          };
          for (final entry in hints.entries) {
            final tag = find.byKey(Key('hangul-age-hint-${entry.key}'));
            await _revealDoor(tester, 'hangul-age-hint-${entry.key}');
            expect(
              find.descendant(of: tag, matching: find.text(entry.value)),
              findsOneWidget,
            );
            _expectOnScreen(tester, tag, size);
          }
          await _revealDoor(tester, 'hangul-door-vocab-stats');
          expect(find.byKey(const Key('hangul-age-hint-6')), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('추천 나이는 정해 둔 다섯 묶음에만 있다', (tester) async {
      expect(hangulPathAgeHints, {
        '소리 듣기': '6~7세',
        '글자 놀이': '6~7세',
        '받아쓰기 낱말': '1학년부터',
        '낱말 익히기': '1~2학년',
        '문장': '2학년 무렵',
      });
    });

    testWidgets('문장 받아쓰기 목록은 한 단계 10문제라고 안내한다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'sentence_dictation');
      expect(find.text('한 단계 10문제예요.'), findsWidgets);
      expect(find.textContaining('50문제'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('잠긴 단계를 누르면 앞 단계를 먼저 하라고 알려 준다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'word');
      await tester.tap(find.byKey(const Key('hangul-level-word-2')));
      await tester.pump();
      expect(find.text('1단계를 먼저 80% 이상 맞혀야 열려요.'), findsWidgets);
      expect(find.byType(KoreanWordChoiceScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('저장된 진도만큼 단계가 열리고 통과 표시가 붙는다', (tester) async {
      SharedPreferences.setMockInitialValues({
        'hangul_level_progress_v1': '{"word":2}',
      });
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _revealDoor(tester, 'hangul-door-word');
      expect(find.textContaining('낱말찾기 · 2/4'), findsOneWidget);
      await _openLevels(tester, 'word');
      expect(find.text('통과'), findsNWidgets(2));
      expect(find.text('도전'), findsOneWidget);
      expect(find.text('잠김'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념학습 자료는 6단계 그대로 두고 화면에는 문을 두지 않는다', (tester) async {
      final titles = KoreanHangulConceptLevels.levels.map((item) => item.title);
      expect(titles, [
        '자음·모음과 글자 만들기',
        '받침 글자',
        '낱말·띄어쓰기',
        '마침표·물음표·느낌표',
        '쌍자음·헷갈리는 모음·소리와 다른 글자',
        '누가 무엇을 하는지 찾기와 쉼표',
      ]);
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      expect(find.byKey(const Key('hangul-door-concept')), findsNothing);
      expect(find.byKey(const Key('hangul-door-letter-play')), findsOneWidget);
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('글자 놀이는 자음·모음 놀이만 보여 준다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'letter-play');
      expect(find.byType(KoreanElementaryTopicScreen), findsOneWidget);
      expect(
        _onTopic(find.byKey(const Key('jamo-palette-scroll'))),
        findsOneWidget,
      );
      expect(_onTopic(find.text('자음')), findsOneWidget);
      expect(_onTopic(find.text('모음')), findsOneWidget);
      expect(_onTopic(find.text('자음 목록')), findsOneWidget);
      expect(find.text('받침이 있는 글자도 읽어 봐'), findsNothing);
      expect(await _cardResults(tester), {'가', '나', '모', '밥', '집', '공'});
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('상황에 맞는 말 목록에는 개념 배우기 문이 없다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'speech');
      expect(find.byKey(const Key('hangul-level-grid-speech')), findsOneWidget);
      expect(find.byKey(const Key('hangul-extra-speech-concept')), findsNothing);
      expect(find.text('개념 배우기'), findsNothing);
      expect(find.byType(KoreanElementaryTopicScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('받아쓰기 낱말은 1, 2-1~5-4의 17칸이고 문장 받아쓰기는 따로 있다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'dictation');
      _expectOnScreen(tester, find.text('1단계 · 기본 음절'), desktop);
      _expectOnScreen(tester, find.text('2-1단계 · 쉬운 두 음절 낱말'), desktop);
      _expectOnScreen(tester, find.text('2-2단계 · 쉬운 두 음절 낱말'), desktop);
      expect(find.byKey(const Key('hangul-level-dictation-18')), findsNothing);
      expect(
        find.byKey(const Key('hangul-extra-sentence-dictation')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('발음 1단계는 자음만 내고 문장 부호와 표기 문제를 열지 않는다', (tester) async {
    await _show(tester, desktop, const KoreanHangulLearningScreen());
    await _openLevels(tester, 'pronounce');
    await tester.tap(find.byKey(const Key('hangul-level-pronounce-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KoreanHangulPronunciationScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('pronounce-choice-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('pronounce-choice-3')), findsOneWidget);
    expect(find.text('밥이'), findsNothing);
    expect(find.text('같이'), findsNothing);
    expect(find.text('국수'), findsNothing);
    expect(find.textContaining('마침표'), findsNothing);
    expect(find.textContaining('띄어'), findsNothing);
    expect(find.text('주격조사'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(KoreanHangulPronunciationScreen),
        matching: find.text('틀린문제'),
      ),
      findsNothing,
    );
    _expectNoUpperGradeTopics(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('9세 발음 연습은 들리는 소리의 글자를 고른다', (tester) async {
    const spelling = KoreanHangulPracticeQuestion(
      id: 'PRON-SPELL-밥이',
      type: KoreanHangulPracticeType.listening,
      prompt: '들리는 소리를 듣고, 적을 글자를 골라 봐.',
      audioText: '바비',
      choices: ['밥이', '바비', '바삐', '밥의'],
      answer: '밥이',
      explanation: '밥이는 [바비]로 들려. 적을 때는 밥이야.',
    );
    await _show(
      tester,
      desktop,
      const KoreanHangulPronunciationScreen(
        level: KoreanHangulLearningLevel.grade2,
        questions: [spelling],
      ),
    );
    expect(find.text('밥이'), findsOneWidget);
    expect(find.text('바비'), findsOneWidget);
    expect(find.textContaining('주격조사'), findsNothing);
    expect(find.textContaining('은/는'), findsNothing);
    expect(find.textContaining('마침표'), findsNothing);
    expect(find.textContaining('띄어'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in [phone, landscape]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} 발음 연습 보기와 다음 버튼이 넘치지 않는다',
      (tester) async {
        await _show(
          tester,
          size,
          const KoreanHangulPronunciationScreen(
            level: KoreanHangulLearningLevel.preschool,
          ),
        );
        _expectPronounceBoard(tester, size);
      },
    );
  }

  testWidgets('360x640 연습 마지막 보기는 스크롤 안에 있고 다음 버튼은 잘리지 않는다', (tester) async {
    await _show(
      tester,
      phone,
      const KoreanHangulPracticeScreen(
        type: KoreanHangulPracticeType.listening,
      ),
    );
    await _expectLastChoiceInScroll(
      tester,
      choicePrefix: 'hangul-choice-',
      scrollKey: const Key('hangul-question-scroll'),
      nextKey: const Key('hangul-next'),
      size: phone,
    );
  });

  testWidgets('360x640 낱말 찾기 마지막 보기는 스크롤 안에 있고 다음 버튼은 잘리지 않는다', (tester) async {
    await _show(tester, phone, const KoreanWordChoiceScreen());
    await _expectLastChoiceInScroll(
      tester,
      choicePrefix: 'word-choice-',
      scrollKey: const Key('word-choice-scroll'),
      nextKey: const Key('word-next'),
      size: phone,
    );
  });

  test('상황에 맞는 말 원본에는 인사하기·고마워요 짧은 페이지가 없다', () {
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-EXPR-01',
    );
    final titles = topic.conceptPages.map((page) => page.title).toList();
    expect(titles, contains('상황을 먼저 살펴봐'));
    expect(titles, contains('상대에 맞게 말해 봐'));
    expect(titles, isNot(contains('인사하기')));
    expect(titles, isNot(contains('고마워요')));
  });

  testWidgets('글자와 소리 원본은 받침 페이지와 공 카드를 그대로 둔다', (tester) async {
    final topic = KoreanElementaryGrammar.topics.firstWhere(
      (item) => item.id == 'EL12-SOUND-01',
    );
    await _show(
      tester,
      const Size(1280, 800),
      KoreanElementaryTopicScreen(topic: topic),
    );
    final saw = await _walkConcept(tester);
    expect(saw, contains('받침이 있는 글자도 읽어 봐'));
    expect(saw, isNot(contains('쌍자음과 겹받침')));
    expect(saw, isNot(contains('낱말 사이를 띄어 써')));
    expect(await _cardResults(tester), contains('공'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('360x640 자음·모음 문자카드는 팔레트를 스크롤하기 전에 보인다', (tester) async {
    final topic = KoreanElementaryGrammar.topicsFor(
      KoreanElementaryGradeBand.grade1to2,
    ).first;
    await _show(tester, phone, KoreanElementaryTopicScreen(topic: topic));
    final next = find.widgetWithText(FilledButton, '다음');
    for (var step = 0; step < topic.conceptPages.length; step++) {
      expect(next, findsOneWidget);
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
    _expectOnScreen(
      tester,
      find.byKey(const Key('jamo-assembly-result')),
      phone,
    );
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('jamo-palette-scroll')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.pixels, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('800x360 별관 로비는 개발자에게 오늘의 놀이·한글 길·숫자 길을 바로 보여 준다', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
    await _show(tester, landscape, const ChildrenLearningAnnexScreen());
    await tester.pumpAndSettle();
    expect(find.text('공사중이에요'), findsNothing);
    expect(tester.takeException(), isNull);
    _expectOnScreen(tester, find.byKey(const Key('annex-card-today')), landscape);
    _expectOnScreen(tester, find.byKey(const Key('annex-card-hangul-path')), landscape);
    _expectOnScreen(tester, find.byKey(const Key('annex-card-number-path')), landscape);
    expect(find.text('한글 길'), findsOneWidget);
    expect(find.text('숫자 길'), findsOneWidget);
    expect(find.text('이야기 낱말 놀이'), findsNothing);
    expect(find.byTooltip('설정'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('800x360 별관 허브에는 옛 56단계 막대가 없고 작은 놀이 묶음이 있다', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
    await _show(tester, landscape, const ChildrenLearningAnnexScreen());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('annex-hangul-progress')), findsNothing);
    expect(find.byKey(const Key('annex-small-play-dock')), findsOneWidget);
    expect(find.byKey(const Key('annex-btn-grade12-vocab')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _show(WidgetTester tester, Size size, Widget home) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(key: UniqueKey(), home: home),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

const _conceptMarkers = [
  '쌍자음은 같은 자음 두 개',
  'ㅐ와 ㅔ를 살펴봐',
  '누가 하는지 찾아봐',
  '부르는 말 뒤에도 쉼표',
  '자음과 모음',
  '글자를 소리 내어 읽어 봐',
  '자음과 모음이 만나면',
  '받침도 빼먹지 마',
  '소리와 적는 글자를 살펴봐',
  '받침이 있는 글자도 읽어 봐',
  '쌍자음과 겹받침',
  '소리와 적는 글자가 다를 때',
  '낱말이란 무엇일까?',
  '낱말 사이를 띄어 써',
  '낱말 사이에 한 칸',
  '음절의 세 자리',
  '받침과 종성',
  '소리와 표기 확인하기',
  '문장 부호의 역할',
  '쉼표 사용하기',
  '은/는, 이/가 고르기',
  '집이',
  '모자가',
  '마침표와 물음표',
  '느낌표',
  '문장 속에서 잠깐 쉬어 가는 쉼표',
  '[바비]',
  '[가치]',
  '[국쑤]',
  '주격조사',
  '인사하기',
  '안녕하세요',
  '고마워요',
  '상황을 먼저 살펴봐',
  '상대에 맞게 말해 봐',
  '부탁과 감사의 말을 함께 써 봐',
  '인사말도 때와 장소에 따라 달라',
  '말투와 표정도 함께 살펴봐',
];

const _levelDoors = [
  'hangul-door-pronounce',
  'hangul-door-letter-play',
  'hangul-door-dictation',
  'hangul-door-word',
  'hangul-door-annex_vocab',
  'hangul-door-sentence_dictation',
  'hangul-door-speech',
];

/// 한글 길 판은 위에서 아래로 스크롤된다. 아직 그려지지 않은 문은 내려서 보이게 한다.
Future<void> _revealDoor(WidgetTester tester, String key) async {
  final door = find.byKey(Key(key));
  final board = find.byKey(const Key('hangul-path-board'));
  if (board.evaluate().isNotEmpty && door.evaluate().isEmpty) {
    final scrollable = find
        .descendant(of: board, matching: find.byType(Scrollable))
        .first;
    // 맨 위로 올린 뒤 아래로 내려가며 찾는다.
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    if (door.evaluate().isEmpty) {
      await tester.scrollUntilVisible(door, 80, scrollable: scrollable);
    }
  }
  // 반쯤 걸친 문도 화면 안으로 끌어온다.
  await tester.ensureVisible(door);
  await tester.pump();
}

Future<void> _openLevels(WidgetTester tester, String activity) async {
  await _revealDoor(tester, 'hangul-door-$activity');
  final door = find.byKey(Key('hangul-door-$activity'));
  await tester.tap(door);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Finder _onTopic(Finder finder) {
  return find.descendant(
    of: find.byType(KoreanElementaryTopicScreen),
    matching: finder,
  );
}

Future<Set<String>> _walkConcept(WidgetTester tester) async {
  final saw = <String>{};
  for (var step = 0; step < 16; step++) {
    if (_onTopic(
      find.byKey(const Key('jamo-assembly-result')),
    ).evaluate().isNotEmpty) {
      return saw;
    }
    if (_onTopic(find.text('핵심 기억')).evaluate().isNotEmpty ||
        _onTopic(find.textContaining('개념문제')).evaluate().isNotEmpty) {
      return saw;
    }
    for (final marker in _conceptMarkers) {
      if (_onTopic(find.textContaining(marker)).evaluate().isNotEmpty) {
        saw.add(marker);
      }
    }
    await tester.tap(_onTopic(find.widgetWithText(FilledButton, '다음')));
    await tester.pump();
  }
  return saw;
}

Future<Set<String>> _cardResults(WidgetTester tester) async {
  final results = <String>{};
  for (var step = 0; step < 6; step++) {
    results.add(
      tester
          .widget<Text>(_onTopic(find.byKey(const Key('jamo-assembly-result'))))
          .data!,
    );
    await tester.tap(_onTopic(find.text('문자카드 변경')));
    await tester.pump();
  }
  return results;
}

void _expectNoUpperGradeTopics(WidgetTester tester) {
  expect(find.textContaining('맞춤법과 띄어쓰기'), findsNothing);
  expect(find.textContaining('낱말의 종류'), findsNothing);
  expect(find.text('문장의 중심'), findsNothing);
  expect(find.textContaining('낱말의 뜻'), findsNothing);
}

void _expectPronounceBoard(WidgetTester tester, Size size) {
  final speaker = tester.getRect(find.byKey(const Key('pronounce-speaker')));
  final topLeft = tester.getRect(
    find.byKey(const ValueKey('pronounce-choice-0')),
  );
  final topRight = tester.getRect(
    find.byKey(const ValueKey('pronounce-choice-1')),
  );
  final bottomLeft = tester.getRect(
    find.byKey(const ValueKey('pronounce-choice-2')),
  );
  final bottomRight = tester.getRect(
    find.byKey(const ValueKey('pronounce-choice-3')),
  );
  expect(speaker.right, lessThanOrEqualTo(topLeft.left + 1));
  expect((topLeft.top - topRight.top).abs(), lessThan(2));
  expect((topLeft.left - bottomLeft.left).abs(), lessThan(2));
  expect(bottomLeft.top, greaterThan(topLeft.bottom - 1));
  expect((bottomLeft.top - bottomRight.top).abs(), lessThan(2));
  expect(speaker.width, greaterThan(40));
  expect(speaker.height, greaterThan(topLeft.height));
  _expectOnScreen(tester, find.byKey(const Key('pronounce-speaker')), size);
  _expectOnScreen(tester, find.byKey(const Key('pronounce-settings')), size);
  _expectOnScreen(tester, find.byKey(const Key('pronounce-next')), size);
  for (final index in [0, 1, 2, 3]) {
    _expectOnScreen(
      tester,
      find.byKey(ValueKey('pronounce-choice-$index')),
      size,
    );
  }
  expect(find.byKey(const Key('pronounce-question-scroll')), findsNothing);
  expect(tester.takeException(), isNull);
}

void _expectOnScreen(WidgetTester tester, Finder finder, Size size) {
  final matches = finder.evaluate();
  expect(matches, isNotEmpty, reason: '$finder');
  for (final element in matches) {
    final box = element.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    expect(rect.width, greaterThan(0));
    expect(rect.height, greaterThan(0));
    expect(rect.left, greaterThanOrEqualTo(-0.5));
    expect(rect.top, greaterThanOrEqualTo(-0.5));
    expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
    expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
  }
}

Future<void> _expectLastChoiceInScroll(
  WidgetTester tester, {
  required String choicePrefix,
  required Key scrollKey,
  required Key nextKey,
  required Size size,
}) async {
  final choiceKey = RegExp('^${RegExp.escape(choicePrefix)}\\d+\$');
  final choices = find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> && choiceKey.hasMatch(key.value);
  });
  expect(choices, findsWidgets);
  final lastWidget = choices.evaluate().last.widget;
  final last = find.byWidget(lastWidget);
  expect(
    find.descendant(of: find.byKey(scrollKey), matching: last),
    findsOneWidget,
  );
  await tester.scrollUntilVisible(
    last,
    40,
    scrollable: find.descendant(
      of: find.byKey(scrollKey),
      matching: find.byType(Scrollable),
    ),
  );
  _expectOnScreen(tester, find.byKey(nextKey), size);
  expect(tester.takeException(), isNull);
}
