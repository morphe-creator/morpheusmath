// 학습 자유이용권(2026-12-04): 단원가 · 전단원 1단원 할인 · 기구매 차액 공제 · 기존 키 호환 · 누락 4건 회귀.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/entitlement_sync_codec.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_learning_pass.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:shared_preferences/shared_preferences.dart';

LearningPassSubject _subject({LearningPassTier tier = LearningPassTier.high, int units = 6, int free = 1}) =>
    LearningPassSubject(
      id: 'test_subject',
      title: '시험 과목',
      tier: tier,
      unitIds: [for (var i = 1; i <= units; i++) 'u$i'],
      freeUnitCount: free,
    );

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('단원가 · 전단원가', () {
    test('단원가: 초등 60 · 중등 80 · 고등 100 (하늘별)', () {
      expect(LearningPassTier.elementary.unitBlueCost, 60);
      expect(LearningPassTier.middle.unitBlueCost, 80);
      expect(LearningPassTier.high.unitBlueCost, 100);
      expect(LearningPassPricing.starKind, StarKind.blue);
    });

    test('전단원 = (단원 수 − 1) × 단원가 (6단원: 초 300 · 중 400 · 고 500)', () {
      expect(_subject(tier: LearningPassTier.elementary).fullPassListPrice, 300);
      expect(_subject(tier: LearningPassTier.middle).fullPassListPrice, 400);
      expect(_subject(tier: LearningPassTier.high).fullPassListPrice, 500);
      expect(_subject().fullPassDiscount, 100);
      expect(LearningPassPricing.fullPassListPrice(unitCount: 10, unitPrice: 100), 900);
      expect(LearningPassPricing.fullPassListPrice(unitCount: 1, unitPrice: 100), 100);
      expect(LearningPassPricing.fullPassListPrice(unitCount: 0, unitPrice: 100), 0);
    });

    test('기구매 차액 공제: max(0, 전단원가 − 산 단원 합)', () {
      expect(LearningPassPricing.fullPassPrice(unitCount: 6, unitPrice: 100, ownedUnitCount: 0), 500);
      expect(LearningPassPricing.fullPassPrice(unitCount: 6, unitPrice: 100, ownedUnitCount: 2), 300);
      expect(LearningPassPricing.fullPassPrice(unitCount: 6, unitPrice: 100, ownedUnitCount: 5), 0);
      expect(LearningPassPricing.fullPassPrice(unitCount: 6, unitPrice: 100, ownedUnitCount: 9), 0);
      expect(LearningPassPricing.ownedCredit(unitCount: 6, unitPrice: 100, ownedUnitCount: 9), 500);
    });
  });

  group('저장소: 구매 · 열기', () {
    test('맛보기 1단원은 열리고 2단원은 잠긴다. 이미 시작한 단원은 연다', () async {
      final store = LearningPassStore(await _prefs());
      final s = _subject();
      expect(store.access(s, 'u1'), LearningPassAccess.free);
      expect(store.access(s, 'u2'), LearningPassAccess.locked);
      expect(store.access(s, 'u2', started: true), LearningPassAccess.started);
    });

    test('단원 구매 → 하늘별 100 차감 · 그 단원만 열림 · 공용 해금 id 저장', () async {
      final prefs = await _prefs({StorageKeys.blueStars: 1000});
      final wallet = GamificationRepository(prefs);
      final store = LearningPassStore(prefs);
      final s = _subject();
      expect(await store.buyUnit(s, 'u2', wallet), LearningPassPurchaseResult.purchased);
      expect(wallet.blueStars, 900);
      expect(store.canOpen(s, 'u2'), isTrue);
      expect(store.canOpen(s, 'u3'), isFalse);
      expect(ContentProgression.directUnlockIds(prefs), contains(LearningPassIds.unit('test_subject', 'u2')));
      expect(await store.buyUnit(s, 'u2', wallet), LearningPassPurchaseResult.alreadyOwned);
      expect(await store.buyUnit(s, 'u1', wallet), LearningPassPurchaseResult.alreadyOwned, reason: '맛보기 단원은 사지 않는다');
      expect(wallet.blueStars, 900);
    });

    test('2단원 산 뒤 전단원 = 500 − 200 = 300 · 산 뒤 모든 단원 열림', () async {
      final prefs = await _prefs({StorageKeys.blueStars: 1000});
      final wallet = GamificationRepository(prefs);
      final store = LearningPassStore(prefs);
      final s = _subject();
      await store.buyUnit(s, 'u2', wallet);
      await store.buyUnit(s, 'u3', wallet);
      expect(wallet.blueStars, 800);
      expect(store.fullPassPrice(s), 300);
      expect(store.ownedCredit(s), 200);
      expect(await store.buyFull(s, wallet), LearningPassPurchaseResult.purchased);
      expect(wallet.blueStars, 500);
      for (final u in s.unitIds) {
        expect(store.canOpen(s, u), isTrue, reason: u);
      }
      expect(await store.buyFull(s, wallet), LearningPassPurchaseResult.alreadyOwned);
    });

    test('5단원을 이미 샀으면 전단원은 0개로 열린다', () async {
      final prefs = await _prefs({StorageKeys.blueStars: 1000});
      final wallet = GamificationRepository(prefs);
      final store = LearningPassStore(prefs);
      final s = _subject();
      for (final u in ['u2', 'u3', 'u4', 'u5', 'u6']) {
        await store.buyUnit(s, u, wallet);
      }
      expect(wallet.blueStars, 500);
      expect(store.fullPassPrice(s), 0);
      expect(await store.buyFull(s, wallet), LearningPassPurchaseResult.purchased);
      expect(wallet.blueStars, 500);
    });

    test('하늘별이 모자라면 사지 않고 별도 그대로', () async {
      final prefs = await _prefs({StorageKeys.blueStars: 50});
      final wallet = GamificationRepository(prefs);
      final store = LearningPassStore(prefs);
      expect(await store.buyUnit(_subject(), 'u2', wallet), LearningPassPurchaseResult.notEnoughStars);
      expect(await store.buyFull(_subject(), wallet), LearningPassPurchaseResult.notEnoughStars);
      expect(wallet.blueStars, 50);
      expect(ContentProgression.directUnlockIds(prefs), isEmpty);
    });
  });

  group('기존 키 호환 · 동기화', () {
    test('기존 트리 이용권 저장 키 · 서버 필드 이름은 그대로다', () {
      const legacy = {
        StorageKeys.socialInt1TreeOwned: 'socialInt1',
        StorageKeys.socialInt2TreeOwned: 'socialInt2',
        StorageKeys.historyWorldTreeOwned: 'historyWorld',
        StorageKeys.historyFoundationTreeOwned: 'historyFoundation',
        StorageKeys.historyStandardTreeOwned: 'historyStandard',
        StorageKeys.nonfictionTreeOwned: 'nonfiction',
        StorageKeys.englishGrammarCoreTreeOwned: 'englishGrammarCore',
        StorageKeys.koreanVocabTreeHigh3Owned: 'koreanVocabHigh3',
      };
      for (final e in legacy.entries) {
        expect(EntitlementSyncCodec.boolFieldByStorageKey[e.key], e.value, reason: e.key);
      }
      expect(StorageKeys.socialInt1TreeOwned, 'social_int1_tree_owned');
      expect(StorageKeys.nonfictionTreeOwned, 'nonfiction_tree_owned');
      expect(StorageKeys.historyStandardTreeOwned, 'history_standard_tree_owned');
      // 기존 만능별 가격도 그대로 둔다.
      expect(StarEconomy.socialTreePassRedCost, 500);
      expect(StarEconomy.historyStandardTreeRedCost, 700);
    });

    test('중등 국어문법 키가 동기화 · 계정 격리 목록에 들어 있다', () {
      expect(StorageKeys.koreanGrammarMiddleTreeOwned, 'korean_grammar_middle_tree_owned');
      expect(EntitlementSyncCodec.boolFieldByStorageKey[StorageKeys.koreanGrammarMiddleTreeOwned], 'koreanGrammarMiddle');
      expect(AccountEntitlementGuard.keys, contains(StorageKeys.koreanGrammarMiddleTreeOwned));
      expect(AccountEntitlementGuard.keys, contains(StorageKeys.directContentUnlocksV1));
    });

    test('학습 자유이용권 id는 직접 해금 동기화(업로드 · 복원)에 그대로 실린다', () {
      final id = LearningPassIds.unit('high_soc_v2.tongsa', '통사1-02');
      final full = LearningPassIds.full('elem_sci_g3');
      expect(EntitlementSyncCodec.pendingDirectUnlocks(local: [id, full], synced: const []), {id, full});
      final plan = EntitlementSyncCodec.restorePlan(
        localOwnedByStorageKey: const {},
        localHangulPaid: const {},
        localDirectUnlocks: const {},
        serverData: {
          'directUnlocks': [id, full],
          'treePasses': {'koreanGrammarMiddle': true},
        },
      );
      expect(plan.directUnlocks, containsAll([id, full]));
      expect(plan.ownedByStorageKey[StorageKeys.koreanGrammarMiddleTreeOwned], isTrue);
    });

    test('계정 전환 시 학습 자유이용권도 계정별로 보관 · 복원된다', () async {
      final prefs = await _prefs();
      await AccountEntitlementGuard.bindTo(prefs, 'A');
      await LearningPassStore(prefs).grantFull(_subject());
      await AccountEntitlementGuard.bindTo(prefs, 'B');
      expect(LearningPassStore(prefs).hasFullPass(_subject()), isFalse);
      await AccountEntitlementGuard.bindTo(prefs, 'A');
      expect(LearningPassStore(prefs).hasFullPass(_subject()), isTrue);
    });
  });

  group('누락 4건 회귀', () {
    test('① 비문학 · 철학 단계별 독해 이용권 구매 뒤 계정 동기화(pushTreePasses)를 부른다', () {
      for (final path in [
        'lib/features/nonfiction/presentation/nonfiction_training_screen.dart',
        'lib/features/staged_reading/presentation/staged_reading_pass.dart',
      ]) {
        final src = File(path).readAsStringSync();
        expect(src, contains('pushTreePasses()'), reason: path);
        expect(src, contains('showStarShortageSheet('), reason: '$path 만능별 부족 시 충전 창');
      }
    });

    test('② 별 부족 화면 5곳(비문학 2 · 통합사회 3)에 공용 충전 · 교환 버튼이 있다', () {
      for (final path in [
        'lib/features/nonfiction/presentation/nonfiction_quiz_screen.dart',
        'lib/features/nonfiction/presentation/nonfiction_notes_screen.dart',
        'lib/features/social/presentation/social_integrated_notes_screen.dart',
        'lib/features/social/presentation/social_integrated_quiz_screen.dart',
        'lib/features/social/presentation/social_assessment_dialog.dart',
      ]) {
        expect(File(path).readAsStringSync(), contains('StarRechargeEntryButton('), reason: path);
      }
    });

    test('③ 중등 국어문법: 이용권이 있으면 3단원 이상 입장 요금이 0', () async {
      final prefs = await _prefs();
      final store = LessonMasteryStore(prefs);
      final level = KoreanGrammarForest.allLevels.firstWhere((l) => l.unitIndex >= 3);
      final before = lessonEntryPlan(store: store, track: LessonTrack.koreanGrammar, levelId: level.id, stage: LessonStage.concept);
      expect(before.cost, greaterThan(0));
      expect(store.ownsSocialTree(LessonTrack.koreanGrammar, levelId: level.id), isFalse);
      await store.markKoreanGrammarMiddleOwned();
      expect(prefs.getBool(StorageKeys.koreanGrammarMiddleTreeOwned), isTrue);
      expect(store.koreanGrammarMiddleOwned, isTrue);
      final after = lessonEntryPlan(store: store, track: LessonTrack.koreanGrammar, levelId: level.id, stage: LessonStage.concept);
      expect(after.cost, 0);
    });

    test('③ 예전 bool 키만 있어도(서버 복원) 국어문법 이용권으로 본다', () async {
      final prefs = await _prefs({StorageKeys.koreanGrammarMiddleTreeOwned: true});
      expect(LessonMasteryStore(prefs).koreanGrammarMiddleOwned, isTrue);
      final s = koreanGrammarMiddlePassSubject();
      expect(s.tier, LearningPassTier.middle);
      expect(s.freeUnitCount, 2);
      expect(s.fullPassListPrice, (s.unitCount - 1) * 80);
    });

    test('④ 고등 사회 10과목 67단원이 모두 고등(100) 규격으로 등록된다', () {
      final subs = [for (final s in highSocV2Subjects) LearningPassSubjects.highSocialV2(s)];
      expect(subs.length, 10);
      expect(subs.fold<int>(0, (a, s) => a + s.unitCount), highSocV2AllUnits.length);
      expect(highSocV2AllUnits.length, 67);
      for (final s in subs) {
        expect(s.tier, LearningPassTier.high);
        expect(s.fullPassListPrice, (s.unitCount - 1) * 100, reason: s.id);
      }
    });

    test('전체 카탈로그: 과학 · 사회 · 국어문법 과목 id가 겹치지 않고 단원이 있다', () {
      final all = LearningPassSubjects.all();
      expect(all.map((e) => e.id).toSet().length, all.length);
      for (final s in all) {
        expect(s.unitIds, isNotEmpty, reason: s.id);
        expect(s.unitIds.toSet().length, s.unitIds.length, reason: s.id);
      }
      final ids = all.map((e) => e.id).toSet();
      for (final want in ['elem_sci_g3', 'mid_sci_v2_g1', 'high_int_sci_g1', 'elem_soc_g3', 'mid_soc_c1', 'high_soc_v2.tongsa', 'korean_grammar_mid']) {
        expect(ids, contains(want));
      }
      LearningPassSubjects.registerAll();
      expect(LearningPassCatalog.byId('high_soc_v2.korhist')?.unitCount, 6);
    });

    test('용어: 화면 이름은 「학습 자유이용권」', () {
      expect(LearningPassLabels.name, '학습 자유이용권');
      expect(NonfictionLabels.treePass, contains('학습 자유이용권'));
      expect(NonfictionLabels.treePass, isNot(contains('트리')));
    });
  });

  group('화면', () {
    Future<SharedPreferences> pump(WidgetTester tester, Widget child, {int blue = 1000}) async {
      final prefs = await _prefs({StorageKeys.blueStars: blue});
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(home: Scaffold(body: child)),
      ));
      await tester.pumpAndSettle();
      return prefs;
    }

    testWidgets('잠긴 단원 → 구매 창 → 이 단원만 열기(100) → 열림', (tester) async {
      bool? opened;
      final s = _subject();
      final prefs = await pump(
        tester,
        Builder(builder: (context) => TextButton(
          onPressed: () async => opened = await ensureLearningPassUnit(context, subject: s, unitId: 'u2'),
          child: const Text('열기'),
        )),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('learningPassSheet')), findsOneWidget);
      expect(find.textContaining('하늘 별 100개'), findsWidgets);
      expect(find.textContaining('하늘 별 500개'), findsWidgets, reason: '전단원 500');
      await tester.tap(find.byKey(const ValueKey('lpBuyUnit')));
      await tester.pumpAndSettle();
      expect(opened, isTrue);
      expect(prefs.getInt(StorageKeys.blueStars), 900);
      expect(LearningPassStore(prefs).boughtUnit(s, 'u2'), isTrue);
    });

    testWidgets('맛보기 단원은 창 없이 바로 열린다 · 닫기는 열지 않는다', (tester) async {
      final results = <bool>[];
      final s = _subject();
      await pump(
        tester,
        Builder(builder: (context) => Column(children: [
          TextButton(onPressed: () async => results.add(await ensureLearningPassUnit(context, subject: s, unitId: 'u1')), child: const Text('1')),
          TextButton(onPressed: () async => results.add(await ensureLearningPassUnit(context, subject: s, unitId: 'u3')), child: const Text('3')),
        ])),
      );
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('learningPassSheet')), findsNothing);
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lpClose')));
      await tester.pumpAndSettle();
      expect(results, [true, false]);
    });

    testWidgets('머리띠 버튼 → 전단원 구매(기구매 공제) → 이용 중 표시', (tester) async {
      final s = _subject();
      final prefs = await pump(tester, LearningPassChip(subject: s));
      await LearningPassStore(prefs).grantUnit(s, 'u2');
      await tester.tap(find.byKey(const ValueKey('learningPassChip_test_subject')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lpFullBreakdown')), findsOneWidget);
      expect(find.textContaining('이미 산 1단원 공제 −100개'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lpBuyFull')));
      await tester.pumpAndSettle();
      expect(prefs.getInt(StorageKeys.blueStars), 600);
      expect(find.text('이용권 이용 중'), findsOneWidget);
    });

    testWidgets('② 별 부족 화면의 공용 충전 · 교환 버튼', (tester) async {
      await pump(tester, const StarRechargeEntryButton(kind: StarKind.blue, needed: 9));
      expect(find.byKey(const ValueKey('star-recharge-entry')), findsOneWidget);
      expect(find.text('하늘 별 충전 · 교환하기'), findsOneWidget);
    });

    testWidgets('② ProviderScope 가 없으면 버튼을 그리지 않는다(옛 화면 안전)', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StarRechargeEntryButton(kind: StarKind.blue, needed: 9))));
      expect(find.byKey(const ValueKey('star-recharge-entry')), findsNothing);
    });
  });
}
