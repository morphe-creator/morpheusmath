import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
        for (final key in _levelDoors) {
          expect(find.byKey(Key(key)), findsOneWidget);
        }
        expect(find.byKey(const Key('hangul-door-wrong')), findsOneWidget);
        expect(find.text('1단계 · 소리와 모양'), findsNothing);
        expect(find.byKey(const Key('hangul-age-preschool')), findsNothing);
        expect(find.textContaining('개념학습 · 0/6'), findsOneWidget);
        expect(find.textContaining('낱말찾기 · 0/4'), findsOneWidget);
        expect(find.byTooltip('설정'), findsOneWidget);
        _expectNoUpperGradeTopics(tester);
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in [landscape, desktop]) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()}에서는 모든 활동 문이 한 화면에 있다',
        (tester) async {
          await _show(tester, size, const KoreanHangulLearningScreen());
          for (final key in [
            ..._levelDoors,
            'hangul-door-wrong',
            'hangul-door-vocab-stats',
          ]) {
            _expectOnScreen(tester, find.byKey(Key(key)), size);
          }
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
      'concept': 6,
      'pronounce': 6,
      'dictation': 17,
      'word': 4,
      'speech': 3,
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
        'hangul_level_progress_v1': '{"concept":2}',
      });
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      expect(find.textContaining('개념학습 · 2/6'), findsOneWidget);
      await _openLevels(tester, 'concept');
      expect(find.text('통과'), findsNWidgets(2));
      expect(find.text('도전'), findsOneWidget);
      expect(find.text('잠김'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념학습 단계는 글자·낱말·문장 부호를 기본과 심화로 나눈다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'concept');
      for (final title in [
        '1단계 · 자음·모음과 글자 만들기',
        '2단계 · 받침 글자',
        '3단계 · 낱말·띄어쓰기',
        '4단계 · 마침표·물음표·느낌표',
        '5단계 · 쌍자음·헷갈리는 모음·소리와 다른 글자',
        '6단계 · 누가 무엇을 하는지 찾기와 쉼표',
      ]) {
        _expectOnScreen(tester, find.text(title), desktop);
      }
      expect(
        find.byKey(const Key('hangul-extra-letter-play')),
        findsOneWidget,
      );
      expect(find.text('상황에 맞는 말'), findsNothing);
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('글자 놀이는 자음·모음 놀이만 보여 준다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'concept');
      await _tapExtra(tester, 'hangul-extra-letter-play');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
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

    testWidgets('개념 1단계 자음·모음은 받침 없는 글자 카드만 연다', (tester) async {
      await _openConcept(tester, level: 1);
      final saw = await _walkConcept(tester);
      expect(saw, contains('자음과 모음'));
      expect(saw, contains('글자를 소리 내어 읽어 봐'));
      expect(saw, isNot(contains('받침도 빼먹지 마')));
      expect(saw, isNot(contains('[바비]')));
      expect(await _cardResults(tester), {'가', '나', '모'});
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 2단계 받침 글자는 받침 카드를 연다', (tester) async {
      await _openConcept(tester, level: 2);
      final saw = await _walkConcept(tester);
      expect(saw, contains('받침도 빼먹지 마'));
      expect(saw, isNot(contains('쌍자음은 같은 자음 두 개')));
      expect(await _cardResults(tester), {'밥', '집', '공'});
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 3단계 낱말·띄어쓰기에는 띄어쓰기만 더한다', (tester) async {
      await _openConcept(tester, level: 3);
      final saw = await _walkConcept(tester);
      expect(saw, contains('낱말 사이에 한 칸'));
      expect(saw, isNot(contains('은/는, 이/가 고르기')));
      expect(find.text('주격조사'), findsNothing);
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 4단계 문장 부호는 마침표·물음표·느낌표만 연다', (tester) async {
      await _openConcept(tester, level: 4);
      expect(find.text('마침표·물음표·느낌표'), findsWidgets);
      expect(_onTopic(find.text('느낌표')), findsNothing);
      expect(_onTopic(find.textContaining('쉼표')), findsNothing);
      await tester.tap(_onTopic(find.text('연습문제')));
      await tester.pump();
      _expectOnePracticeFromPool(tester, level: 4);
      expect(find.textContaining('㉠'), findsNothing);
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 5단계는 쌍자음·ㅐ와 ㅔ·소리와 다른 글자를 연다', (tester) async {
      await _openConcept(tester, level: 5);
      final saw = await _walkConcept(tester);
      expect(saw, contains('쌍자음은 같은 자음 두 개'));
      expect(saw, contains('ㅐ와 ㅔ를 살펴봐'));
      expect(saw, contains('소리와 적는 글자가 다를 때'));
      expect(saw, contains('[바비]'));
      expect(saw, contains('[가치]'));
      expect(saw, isNot(contains('음절의 세 자리')));
      expect(saw, isNot(contains('주격조사')));
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 6단계는 누가 무엇을 하는지와 쉼표를 연다', (tester) async {
      await _openConcept(tester, level: 6);
      final saw = await _walkConcept(tester);
      expect(saw, contains('누가 하는지 찾아봐'));
      expect(saw, contains('부르는 말 뒤에도 쉼표'));
      expect(saw, isNot(contains('주격조사')));
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('개념 6단계 연습문제 탭은 내용 창이 화면을 채운다', (tester) async {
      const size = Size(1280, 800);
      await _openConcept(tester, level: 6);
      await tester.tap(_onTopic(find.text('연습문제')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      _expectOnePracticeFromPool(tester, level: 6);
      final frame = tester.getRect(
        find.byKey(const Key('topic-content-frame')),
      );
      expect(frame.height, greaterThan(size.height * 0.75));
      expect(frame.width, greaterThan(size.width * 0.9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('상황에 맞는 말 개념은 인사·고마운 말과 상대·장소, 연습까지 연다', (tester) async {
      await _openSpeechConcept(tester);
      final saw = await _walkConcept(tester);
      expect(saw, contains('인사하기'));
      expect(saw, contains('안녕하세요'));
      expect(saw, contains('고마워요'));
      expect(saw, contains('상황을 먼저 살펴봐'));
      expect(saw, contains('상대에 맞게 말해 봐'));
      expect(saw, contains('부탁과 감사의 말을 함께 써 봐'));
      expect(saw, contains('인사말도 때와 장소에 따라 달라'));
      expect(saw, contains('말투와 표정도 함께 살펴봐'));
      expect(find.text('핵심 기억'), findsOneWidget);
      await tester.tap(_onTopic(find.widgetWithText(FilledButton, '다음')));
      await tester.pump();
      expect(find.textContaining('선생님께 연필'), findsOneWidget);
      await tester.tap(_onTopic(find.text('연습문제')));
      await tester.pump();
      expect(find.textContaining('선생님, 이것을 도와주세요.'), findsOneWidget);
      _expectNoUpperGradeTopics(tester);
      expect(tester.takeException(), isNull);
    });

    for (final size in [phone, landscape]) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()} 상황에 맞는 말 개념이 넘치지 않는다',
        (tester) async {
          await _show(tester, size, const KoreanHangulLearningScreen());
          await _openLevels(tester, 'speech');
          await _tapExtra(tester, 'hangul-extra-speech-concept');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text('인사하기'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('받아쓰기 단계는 1, 2-1~5-4의 17칸이고 문장 받아쓰기는 12단계까지다', (tester) async {
      await _show(tester, desktop, const KoreanHangulLearningScreen());
      await _openLevels(tester, 'dictation');
      _expectOnScreen(tester, find.text('1단계 · 기본 음절'), desktop);
      _expectOnScreen(tester, find.text('2-1단계 · 쉬운 두 음절 낱말'), desktop);
      _expectOnScreen(tester, find.text('2-2단계 · 쉬운 두 음절 낱말'), desktop);
      expect(find.byKey(const Key('hangul-level-dictation-18')), findsNothing);
      await _tapExtra(tester, 'hangul-extra-sentence-dictation');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dictation-start-dialog')), findsOneWidget);
      expect(find.byKey(const Key('dictation-word-level-5')), findsOneWidget);
      expect(find.byKey(const Key('dictation-word-level-6')), findsNothing);
      expect(
        find.byKey(const Key('dictation-sentence-level-12')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dictation-sentence-level-13')),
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

  testWidgets('800x360 별관에서 한글 놀이가 한 화면에 있고 무료 수학 놀이도 함께 있다', (tester) async {
    await _show(tester, landscape, const ChildrenLearningAnnexScreen());
    _expectOnScreen(tester, find.text('한글 놀이'), landscape);
    expect(find.text('수학 놀이'), findsOneWidget);
    expect(find.byTooltip('설정'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('360x640 별관 진행 막대는 실제 한글 단계 수(전체 36단계)를 보여 준다', (tester) async {
    await _show(tester, phone, const ChildrenLearningAnnexScreen());
    _expectOnScreen(
      tester,
      find.byKey(const Key('annex-hangul-progress')),
      phone,
    );
    expect(find.textContaining('전체 36단계'), findsOneWidget);
    expect(find.text('수학 놀이'), findsOneWidget);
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

/// 연습문제 탭은 문제 은행에서 10문제를 섞어 내므로, 첫 화면이 그 단계 은행의 한 문제인지 본다.
void _expectOnePracticeFromPool(WidgetTester tester, {required int level}) {
  final pool = KoreanHangulConceptLevels.levels[level - 1].practices;
  final shown = [
    for (final question in pool)
      if (find
          .textContaining(question.question.split('\n').first)
          .evaluate()
          .isNotEmpty)
        question.id,
  ];
  expect(shown, isNotEmpty);
  expect(
    find.textContaining('1/${KoreanHangulConceptLevels.questionsPerSession}'),
    findsWidgets,
  );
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
  'hangul-door-concept',
  'hangul-door-pronounce',
  'hangul-door-dictation',
  'hangul-door-word',
  'hangul-door-speech',
  'hangul-door-annex_vocab',
];

Future<void> _openLevels(WidgetTester tester, String activity) async {
  final door = find.byKey(Key('hangul-door-$activity'));
  if (door.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(door);
    await tester.pump();
  }
  await tester.tap(door);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapExtra(WidgetTester tester, String key) async {
  final extra = find.byKey(Key(key));
  await tester.ensureVisible(extra);
  await tester.pump();
  await tester.tap(extra);
}

Future<void> _openSpeechConcept(WidgetTester tester) async {
  await _show(
    tester,
    const Size(1280, 800),
    const KoreanHangulLearningScreen(),
  );
  await _openLevels(tester, 'speech');
  await _tapExtra(tester, 'hangul-extra-speech-concept');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// 모든 단계를 연 상태에서 개념학습 [level]단계를 연다.
Future<void> _openConcept(WidgetTester tester, {required int level}) async {
  SharedPreferences.setMockInitialValues({
    'hangul_level_progress_v1': '{"concept":6}',
  });
  await _show(
    tester,
    const Size(1280, 800),
    const KoreanHangulLearningScreen(),
  );
  await _openLevels(tester, 'concept');
  await tester.tap(find.byKey(Key('hangul-level-concept-$level')));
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
