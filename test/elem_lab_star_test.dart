import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:morpheusmath/core/services/entitlement_sync_codec.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_lab_star.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('학습소 입장료', () {
    test('개념은 하늘 별 5, 연습·드릴·총괄평가는 3', () {
      expect(StarEconomy.elemLabConceptBlueCost, 5);
      expect(StarEconomy.elemLabPracticeBlueCost, 3);
      expect(
        ElemLabStarPolicy.entryCost(
          kind: ElemLabEntryKind.concept,
          treeOwned: false,
          adminBypass: false,
          teacherTools: false,
          alreadyOpened: false,
          firstFree: false,
        ),
        5,
      );
      for (final kind in [
        ElemLabEntryKind.practice,
        ElemLabEntryKind.drill,
        ElemLabEntryKind.finalTest,
      ]) {
        expect(
          ElemLabStarPolicy.entryCost(
            kind: kind,
            treeOwned: false,
            adminBypass: false,
            teacherTools: false,
            alreadyOpened: false,
            firstFree: false,
          ),
          3,
          reason: kind.name,
        );
      }
    });

    test('학습 자유이용권·관리자·학년 앞 2소단원·이미 본 개념·통과한 연습은 0', () {
      const base = (
        treeOwned: false,
        adminBypass: false,
        teacherTools: false,
        alreadyOpened: false,
        firstFree: false,
      );
      int cost({
        ElemLabEntryKind kind = ElemLabEntryKind.concept,
        bool treeOwned = false,
        bool adminBypass = false,
        bool teacherTools = false,
        bool alreadyOpened = false,
        bool firstFree = false,
      }) => ElemLabStarPolicy.entryCost(
        kind: kind,
        treeOwned: treeOwned,
        adminBypass: adminBypass,
        teacherTools: teacherTools,
        alreadyOpened: alreadyOpened,
        firstFree: firstFree,
      );
      expect(cost(treeOwned: true), 0);
      expect(cost(adminBypass: true, kind: ElemLabEntryKind.practice), 0);
      expect(cost(firstFree: true, kind: ElemLabEntryKind.drill), 0);
      expect(cost(alreadyOpened: true), 0);
      expect(cost(kind: ElemLabEntryKind.practice, alreadyOpened: true), 0);
      expect(cost(kind: ElemLabEntryKind.finalTest, alreadyOpened: true), 0);
      // 연산 연습은 통과 기록이 있어도 다시 낼 수 있다(선택 연습).
      expect(cost(kind: ElemLabEntryKind.drill, alreadyOpened: true), 3);
      expect(
        cost(kind: ElemLabEntryKind.practice, teacherTools: true, alreadyOpened: true),
        0,
      );
      expect(
        cost(kind: ElemLabEntryKind.concept, teacherTools: true, alreadyOpened: false),
        5,
      );
      expect(base.treeOwned, isFalse);
    });

    test('초1·중1 앞 두 1순환 소단원이 무료 목록이다', () {
      final g1 = ElemCourses.forGrade(1)!;
      final free1 = ElemLabStarPolicy.firstFreeTreeIds(g1);
      expect(free1, hasLength(2));
      expect(free1[0], g1.unitsForTerm(1).first.trees.first.id);
      expect(ElemLabStarPolicy.isFirstFreeTree(g1, free1[0]), isTrue);
      expect(ElemLabStarPolicy.isFirstFreeTree(g1, g1.units.first.applied.id), isFalse);

      final mid = ElemCourses.forGrade(7)!;
      final freeM = ElemLabStarPolicy.firstFreeTreeIds(mid);
      expect(freeM, hasLength(StarEconomy.freeLessonChapterCount));
      expect(ElemLabStarPolicy.isFirstFreeTree(mid, freeM.last), isTrue);
    });

    test('소단원 학습 자유이용권 만능별은 학년 구간에 따라 20~40', () {
      expect(StarEconomy.elemLabTreePassRedCost(1), 20);
      expect(StarEconomy.elemLabTreePassRedCost(4), 25);
      expect(StarEconomy.elemLabTreePassRedCost(5), 30);
      expect(StarEconomy.elemLabTreePassRedCost(7), 40);
    });
  });

  group('학습 자유이용권 구매', () {
    late SharedPreferences prefs;
    late LessonMasteryStore store;
    late GamificationRepository wallet;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.redStars: 80,
        StorageKeys.blueStars: 20,
        StorageKeys.yellowStars: 30,
        StorageKeys.starsUnifiedMigrated: true,
        StorageKeys.starsTriColorMigrated: true,
      });
      prefs = await SharedPreferences.getInstance();
      store = LessonMasteryStore(prefs);
      wallet = GamificationRepository(prefs);
    });

    test('만능별을 쓰고 같은 트리를 다시 사면 별을 빼지 않는다', () async {
      final before = wallet.redStars;
      final ok = await store.purchaseElemLabTree(
        treeId: '초5-약배-01',
        title: '약수와 배수',
        grade: 5,
        wallet: wallet,
      );
      expect(ok, isTrue);
      expect(store.ownsElemLabTree('초5-약배-01'), isTrue);
      expect(wallet.redStars, before - 30);
      final again = await store.purchaseElemLabTree(
        treeId: '초5-약배-01',
        title: '약수와 배수',
        grade: 5,
        wallet: wallet,
      );
      expect(again, isTrue);
      expect(wallet.redStars, before - 30);
      expect(prefs.getStringList(StorageKeys.elemLabTreeOwnedIds), ['초5-약배-01']);
    });

    test('만능별이 모자라면 이용권이 생기지 않는다', () async {
      await prefs.setInt(StorageKeys.redStars, 2);
      wallet = GamificationRepository(prefs);
      final ok = await store.purchaseElemLabTree(
        treeId: '중1-소인-01',
        title: '소인수분해',
        grade: 7,
        wallet: wallet,
      );
      expect(ok, isFalse);
      expect(store.ownsElemLabTree('중1-소인-01'), isFalse);
    });

    test('개념 별 납부는 진도 키와 다른 목록에 남는다', () async {
      await store.markConceptCharged('초5-약배-01');
      expect(store.conceptCharged('초5-약배-01'), isTrue);
      expect(prefs.getStringList(StorageKeys.elemLabConceptChargedIds), ['초5-약배-01']);
      expect(
        prefs.getKeys().where((k) => k.startsWith('elem_course_v1')),
        isEmpty,
      );
    });
  });

  group('이용권 동기화', () {
    test('elemLabTrees는 합집합이며 계정 격리 키에 들어 있다', () {
      expect(
        EntitlementSyncCodec.mergeElemLabTrees(
          <Object?>['초5-약배-01', ''],
          <Object?>['중1-소인-01', '초5-약배-01'],
        ),
        <String>{'초5-약배-01', '중1-소인-01'},
      );
      expect(
        EntitlementSyncCodec.pendingElemLabTrees(
          local: <Object?>['A', 'B'],
          synced: <Object?>['A'],
        ),
        <String>{'B'},
      );
      expect(
        AccountEntitlementGuard.keys,
        contains(StorageKeys.elemLabTreeOwnedIds),
      );
    });

    test('서버 복원과 동기화 상태 JSON에 소단원 이용권이 실려 있다', () {
      final plan = EntitlementSyncCodec.restorePlan(
        localOwnedByStorageKey: <String, bool>{},
        localHangulPaid: const <String, int>{},
        localDirectUnlocks: const <String>{},
        localElemLabTrees: <String>{'로컬-01'},
        serverData: <String, dynamic>{
          'treePasses': <String, dynamic>{
            'elemLabTrees': <String>['서버-01'],
          },
        },
      );
      expect(plan.elemLabTrees, <String>{'로컬-01', '서버-01'});

      const state = EntitlementSetSyncState(
        hangulPaid: <String, int>{'concept': 3},
        directUnlocks: <String>{'B', 'A'},
        elemLabTrees: <String>{'초5-약배-02', '초5-약배-01'},
      );
      final decoded = EntitlementSyncCodec.decodeSyncState(
        EntitlementSyncCodec.encodeSyncState(state),
      );
      expect(decoded.hangulPaid, state.hangulPaid);
      expect(decoded.directUnlocks, state.directUnlocks);
      expect(decoded.elemLabTrees, state.elemLabTrees);
    });
  });
}
