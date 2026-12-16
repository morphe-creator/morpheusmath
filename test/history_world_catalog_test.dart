import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/history/data/history_world_area1_units.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/history/data/history_world_stub.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('중등 세계사는 7개 대단원 · 55개 단원이고 아이디가 겹치지 않는다', () {
    expect(historyWorldAreas, hasLength(7));
    expect(historyWorldUnits, hasLength(55));
    final ids = historyWorldUnits.map((unit) => unit.id).toList();
    expect(ids.toSet(), hasLength(55));
    final idPattern = RegExp(r'^HST3-[1-7][1-3][1-5]$');
    for (final id in ids) {
      expect(idPattern.hasMatch(id), isTrue, reason: id);
    }
    final areaSizes = historyWorldAreas.map((area) => area.units.length);
    expect(areaSizes.toList(), [2, 10, 8, 10, 10, 8, 7]);
    // 단원 아이디의 첫 숫자는 대단원 번호와 같다.
    for (var i = 0; i < historyWorldAreas.length; i++) {
      for (final unit in historyWorldAreas[i].units) {
        expect(unit.id.startsWith('HST3-${i + 1}'), isTrue, reason: unit.id);
        expect(unit.areaTitle, historyWorldAreas[i].title);
      }
    }
  });

  test('번호는 지도 순서대로 1부터 55까지 이어진다', () {
    final numbers = historyWorldUnits.map((unit) => unit.number).toList();
    expect(numbers, [for (var i = 1; i <= 55; i++) i]);
    expect(historyWorldById('HST3-111')?.number, 1);
    expect(historyWorldById('HST3-121')?.number, 2);
    expect(historyWorldById('HST3-534')?.title, '조선의 국민 국가 건설 운동');
    expect(historyWorldById('HST3-732')?.number, 55);
    expect(historyWorldById('HST3-999'), isNull);
    expect(historyWorldById('INT2-01'), isNull);
    expect(historyWorldNext('HST3-111')?.id, 'HST3-121');
    expect(historyWorldNext('HST3-121')?.id, 'HST3-211');
    expect(historyWorldNext('HST3-732'), isNull);
  });

  // 본문·문제를 모두 채운 단원(1~7대단원 55개 전부).
  const pilotIds = {
    'HST3-111',
    'HST3-121',
    'HST3-211',
    'HST3-212',
    'HST3-213',
    'HST3-221',
    'HST3-222',
    'HST3-223',
    'HST3-224',
    'HST3-231',
    'HST3-232',
    'HST3-233',
    'HST3-311',
    'HST3-312',
    'HST3-321',
    'HST3-322',
    'HST3-323',
    'HST3-331',
    'HST3-332',
    'HST3-333',
    'HST3-411',
    'HST3-412',
    'HST3-413',
    'HST3-421',
    'HST3-422',
    'HST3-423',
    'HST3-424',
    'HST3-431',
    'HST3-432',
    'HST3-433',
    'HST3-511',
    'HST3-512',
    'HST3-513',
    'HST3-521',
    'HST3-522',
    'HST3-523',
    'HST3-531',
    'HST3-532',
    'HST3-533',
    'HST3-534',
    'HST3-611',
    'HST3-612',
    'HST3-613',
    'HST3-614',
    'HST3-621',
    'HST3-622',
    'HST3-631',
    'HST3-632',
    'HST3-711',
    'HST3-712',
    'HST3-713',
    'HST3-721',
    'HST3-722',
    'HST3-731',
    'HST3-732',
  };

  test('뼈대 단원은 내용·문제가 비어 있고 제목과 범위는 있다', () {
    for (final unit in historyWorldUnits) {
      expect(unit.title, isNotEmpty, reason: unit.id);
      expect(unit.subtitle, isNotEmpty, reason: unit.id);
      if (pilotIds.contains(unit.id)) continue;
      expect(unit.overview.startsWith('왜?'), isTrue, reason: unit.id);
      expect(unit.hasNotes, isFalse, reason: unit.id);
      expect(unit.hasQuestions, isFalse, reason: unit.id);
    }
  });

  test('완성 단원 55개는 뼈대가 아니고 절·문항 수와 정답이 규격에 맞는다', () {
    for (final id in pilotIds) {
      final unit = historyWorldById(id)!;
      expect(isHistoryWorldPlaceholder(unit), isFalse, reason: id);
      expect(unit.hasNotes, isTrue, reason: id);
      expect(unit.hasQuestions, isTrue, reason: id);
      expect(unit.sections.length, inInclusiveRange(8, 10), reason: id);
      expect(unit.usesDualNotes, isTrue, reason: id);
      final titles = unit.sections.map((s) => s.title).toList();
      final glossaryAt = titles.indexOf('용어정리');
      expect(glossaryAt, greaterThanOrEqualTo(0), reason: '$id 용어정리 절');
      final whyAt = [
        for (var i = 0; i < titles.length; i++)
          if (titles[i].contains('왜?')) i,
      ];
      expect(whyAt.length, inInclusiveRange(2, 3), reason: id);
      for (final i in whyAt) {
        expect(glossaryAt, lessThan(i), reason: '$id 용어정리는 왜? 앞');
      }
      expect(unit.glossary, isNotEmpty, reason: id);
      expect(unit.conceptQuestions.length, inInclusiveRange(8, 10), reason: id);
      expect(unit.practiceQuestions.length, inInclusiveRange(24, 42),
          reason: id);
      expect(unit.practiceQuestions.length % 6, 0, reason: id);
      expect(unit.examQuestions.length, inInclusiveRange(9, 14), reason: id);
      final all = [
        ...unit.conceptQuestions,
        ...unit.practiceQuestions,
        ...unit.examQuestions,
      ];
      expect(all.length, inInclusiveRange(40, 65), reason: id);
      expect(all.map((q) => q.id).toSet(), hasLength(all.length), reason: id);
      for (final q in all) {
        expect(q.id.startsWith('$id-'), isTrue, reason: q.id);
        expect(q.prompt, isNotEmpty, reason: q.id);
        expect(q.explanation, isNotEmpty, reason: q.id);
        expect(q.choices.length, greaterThanOrEqualTo(2), reason: q.id);
        expect(q.choices.toSet(), hasLength(q.choices.length), reason: q.id);
        expect(q.answerIndex, inInclusiveRange(0, q.choices.length - 1),
            reason: q.id);
      }
      // 연습문제는 자료가 있는 OX이고 6문항씩 같은 자료를 묶는다.
      for (var i = 0; i < unit.practiceQuestions.length; i += 6) {
        final set = unit.practiceQuestions.sublist(i, i + 6);
        expect(set.map((q) => q.group).toSet(), hasLength(1), reason: id);
        expect(set.map((q) => q.source).toSet(), hasLength(1), reason: id);
        for (final q in set) {
          expect(q.choices, ['O', 'X'], reason: q.id);
          expect(q.source, isNotEmpty, reason: q.id);
        }
      }
      // 정답 위치가 한 곳에 몰리지 않는다(실전·개념 선택형).
      final mcAnswers = {
        for (final q in [...unit.conceptQuestions, ...unit.examQuestions])
          if (q.choices.length == 5) q.answerIndex,
      };
      expect(mcAnswers.length, greaterThanOrEqualTo(4), reason: id);
    }
  });
  test('통합사회 공통 조회가 세계사 단원을 찾고 기존 아이디는 그대로다', () {
    expect(socialTrackOf('HST3-211'), LessonTrack.historyWorld);
    expect(socialTrackOf('INT1-01'), LessonTrack.socialInt1);
    expect(socialTrackOf('INT2-01'), LessonTrack.socialInt2);
    expect(socialIntegratedById('HST3-211')?.id, 'HST3-211');
    expect(socialIntegratedById('INT2-01'), isNotNull);
    expect(socialIntegratedNext('HST3-111')?.id, 'HST3-121');
    expect(isHistoryWorldUnitId('HST3-111'), isTrue);
    expect(isHistoryWorldUnitId('INT2-01'), isFalse);
    expect(isHistoryWorldUnitId(null), isFalse);
    expect(socialRouteBaseOf('HST3-111'), '/history-training/world');
    expect(socialRouteBaseOf('INT2-01'), '/social-training/integrated-2');
    expect(socialRouteBaseOf(''), '/social-training/integrated-2');
  });

  test('챕터 번호와 챕터 키는 세계사 아이디를 쓴다', () {
    expect(lessonChapterNumber(LessonTrack.historyWorld, 'HST3-111'), 1);
    expect(lessonChapterNumber(LessonTrack.historyWorld, 'HST3-121'), 2);
    expect(lessonChapterNumber(LessonTrack.historyWorld, 'HST3-211'), 3);
    expect(lessonChapterNumber(LessonTrack.historyWorld, 'HST3-732'), 55);
    expect(lessonChapterNumber(LessonTrack.historyWorld, 'nope'), 1);
    expect(lessonChapterKey(LessonTrack.historyWorld, 'HST3-211'), 'HST3-211');
    // LessonTrack은 새 값을 항상 맨 끝에 붙인다.
    expect(LessonTrack.values.last, LessonTrack.nonfiction);
    expect(LessonTrack.historyWorld.index, 5);
    expect(LessonTrack.nonfiction.index, 6);
  });

  test('1·2단원만 무료이고 이용권 비용은 통합사회와 같다', () {
    int cost(String id, LessonStage stage, {bool owned = false}) =>
        LessonStarPolicy.entryCost(
          chapterNumber: lessonChapterNumber(LessonTrack.historyWorld, id),
          stage: stage,
          stageBestStars: 0,
          treeUnlocked: owned,
        );
    for (final id in ['HST3-111', 'HST3-121']) {
      expect(cost(id, LessonStage.concept), 0, reason: id);
      expect(cost(id, LessonStage.practice), 0, reason: id);
    }
    expect(
      cost('HST3-211', LessonStage.concept),
      StarEconomy.blueConceptEntryCost,
    );
    expect(
      cost('HST3-211', LessonStage.practice),
      StarEconomy.bluePracticeEntryCost,
    );
    expect(cost('HST3-211', LessonStage.exam), 0);
    expect(cost('HST3-211', LessonStage.concept, owned: true), 0);
    expect(StarEconomy.curriculumTreePassRedCost, 500);
  });

  test('만능별 500개로 세계사 학습 자유이용권을 열고, 모자라면 열지 않는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.starsUnifiedMigrated: true,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
      StorageKeys.redStars: 499,
    });
    final prefs = await SharedPreferences.getInstance();
    final wallet = GamificationRepository(prefs);
    final store = LessonMasteryStore(prefs);

    expect(store.ownsSocialTree(LessonTrack.historyWorld), isFalse);
    expect(socialTreeOwned(store, 'HST3-211'), isFalse);
    expect(
      await store.purchaseSocialTree(LessonTrack.historyWorld, wallet),
      isFalse,
    );
    expect(wallet.redStars, 499);
    expect(store.historyWorldOwned, isFalse);

    await wallet.addStars(StarKind.red, 1);
    expect(
      await store.purchaseSocialTree(LessonTrack.historyWorld, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
    expect(prefs.getBool(StorageKeys.historyWorldTreeOwned), isTrue);
    expect(store.ownsSocialTree(LessonTrack.historyWorld), isTrue);
    expect(socialTreeOwned(store, 'HST3-211'), isTrue);
    // 통합사회 이용권은 따로다.
    expect(store.ownsSocialTree(LessonTrack.socialInt2), isFalse);
    expect(store.ownsSocialTree(LessonTrack.socialInt1), isFalse);
    // 이미 열었으면 다시 차감하지 않는다.
    expect(
      await store.purchaseSocialTree(LessonTrack.historyWorld, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
  });

  testWidgets('세계사 학습 지도는 마지막 단원을 눌러 개념·연습·실전을 보여 주고 죽지 않는다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/history-training/world',
      routes: [
        GoRoute(
          path: '/history-training/world',
          builder: (_, _) => const SocialIntegratedTrainingScreen(world: true),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();

    expect(find.text('역사학습소'), findsOneWidget);
    expect(find.text(historyWorldMapSubtitle), findsOneWidget);
    expect(find.text(historyWorldArea1Title), findsWidgets);
    // 통합사회 교재 칩은 세계사 지도에 없다.
    expect(find.byKey(const ValueKey('social-book-int1')), findsNothing);
    expect(find.byKey(const ValueKey('social-book-int2')), findsNothing);
    expect(find.byKey(const ValueKey('social-assess-midterm')), findsNothing);

    // 1~7대단원이 모두 채워졌으므로 마지막 단원을 눌러 개념·연습·실전 메뉴가 열리는지 확인한다.
    final stubTile = find.byKey(const ValueKey('social-unit-HST3-732'));
    await tester.ensureVisible(stubTile);
    await tester.pump();
    await tester.tap(stubTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('개념 정리'), findsWidgets);
    expect(find.textContaining('(30)'), findsWidgets);
    expect(find.textContaining('(10)'), findsWidgets);
    expect(find.text('준비 중'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('세계사 문제·개념 화면 제목에는 사회학습소가 나오지 않는다', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> open(String location) async {
      final router = GoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: '/history-training/world/quiz',
            builder: (_, state) => SocialIntegratedQuizScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
              layerName: state.uri.queryParameters['layer'] ?? '',
            ),
          ),
          GoRoute(
            path: '/history-training/world/notes',
            builder: (_, state) => SocialIntegratedNotesScreen(
              unitId: state.uri.queryParameters['unit'] ?? '',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await open('/history-training/world/quiz?unit=HST3-111&layer=concept');
    expect(find.text('사회학습소'), findsNothing);
    expect(tester.takeException(), isNull);

    await open('/history-training/world/notes?unit=HST3-999');
    expect(find.text('사회학습소'), findsNothing);
    expect(find.text('역사학습소'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}