import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_lock.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_notes_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_training_screen.dart';
import 'package:morpheusmath/features/social/presentation/widgets/study_lock_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late LessonMasteryStore store;
  late GamificationRepository wallet;

  final first = NonfictionCatalog.byId('PH-AN-01')!;
  final second = NonfictionCatalog.byId('PH-AN-02')!;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = LessonMasteryStore(prefs);
    wallet = GamificationRepository(prefs);
  });

  NonfictionLockNotice? notice(
    NonfictionUnit unit,
    NonfictionLockTarget target,
  ) {
    return NonfictionLock.notice(
      store: store,
      unit: unit,
      target: target,
      redStars: wallet.redStars,
    );
  }

  test('잠긴 단원은 이전 단원 이름과 만능별 보유량을 알려 준다', () {
    final info = notice(second, NonfictionLockTarget.unit);
    expect(info, isNotNull);
    expect(info!.canOpenWithPass, isTrue);
    expect(info.message, contains('이전 단원 「${first.displayTitle}」'));
    expect(info.message, contains('개념 정리를 먼저 끝까지 읽어야 해요'));
    expect(info.message, contains('지금 받은 개념 별: 0개'));
    expect(
      info.message,
      contains('만능별 ${StarEconomy.nonfictionTreePassRedCost}개로 트리자유이용권'),
    );
    expect(info.message, contains('지금 가진 만능별: ${wallet.redStars}개'));
    expect(info.message, isNot(contains('은설')));
    expect(info.message, isNot(contains('흑설')));
  });

  test('1단원 확인 문제는 개념 별 2개가 필요하고 현재 개수를 보여 준다', () {
    final info = notice(first, NonfictionLockTarget.check);
    expect(info, isNotNull);
    expect(info!.message, contains('개념 정리를 끝까지 읽고 개념 별 2개 이상을 받으면 확인 문제가 열려요'));
    expect(info.message, contains('지금 받은 개념 별: 0개'));
    expect(info.message, contains('지금 가진 만능별: ${wallet.redStars}개'));
  });

  test('1단원 실전은 확인 별 2개가 필요하고 현재 개수를 보여 준다', () async {
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: first.id,
      stage: LessonStage.concept,
      stars: 2,
    );
    expect(notice(first, NonfictionLockTarget.check), isNull);
    final info = notice(first, NonfictionLockTarget.passage);
    expect(info, isNotNull);
    expect(info!.message, contains('확인 문제를 풀어 별 2개 이상을 받으면 비문학 실전이 열려요'));
    expect(info.message, contains('지금 받은 확인 별: 0개'));
  });

  test('이전 단원 실전 별 2개면 다음 단원 잠금이 풀린다', () async {
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: first.id,
      stage: LessonStage.exam,
      stars: 2,
    );
    expect(notice(second, NonfictionLockTarget.unit), isNull);
    expect(notice(second, NonfictionLockTarget.notes), isNull);
  });

  test('이전 단원 개념만 끝나면 확인·실전 조건이 이어진다', () async {
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: first.id,
      stage: LessonStage.concept,
      stars: 3,
    );
    final info = notice(second, NonfictionLockTarget.notes);
    expect(info, isNotNull);
    expect(info!.message, contains('확인 문제를 별 2개 이상으로 클리어해야'));
    expect(info.message, contains('비문학 실전을 풀 수 있어요'));
    expect(info.message, contains('지금 받은 확인 별: 0개'));
  });

  Future<void> pumpTree(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: AppRoutes.nonfictionTraining,
      routes: [
        GoRoute(
          path: AppRoutes.nonfictionTraining,
          builder: (_, _) => const NonfictionTrainingScreen(),
          routes: [
            GoRoute(
              path: 'notes/:unitId',
              builder: (_, state) => NonfictionNotesScreen(
                unitId: state.pathParameters['unitId'] ?? '',
              ),
            ),
            GoRoute(
              path: 'quiz/:unitId',
              builder: (_, state) => NonfictionQuizScreen(
                unitId: state.pathParameters['unitId'] ?? '',
                layerName: state.uri.queryParameters['layer'],
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: RepaintBoundary(
          key: const ValueKey('nonfiction-lock-shot'),
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> saveShot(WidgetTester tester, String name) async {
    final dir = Directory('/workspace/nflock/shots');
    // Widget tests run on the user's PC; also write a local folder.
    final candidates = <Directory>[
      dir,
      Directory(r'C:\Users\janghwi\StudioProjects\morpheusmath\build\nflock'),
    ];
    try {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('nonfiction-lock-shot')),
        );
        final image = await boundary.toImage(pixelRatio: 1.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) return;
        final data = bytes.buffer.asUint8List();
        for (final folder in candidates) {
          try {
            folder.createSync(recursive: true);
            File(
              '${folder.path}${Platform.pathSeparator}$name.png',
            ).writeAsBytesSync(data);
          } on Object {
            // 위젯 테스트가 쓸 수 없는 경로는 건너뛴다.
          }
        }
      });
    } on Object {
      // 화면 캡처는 부가 작업이다. 본 검사는 계속한다.
    }
  }

  testWidgets('잠긴 확인 문제를 누르면 해금 조건 팝업이 뜬다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-check-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byKey(const ValueKey('nonfiction-lock-dialog')),
      findsOneWidget,
    );
    expect(find.text('해금 조건'), findsOneWidget);
    expect(
      find.textContaining('개념 정리를 끝까지 읽고 개념 별 2개 이상을 받으면 확인 문제가 열려요'),
      findsOneWidget,
    );
    expect(find.textContaining('지금 받은 개념 별: 0개'), findsOneWidget);
    expect(
      find.textContaining(
        '만능별 ${StarEconomy.nonfictionTreePassRedCost}개로 트리자유이용권',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('지금 가진 만능별: ${wallet.redStars}개'),
      findsOneWidget,
    );
    expect(find.text('닫기'), findsOneWidget);
    expect(find.text('별로 열기'), findsOneWidget);
    expect(find.textContaining('은설'), findsNothing);
    expect(find.textContaining('흑설'), findsNothing);
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsNothing,
    );
    await saveShot(tester, '1_check_locked');

    await tester.tap(find.byKey(StudyLockDialog.confirmKey));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nonfiction-lock-dialog')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('잠긴 단원을 누르면 이전 단원 이름이 팝업에 나온다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-unit-lock-PH-AN-02')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byKey(const ValueKey('nonfiction-lock-dialog')),
      findsOneWidget,
    );
    expect(find.text('해금 조건'), findsOneWidget);
    expect(
      find.textContaining('이전 단원 「${first.displayTitle}」'),
      findsOneWidget,
    );
    expect(find.textContaining('개념 정리를 먼저 끝까지 읽어야 해요'), findsOneWidget);
    expect(find.text('별로 열기'), findsOneWidget);
    await saveShot(tester, '2_unit_locked');
    expect(tester.takeException(), isNull);
  });

  testWidgets('잠긴 개념 정리를 눌러도 같은 단원 해금 조건이 뜬다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-notes-PH-AN-02')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byKey(const ValueKey('nonfiction-lock-dialog')),
      findsOneWidget,
    );
    expect(
      find.textContaining('이전 단원 「${first.displayTitle}」'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('nonfiction-notes-topic')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('잠긴 실전을 누르면 확인 별 조건이 팝업으로 뜬다', (tester) async {
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: first.id,
      stage: LessonStage.concept,
      stars: 2,
    );
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-passage-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byKey(const ValueKey('nonfiction-lock-dialog')),
      findsOneWidget,
    );
    expect(
      find.textContaining('확인 문제를 풀어 별 2개 이상을 받으면 비문학 실전이 열려요'),
      findsOneWidget,
    );
    expect(find.textContaining('지금 받은 확인 별: 0개'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsNothing,
    );
    await saveShot(tester, '3_passage_locked');
    expect(tester.takeException(), isNull);
  });

  testWidgets('열린 개념 정리를 누르면 학습 제목과 9개 비용을 확인한다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-notes-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('nonfiction-lock-dialog')), findsNothing);
    expect(find.text('해금 조건'), findsNothing);
    expect(find.byKey(const ValueKey('learning-entry-dialog')), findsOneWidget);
    expect(find.textContaining('탈레스'), findsWidgets);
    expect(find.text('파랑별 9개가 소모됩니다.'), findsOneWidget);
    expect(find.byKey(const ValueKey('nonfiction-notes-topic')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('확인이 열리면 팝업 없이 확인 문제가 열린다', (tester) async {
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: first.id,
      stage: LessonStage.concept,
      stars: 2,
    );
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-check-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('nonfiction-lock-dialog')), findsNothing);
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('별로 열기를 누르면 기존 트리자유이용권 확인 창이 이어진다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-check-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(StudyLockDialog.actionKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('비문학 트리자유이용권'), findsOneWidget);
    expect(
      find.textContaining('만능별 ${StarEconomy.nonfictionTreePassRedCost}개로'),
      findsWidgets,
    );
    expect(find.text('열기'), findsOneWidget);
    expect(find.text('닫기'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
