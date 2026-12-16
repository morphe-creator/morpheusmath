import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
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

  test('진도 없이 개념과 확인은 열리며 별도 실전문제만 이용권이 필요하다', () {
    expect(notice(second, NonfictionLockTarget.unit), isNull);
    expect(notice(second, NonfictionLockTarget.notes), isNull);
    expect(notice(second, NonfictionLockTarget.check), isNull);
    final info = notice(first, NonfictionLockTarget.passage);
    expect(info?.canOpenWithPass, isTrue);
    expect(info?.message, contains('별도로 제공되는 마지막 실전문제'));
    final overview = NonfictionCatalog.byId('PH-OV-01')!;
    expect(notice(overview, NonfictionLockTarget.passage), isNull);
  });

  Future<void> pumpTree(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    String initialLocation = AppRoutes.nonfictionTraining,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: initialLocation,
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

  testWidgets('비문학 구매창은 배포 안내와 종이 테마를 쓴다', (tester) async {
    await pumpTree(tester);
    await tester.tap(find.byKey(const ValueKey('nonfiction-tree-pass')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final dialog = tester.widget<AlertDialog>(
      find.byKey(const ValueKey('learningPassConfirmation')),
    );
    expect(dialog.backgroundColor, const Color(0xFFFFFBF4));
    expect(
      find.byKey(const ValueKey('learningPassDistributionNotice')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('실전문제 버튼은 이용권이 없을 때 안내를 연다', (tester) async {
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
    expect(find.textContaining('별도로 제공되는 마지막 실전문제'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsNothing,
    );
  });

  testWidgets('실전 딥링크도 이용권을 검사하고 하늘별은 건드리지 않는다', (tester) async {
    final before = wallet.blueStars;
    await pumpTree(
      tester,
      initialLocation: '${AppRoutes.nonfictionQuiz}/PH-AN-01?layer=passage',
    );
    expect(find.textContaining('마지막 실전문제는'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsNothing,
    );
    expect(wallet.blueStars, before);
  });

  testWidgets('이용권이 있으면 실전 딥링크로 문제를 연다', (tester) async {
    await prefs.setBool(StorageKeys.nonfictionTreeOwned, true);
    await pumpTree(
      tester,
      initialLocation: '${AppRoutes.nonfictionQuiz}/PH-AN-01?layer=passage',
    );
    expect(
      find.byKey(const ValueKey('nonfiction-question-pane')),
      findsOneWidget,
    );
    expect(find.textContaining('마지막 실전문제는'), findsNothing);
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

  testWidgets('별로 열기를 누르면 기존 학습 자유이용권 확인 창이 이어진다', (tester) async {
    await pumpTree(tester);
    await tester.tap(
      find.byKey(const ValueKey('nonfiction-launch-passage-PH-AN-01')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(StudyLockDialog.actionKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('비문학 학습 자유이용권'), findsOneWidget);
    expect(
      find.textContaining('만능별 ${StarEconomy.nonfictionTreePassRedCost}개로'),
      findsWidgets,
    );
    expect(find.text('열기'), findsOneWidget);
    expect(find.text('닫기'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
