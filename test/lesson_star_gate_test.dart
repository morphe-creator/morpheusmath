import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('관리자 계정은 morpheschool 계정 하나만 사용한다', () {
    expect(AdminConfig.isAdminEmail('morpheschool@gmail.com'), isTrue);
    expect(AdminConfig.isAdminEmail('nightmair0@gmail.com'), isFalse);
  });

  test('오답·정답률·챕터 요금', () {
    expect(LessonStarPolicy.starsFromWrongs(0), 3);
    expect(LessonStarPolicy.starsFromWrongs(1), 2);
    expect(LessonStarPolicy.starsFromWrongs(2), 1);
    expect(LessonStarPolicy.starsFromWrongs(3), 0);
    expect(LessonStarPolicy.starsFromWrongs(4), 0);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 10, total: 10), 3);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 9, total: 10), 2);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 18, total: 20), 2);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 16, total: 20), 1);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 8, total: 10), 1);
    expect(LessonStarPolicy.starsFromAccuracy(correct: 15, total: 20), 0);

    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 1,
        stage: LessonStage.concept,
        stageBestStars: 0,
        treeUnlocked: false,
      ),
      0,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 2,
        stage: LessonStage.practice,
        stageBestStars: 0,
        treeUnlocked: false,
      ),
      0,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 3,
        stage: LessonStage.concept,
        stageBestStars: 0,
        treeUnlocked: false,
      ),
      StarEconomy.blueConceptEntryCost,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 3,
        stage: LessonStage.practice,
        stageBestStars: 2,
        treeUnlocked: false,
      ),
      StarEconomy.bluePracticeEntryCost,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 12,
        stage: LessonStage.exam,
        stageBestStars: 0,
        treeUnlocked: false,
      ),
      0,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 12,
        stage: LessonStage.concept,
        stageBestStars: 3,
        treeUnlocked: false,
      ),
      0,
    );
    expect(
      LessonStarPolicy.entryCost(
        chapterNumber: 12,
        stage: LessonStage.practice,
        stageBestStars: 0,
        treeUnlocked: true,
      ),
      0,
    );
    expect(LessonStarPolicy.canEnterPractice(2), isTrue);
    expect(LessonStarPolicy.canEnterPractice(1), isFalse);
    expect(LessonStarPolicy.canEnterExam(2), isTrue);
    expect(LessonStarPolicy.canEnterExam(1), isFalse);
    expect(LessonStarPolicy.canEnterNextConcept(2), isTrue);
    expect(StarEconomy.koreanVocabularyAttemptCost, 1);
    expect(StarEconomy.blueConceptEntryCost, 9);
    expect(StarEconomy.bluePracticeEntryCost, 3);
    expect(StarEconomy.socialTreePassRedCost, 500);
  });

  test('영어·역사·국어 문법의 1, 2챕터 다음부터 번호가 붙는다', () {
    expect(lessonChapterNumber(LessonTrack.enGrammar, 'E-GR-B-00-T'), 1);
    expect(lessonChapterNumber(LessonTrack.enGrammar, 'E-GR-B-01-P'), 2);
    expect(lessonChapterNumber(LessonTrack.enGrammar, 'E-GR-B-01B-T'), 3);
    expect(lessonChapterNumber(LessonTrack.enGrammar, 'E-GR-B-ART-T'), 4);
    expect(
      lessonChapterKey(LessonTrack.enGrammar, 'E-GR-B-00-T'),
      lessonChapterKey(LessonTrack.enGrammar, 'E-GR-B-00-P'),
    );
    expect(lessonChapterNumber(LessonTrack.history, 'HST2-111-01-T'), 1);
    expect(lessonChapterNumber(LessonTrack.history, 'HST2-112-01-T'), 2);
    expect(lessonChapterNumber(LessonTrack.history, 'HST2-121-01-T'), 3);
    expect(lessonChapterNumber(LessonTrack.koreanGrammar, 'KG-PH-01-T'), 1);
    expect(lessonChapterNumber(LessonTrack.koreanGrammar, 'KG-WD-01-P'), 2);
    expect(lessonChapterNumber(LessonTrack.koreanGrammar, 'KG-ST-01-T'), 3);
  });

  testWidgets('1단원 연습은 개념 별 2개 전에 열리지 않고 12단원 개념은 노랑 별 3개를 쓴다', (tester) async {
    final container = await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-02|${LessonStage.concept.name}': 0,
      },
    );
    expect(find.text('하늘별 40'), findsOneWidget);
    expect(find.text('만능별 40'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-grade-INT2-01')), findsNothing);
    final circle = tester.widget<Container>(
      find.byKey(const ValueKey('social-node-circle-INT2-01')),
    );
    expect((circle.decoration! as BoxDecoration).color!.a, closeTo(0.62, 0.02));
    final stars = find.byKey(const ValueKey('social-node-stars-INT2-01'));
    final number = find.descendant(
      of: find.byKey(const ValueKey('social-unit-INT2-01')),
      matching: find.text('1'),
    );
    expect(
      tester.getBottomLeft(stars).dy,
      lessThan(tester.getTopLeft(number).dy),
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('social-grade-INT2-02')))
          .data,
      'C',
    );
    final letter = tester.getRect(
      find.byKey(const ValueKey('social-grade-INT2-02')),
    );
    final playedNumber = find.descendant(
      of: find.byKey(const ValueKey('social-unit-INT2-02')),
      matching: find.text('2'),
    );
    final numberRect = tester.getRect(playedNumber);
    expect(letter.width, greaterThan(numberRect.width));
    expect(letter.center.dx, closeTo(numberRect.center.dx, 8));
    expect(
      find.descendant(
        of: stars,
        matching: find.byIcon(Icons.star_border_rounded),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    expect(find.text('통합적 관점'), findsWidgets);
    expect(find.byKey(const ValueKey('social-grade-INT1-01')), findsNothing);
    expect(find.byKey(const ValueKey('social-grade-INT1-03')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('social-book-int2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('연습문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('개념문제에서 별 2개'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);

    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('개념 정리'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('12단원 · 개념 정리'), findsOneWidget);
    expect(find.text('3단원부터는 하늘별 9개가 차감됩니다.'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 31);
  });

  testWidgets('개념 별 3이면 12단원을 다시 열 때 노랑 별이 빠지지 않는다', (tester) async {
    final container = await _pumpMap(
      tester,
      yellow: 20,
      red: 5,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-12|${LessonStage.concept.name}': 3,
      },
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('lesson-stars-3')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('social-grade-INT2-12')))
          .data,
      'S',
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('social-node-stars-INT2-12')),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.text('개념 정리'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('12단원 · 개념 정리'), findsOneWidget);
    expect(find.textContaining('3단원부터는'), findsNothing);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 40);
  });

  testWidgets('통합사회2 학습 자유이용권은 만능별 500개이고 연습은 별 없이 열린다', (tester) async {
    final container = await _pumpMap(tester, yellow: 520, red: 540, blue: 100);
    expect(find.text('학습 자유이용권'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('social-tree-buy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('만능별 500개로 통합사회2 학습 자유이용권'), findsOneWidget);
    expect(find.textContaining('학습 PDF와 Word 파일을 포함한 패키지입니다'), findsOneWidget);
    expect(find.textContaining('하늘별이 차감되지 않습니다'), findsOneWidget);
    expect(find.textContaining('별 개수와 상관없이'), findsOneWidget);
    expect(find.text('만능별 500개'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('social-tree-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('학습 자유이용권을 열었어요'), findsOneWidget);
    expect(find.textContaining('학습 PDF와 Word 파일을 받을 수 있어요'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(container.read(gamificationRepositoryProvider).yellowStars, 520);
    expect(container.read(gamificationRepositoryProvider).blueStars, 100);
    expect(container.read(gamificationRepositoryProvider).redStars, 40);
    expect(find.text('이용권 이용 중'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    expect(find.text('학습 자유이용권'), findsOneWidget);
    expect(find.text('이용권 이용 중'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('social-book-int2')));
    await tester.pump();
    expect(find.text('이용권 이용 중'), findsOneWidget);
    expect(find.text('만능별 40'), findsOneWidget);
    expect(find.text('하늘별 100'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('연습문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('12단원 · 연습문제'), findsOneWidget);
    expect(find.text('20문항'), findsOneWidget);
    expect(find.textContaining('3단원부터는'), findsNothing);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 520);
    expect(container.read(gamificationRepositoryProvider).blueStars, 100);
  });

  testWidgets('통합사회1 1·2단원 파일은 무료이고 3단원은 이용권 뒤 하늘별이 빠지지 않는다', (tester) async {
    final container = await _pumpMap(
      tester,
      yellow: 520,
      red: 540,
      blue: 100,
      teacherSub: true,
    );
    await tester.tap(find.byKey(const ValueKey('social-book-int1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-01')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('통합적 관점 원고 PDF'), findsOneWidget);
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Word 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('통합적 관점 Word'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('social-word-file-개념 정리')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('social-word-file-연습문제')), findsOneWidget);
    expect(find.byKey(const ValueKey('social-word-file-실전문제')), findsOneWidget);
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT1-03')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-03')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('학습 PDF와 Word를 받을 수 있어요'), findsOneWidget);
    expect(find.text('행복의 조건 원고 PDF'), findsNothing);
    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.tap(find.text('닫기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('social-tree-buy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('만능별 500개로 통합사회1 학습 자유이용권'), findsOneWidget);

    expect(find.textContaining('학습 PDF와 Word 파일을 포함한 패키지입니다'), findsOneWidget);
    expect(find.textContaining('하늘별이 차감되지 않습니다'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('social-tree-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('학습 자유이용권을 열었어요'), findsOneWidget);
    expect(find.textContaining('학습 PDF와 Word 파일을 받을 수 있어요'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(container.read(gamificationRepositoryProvider).yellowStars, 520);
    expect(container.read(gamificationRepositoryProvider).blueStars, 100);
    expect(container.read(gamificationRepositoryProvider).redStars, 40);
    expect(find.text('이용권 이용 중'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-unit-INT1-03')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PDF 파일받기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('행복의 조건 원고 PDF'), findsOneWidget);
    await tester.tap(find.text('닫기').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('개념 정리'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('3단원 · 개념 정리'), findsOneWidget);
    expect(find.textContaining('3단원부터는'), findsNothing);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 520);
    expect(container.read(gamificationRepositoryProvider).blueStars, 100);
  });

  testWidgets('개념 별 2개면 개념문제를 끝낸 뒤 나가기와 연습문제가 함께 열린다', (tester) async {
    await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-01|${LessonStage.concept.name}': 2,
      },
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('social-grade-INT2-01')))
          .data,
      'A',
    );
    await _openConceptQuiz(tester);
    await _answerAllConcept(tester);
    expect(find.text('나가기'), findsOneWidget);
    expect(find.text('연습문제로'), findsOneWidget);
    expect(find.textContaining('별 2개 이상'), findsNothing);
    final practice = tester.widget<FilledButton>(
      find.byKey(const ValueKey('social-next-practice')),
    );
    expect(practice.onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('social-next-practice')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1단원 · 연습문제'), findsOneWidget);
    expect(find.text('20문항'), findsOneWidget);
    expect(find.textContaining('3단원부터는'), findsNothing);
  });

  testWidgets('통합사회 다음 단원은 이전 단원 별 2개 전에는 잠긴다', (tester) async {
    await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: const {},
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-02')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-02')));
    await tester.pump();
    expect(
      find.textContaining('이전 단원의 개념 정리를 먼저 클리어해야 해요.'),
      findsOneWidget,
    );
    expect(find.text('개념 정리'), findsNothing);
  });

  testWidgets('개발자 계정도 통합사회 단원 순서를 건너뛰지 않는다', (tester) async {
    await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      email: AdminConfig.googleEmail,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-02')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-02')));
    await tester.pump();
    expect(
      find.textContaining('이전 단원의 개념 정리를 먼저 클리어해야 해요.'),
      findsOneWidget,
    );
  });

  testWidgets('통합사회 개념 정리만 완료하면 연습문제 안내를 보여 준다',
      (tester) async {
    await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-01|${LessonStage.concept.name}': 3,
      },
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-02')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-02')));
    await tester.pump();
    expect(
      find.text(
        '이전 단원의 연습문제를 별 2개 이상으로 클리어해야 실전문제를 풀 수 있어요. 실전문제까지 클리어하면 다음 단원이 열려요.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('개념 별이 1개 이하면 연습문제 버튼은 보이고 잠긴다', (tester) async {
    await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-01|${LessonStage.concept.name}': 1,
      },
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('social-grade-INT2-01')))
          .data,
      'B',
    );
    await _openConceptQuiz(tester);
    await _answerAllConcept(tester);
    expect(find.byKey(const ValueKey('social-concept-leave')), findsOneWidget);
    expect(find.text('연습문제로'), findsOneWidget);
    expect(find.text('별 2개 이상이 되면 연습문제로 갈 수 있어요.'), findsOneWidget);
    final practice = tester.widget<FilledButton>(
      find.byKey(const ValueKey('social-next-practice')),
    );
    expect(practice.onPressed, isNull);
  });

  testWidgets('12단원 연습은 하늘별 3개 차감 안내와 함께 열린다', (tester) async {
    final container = await _pumpMap(
      tester,
      yellow: 20,
      red: 40,
      stars: {
        '${LessonTrack.socialInt2.name}|INT2-12|${LessonStage.concept.name}': 2,
      },
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('social-unit-INT2-12')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('social-unit-INT2-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('연습문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('12단원 · 연습문제'), findsOneWidget);
    expect(find.text('3단원부터는 하늘별 3개가 차감됩니다.'), findsOneWidget);
    expect(container.read(gamificationRepositoryProvider).yellowStars, 20);
    expect(container.read(gamificationRepositoryProvider).blueStars, 37);
  });
}

Future<void> _openConceptQuiz(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('social-unit-INT2-01')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text('개념 정리'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final concept = find.byKey(const ValueKey('social-notes-concept'));
  // 주제별 노트는 가로로 넘기고, 넓은 화면은 쪽마다 스크롤이 둘이다.
  // 개념문제는 마지막 주제에만 붙는다.
  for (var step = 0; step < 16 && concept.evaluate().isEmpty; step++) {
    await tester.tap(find.byKey(const ValueKey('social-notes-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(concept, findsOneWidget);
  await tester.tap(find.text('개념문제'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(find.text('1단원 · 개념문제'), findsOneWidget);
}

Future<void> _answerAllConcept(WidgetTester tester) async {
  for (var step = 0; step < 12; step++) {
    if (find
        .byKey(const ValueKey('social-concept-leave'))
        .evaluate()
        .isNotEmpty) {
      return;
    }
    final card = find.byKey(const ValueKey('social-question-card'));
    expect(card, findsOneWidget);
    final choice = find
        .descendant(of: card, matching: find.byType(InkWell))
        .first;
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    final next = find.text('다음 문제');
    if (next.evaluate().isNotEmpty) {
      await tester.tap(next);
      await tester.pump();
    }
  }
  fail('개념문제 끝 버튼이 나오지 않았습니다.');
}

Future<ProviderContainer> _pumpMap(
  WidgetTester tester, {
  required int yellow,
  required int red,
  int blue = 40,
  Map<String, int> stars = const {},
  bool teacherSub = false,
  String? email,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.yellowStars: yellow,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.soundEffectsEnabled: false,
    if (teacherSub) StorageKeys.teacherSubActive: true,
    ...?email == null ? null : {StorageKeys.googleUserEmail: email},
    if (stars.isNotEmpty) StorageKeys.lessonBestStarsV1: jsonEncode(stars),
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/social-training/integrated-2',
    routes: [
      GoRoute(
        path: '/social-training/integrated-2',
        builder: (_, _) => const SocialIntegratedTrainingScreen(),
        routes: [
          GoRoute(
            path: 'notes',
            builder: (_, state) => SocialIntegratedNotesScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
            ),
          ),
          GoRoute(
            path: 'quiz',
            builder: (_, state) => SocialIntegratedQuizScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              layerName: state.uri.queryParameters['layer'] ?? '',
              assessmentId: state.uri.queryParameters['assessment'],
              assessmentUnits: state.uri.queryParameters['units'] ?? '',
              assessmentCount:
                  int.tryParse(state.uri.queryParameters['count'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  container = ProviderScope.containerOf(
    tester.element(find.byType(SocialIntegratedTrainingScreen)),
  );
  return container;
}
