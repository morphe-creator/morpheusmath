import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String paidLevelId(String prefix) {
    final seen = <int>{};
    for (final level in HistoryForest.allLevels) {
      if (!level.id.startsWith(prefix)) continue;
      if (seen.add(level.unitIndex) && seen.length == 3) {
        return level.id;
      }
    }
    fail('$prefix 유료 단원을 찾지 못했습니다.');
  }

  Map<String, Object> walletInit(int red) => <String, Object>{
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
  };

  test('한국사 이용권 가격은 중등 500, 고등 700이고 세계사는 500 그대로다', () {
    expect(StarEconomy.historyFoundationTreeRedCost, 500);
    expect(StarEconomy.historyStandardTreeRedCost, 700);
    expect(StarEconomy.curriculumTreePassRedCost, 500);
    expect(StarEconomy.socialTreePassRedCost, 500);
  });

  test('처음 두 단원은 무료이고, 이용권이 있으면 그 트리만 하늘별이 면제된다', () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final store = LessonMasteryStore(prefs);
    final midPaid = paidLevelId('HST2-');
    final highPaid = paidLevelId('HST1-');
    expect(lessonChapterNumber(LessonTrack.history, midPaid), greaterThan(2));
    expect(lessonChapterNumber(LessonTrack.history, highPaid), greaterThan(2));

    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: midPaid,
        stage: LessonStage.concept,
      ).cost,
      StarEconomy.blueConceptEntryCost,
    );
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: midPaid,
        stage: LessonStage.practice,
      ).cost,
      StarEconomy.bluePracticeEntryCost,
    );
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: highPaid,
        stage: LessonStage.concept,
      ).cost,
      StarEconomy.blueConceptEntryCost,
    );

    await prefs.setBool(StorageKeys.historyFoundationTreeOwned, true);
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: midPaid,
        stage: LessonStage.concept,
      ).cost,
      0,
    );
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: midPaid,
        stage: LessonStage.practice,
      ).cost,
      0,
    );
    // 중등 이용권은 고등한국사 입장료를 면제하지 않는다.
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: highPaid,
        stage: LessonStage.concept,
      ).cost,
      StarEconomy.blueConceptEntryCost,
    );

    await prefs.setBool(StorageKeys.historyStandardTreeOwned, true);
    expect(
      lessonEntryPlan(
        store: store,
        track: LessonTrack.history,
        levelId: highPaid,
        stage: LessonStage.concept,
      ).cost,
      0,
    );
  });

  test('만능별 500개로 중등한국사 학습 자유이용권을 열고, 모자라면 열지 않는다', () async {
    SharedPreferences.setMockInitialValues(walletInit(499));
    final prefs = await SharedPreferences.getInstance();
    final wallet = GamificationRepository(prefs);
    final store = LessonMasteryStore(prefs);

    expect(store.ownsHistoryTree(HistoryTree.foundation), isFalse);
    expect(
      store.ownsSocialTree(LessonTrack.history, levelId: 'HST2-111-01-T'),
      isFalse,
    );
    expect(
      await store.purchaseHistoryTree(HistoryTree.foundation, wallet),
      isFalse,
    );
    expect(wallet.redStars, 499);
    expect(store.historyFoundationOwned, isFalse);

    await wallet.addStars(StarKind.red, 1);
    expect(
      await store.purchaseHistoryTree(HistoryTree.foundation, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
    expect(prefs.getBool(StorageKeys.historyFoundationTreeOwned), isTrue);
    expect(store.ownsHistoryTree(HistoryTree.foundation), isTrue);
    expect(
      store.ownsSocialTree(LessonTrack.history, levelId: 'HST2-111-01-T'),
      isTrue,
    );
    expect(
      store.ownsSocialTree(LessonTrack.history, levelId: 'HST1-111-01-T'),
      isFalse,
    );
    expect(store.ownsSocialTree(LessonTrack.historyWorld), isFalse);
    expect(store.ownsSocialTree(LessonTrack.socialInt1), isFalse);
    expect(
      await store.purchaseHistoryTree(HistoryTree.foundation, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
  });

  test('만능별 700개로 고등한국사 학습 자유이용권을 열고, 모자라면 열지 않는다', () async {
    SharedPreferences.setMockInitialValues(walletInit(699));
    final prefs = await SharedPreferences.getInstance();
    final wallet = GamificationRepository(prefs);
    final store = LessonMasteryStore(prefs);

    expect(
      await store.purchaseHistoryTree(HistoryTree.standard, wallet),
      isFalse,
    );
    expect(wallet.redStars, 699);
    expect(store.historyStandardOwned, isFalse);

    await wallet.addStars(StarKind.red, 1);
    expect(
      await store.purchaseHistoryTree(HistoryTree.standard, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
    expect(prefs.getBool(StorageKeys.historyStandardTreeOwned), isTrue);
    expect(store.ownsHistoryTree(HistoryTree.standard), isTrue);
    expect(
      store.ownsSocialTree(LessonTrack.history, levelId: 'HST1-111-01-T'),
      isTrue,
    );
    expect(
      store.ownsSocialTree(LessonTrack.history, levelId: 'HST2-111-01-T'),
      isFalse,
    );
    expect(store.ownsHistoryTree(HistoryTree.foundation), isFalse);
    expect(store.ownsSocialTree(LessonTrack.historyWorld), isFalse);
    expect(
      await store.purchaseHistoryTree(HistoryTree.standard, wallet),
      isTrue,
    );
    expect(wallet.redStars, 0);
  });
}