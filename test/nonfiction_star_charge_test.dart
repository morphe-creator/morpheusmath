import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_progress.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_notes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late LessonMasteryStore store;
  late GamificationRepository wallet;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = LessonMasteryStore(prefs);
    wallet = GamificationRepository(prefs);
  });

  Future<void> fillBlue(int amount) async {
    final need = amount - wallet.blueStars;
    if (need > 0) {
      await wallet.addStars(
        StarKind.blue,
        need,
        category: StarLedgerCategory.gift,
        labelKo: '테스트 지급',
      );
    }
  }

  test('고등 비문학 개념 학습은 첫 단원부터 9개이고 문제 비용은 기존 정책이다', () {
    final free = NonfictionCatalog.byId('PH-AN-01')!;
    final paid = NonfictionCatalog.byId('PH-AN-03')!;
    final overview = NonfictionCatalog.byId('PH-OV-01')!;

    expect(NonfictionCatalog.chapterNumber(free.id), 1);
    expect(NonfictionCatalog.chapterNumber(paid.id), 3);
    expect(NonfictionCatalog.chapterNumber(overview.id), 27);

    expect(
      NonfictionProgress.entryPlan(store, free, LessonStage.concept).cost,
      StarEconomy.nonfictionHighBlueCost,
    );
    expect(
      NonfictionProgress.entryPlan(store, free, LessonStage.practice).cost,
      0,
    );
    expect(NonfictionProgress.entryPlan(store, free, LessonStage.exam).cost, 0);

    expect(
      NonfictionProgress.entryPlan(store, paid, LessonStage.concept).cost,
      StarEconomy.blueConceptEntryCost,
    );
    expect(
      NonfictionProgress.entryPlan(store, paid, LessonStage.practice).cost,
      StarEconomy.bluePracticeEntryCost,
    );
    expect(NonfictionProgress.entryPlan(store, paid, LessonStage.exam).cost, 0);
    expect(
      NonfictionProgress.entryPlan(store, overview, LessonStage.exam).cost,
      0,
    );
  });

  test('개념 별 3이면 재입장 면제, 이용권이 있으면 모든 단계가 0이다', () async {
    final paid = NonfictionCatalog.byId('PH-AN-03')!;
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: paid.id,
      stage: LessonStage.concept,
      stars: 3,
    );
    expect(
      NonfictionProgress.entryPlan(store, paid, LessonStage.concept).cost,
      0,
    );

    await prefs.setBool(StorageKeys.nonfictionTreeOwned, true);
    store = LessonMasteryStore(prefs);
    final other = NonfictionCatalog.byId('PH-MO-04')!;
    expect(
      NonfictionProgress.entryPlan(store, other, LessonStage.concept).cost,
      0,
    );
    expect(
      NonfictionProgress.entryPlan(store, other, LessonStage.practice).cost,
      0,
    );
  });

  test('개념 별 2개 전에는 확인(연습)이 열리지 않고, 확인 별 2개 전에는 실전이 열리지 않는다', () async {
    final unit = NonfictionCatalog.byId('PH-AN-01')!;
    expect(NonfictionProgress.checkOpen(store, unit), isFalse);
    expect(NonfictionProgress.passageOpen(store, unit), isFalse);

    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: unit.id,
      stage: LessonStage.concept,
      stars: 1,
    );
    expect(NonfictionProgress.checkOpen(store, unit), isFalse);

    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: unit.id,
      stage: LessonStage.concept,
      stars: 2,
    );
    expect(NonfictionProgress.checkOpen(store, unit), isTrue);
    expect(NonfictionProgress.passageOpen(store, unit), isFalse);

    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: unit.id,
      stage: LessonStage.practice,
      stars: 2,
    );
    expect(NonfictionProgress.passageOpen(store, unit), isTrue);
  });

  test('개념 입장 요금을 쓰면 별 장부에 비문학 학습으로 기록된다', () async {
    final unit = NonfictionCatalog.byId('PH-AN-03')!;
    await fillBlue(StarEconomy.blueConceptEntryCost);
    final before = wallet.blueStars;
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: LessonTrack.nonfiction,
      levelId: unit.id,
      stage: LessonStage.concept,
      category: NonfictionProgress.ledgerCategory,
      labelKo: NonfictionProgress.ledgerLabelKo,
    );
    expect(ok, isTrue);
    expect(wallet.blueStars, before - StarEconomy.blueConceptEntryCost);
    final spent = wallet.readLedgerEntries().where((e) => e.delta < 0);
    expect(spent, isNotEmpty);
    final last = spent.last;
    expect(last.category, StarLedgerCategory.nonfictionLesson);
    expect(last.labelKo, '비문학 학습');
    expect(last.kind, StarKind.blue);
    expect(last.delta, -StarEconomy.blueConceptEntryCost);
  });

  test('하늘별이 모자라면 개념 입장에 실패하고 장부에 쓰지 않는다', () async {
    final unit = NonfictionCatalog.byId('PH-AN-03')!;
    expect(wallet.blueStars, lessThan(StarEconomy.blueConceptEntryCost));
    final before = wallet.blueStars;
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: LessonTrack.nonfiction,
      levelId: unit.id,
      stage: LessonStage.concept,
      category: NonfictionProgress.ledgerCategory,
      labelKo: NonfictionProgress.ledgerLabelKo,
    );
    expect(ok, isFalse);
    expect(wallet.blueStars, before);
    expect(
      wallet.readLedgerEntries().where(
        (e) => e.category == StarLedgerCategory.nonfictionLesson,
      ),
      isEmpty,
    );
  });

  testWidgets('3단원 개념 노트는 별이 모자라면 막고, 충분하면 차감 안내를 보여 준다', (tester) async {
    await fillBlue(StarEconomy.blueConceptEntryCost);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: NonfictionNotesScreen(unitId: 'PH-AN-03'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const ValueKey('learning-entry-dialog')), findsOneWidget);
    expect(find.text('파랑별 9개가 소모됩니다.'), findsOneWidget);
    final enter = find.byKey(const ValueKey('learning-entry-confirm'));
    expect(tester.getSize(enter).width, lessThanOrEqualTo(112));
    final enterButton = tester.widget<FilledButton>(enter);
    final background = enterButton.style?.backgroundColor?.resolve({});
    final foreground = enterButton.style?.foregroundColor?.resolve({});
    expect(background, isNot(equals(foreground)));
    await tester.tap(enter);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('social-entry-notice')), findsOneWidget);
    expect(
      find.textContaining('하늘별 ${StarEconomy.blueConceptEntryCost}개가 차감됩니다'),
      findsOneWidget,
    );
    final spent = GamificationRepository(
      prefs,
    ).readLedgerEntries().where((e) => e.delta < 0);
    expect(spent.last.category, StarLedgerCategory.nonfictionLesson);
    expect(spent.last.labelKo, '비문학 학습');
    expect(tester.takeException(), isNull);
  });

  testWidgets('3단원 개념 노트는 하늘별이 모자라면 안내만 보여 준다', (tester) async {
    expect(wallet.blueStars, lessThan(StarEconomy.blueConceptEntryCost));
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: NonfictionNotesScreen(unitId: 'PH-AN-03'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('파랑별 9개가 소모됩니다.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('learning-entry-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nonfiction-notes-gate')), findsOneWidget);
    expect(
      find.textContaining('하늘 별 ${StarEconomy.blueConceptEntryCost}개가 필요해요'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('nonfiction-notes-topic')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
