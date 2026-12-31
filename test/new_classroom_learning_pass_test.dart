// 신규 학습소 파란별·이용권 적용(2026-12-26): 카탈로그 등록 · 가격 · 통합사회 이중 차감 방지.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('신규 학습소 이용권 카탈로그', () {
    setUp(LearningPassSubjects.registerAll);

    test('새 학습소 과목이 모두 등록된다', () {
      for (final id in [
        techHomeMiddlePassId,
        techHomeHighPassId,
        informaticsPassId,
        aiBasicsPassId,
        sailSimPassId,
        castawaySimPassId,
        elementaryEnglishReadingPassId,
        annexHangulPassId,
      ]) {
        expect(LearningPassCatalog.byId(id), isNotNull, reason: id);
      }
    });

    test('가격은 기존 학습소 기준: 초등 하늘 60 · 중등 하늘 80 · 고등 하늘 100', () {
      final mid = LearningPassCatalog.byId(techHomeMiddlePassId)!;
      expect(mid.tier, LearningPassTier.middle);
      expect(mid.universal, isFalse);
      expect(mid.unitPrice, 80);
      expect(mid.starKind, StarKind.blue);
      expect(mid.unitCount, 31);
      expect(mid.fullPassListPrice, 30 * 80);
      expect(mid.freeUnitCount, 1);

      final high = LearningPassCatalog.byId(techHomeHighPassId)!;
      expect(high.tier, LearningPassTier.high);
      expect(high.universal, isFalse);
      expect(high.unitPrice, 100);
      expect(high.starKind, StarKind.blue);
      expect(high.unitCount, 17);

      for (final id in [informaticsPassId, aiBasicsPassId]) {
        final s = LearningPassCatalog.byId(id)!;
        expect(s.unitPrice, 100, reason: id);
        expect(s.starKind, StarKind.blue, reason: id);
        expect(s.freeUnitCount, 1, reason: id);
      }

      for (final id in [elementaryEnglishReadingPassId, annexHangulPassId]) {
        final s = LearningPassCatalog.byId(id)!;
        expect(s.tier, LearningPassTier.elementary, reason: id);
        expect(s.unitPrice, id == elementaryEnglishReadingPassId ? 2 : 60, reason: id);
        expect(s.starKind, StarKind.blue, reason: id);
        expect(s.universal, isFalse, reason: id);
        expect(s.freeUnitCount, 2, reason: id);
      }
      expect(LearningPassCatalog.byId(annexHangulPassId)!.unitCount, 10);
    });

    test('영어 독해만 2별, 무료 2편 제외한 전단원 가격과 구매 ID 유지', () async {
      final ids = ['E1-01', 'E1-02', ...List.generate(216, (i) => 'ER-$i')];
      final s = elementaryEnglishReadingPass(ids);
      expect(s.unitPrice, 2);
      expect(s.starKind, StarKind.blue);
      expect(s.pricedUnitCount, 216);
      expect(s.fullPassListPrice, 430);
      expect(s.fullPassDiscount, 2);
      expect(s.isFreeUnit(ids[0]), isTrue);
      expect(s.isFreeUnit(ids[1]), isTrue);
      expect(s.isFreeUnit(ids[2]), isFalse);
      final prefs = await _prefs({
        StorageKeys.directContentUnlocksV1: [
          LearningPassIds.unit(s.id, ids[2]),
          LearningPassIds.unit(s.id, ids[0]),
        ],
      });
      final store = LearningPassStore(prefs);
      expect(store.ownsUnit(s, ids[2]), isTrue);
      expect(store.ownedUnitCount(s), 1);
      expect(store.fullPassPrice(s), 428);
      expect(store.ownedCredit(s), 2);
      expect(store.canOpen(s, ids[0]), isTrue);
      expect(store.canOpen(s, ids[2]), isTrue);
      expect(LearningPassCatalog.byId(annexHangulPassId)!.unitPrice, 60);
      await store.grantFull(s);
      expect(store.hasFullPass(s), isTrue);
      expect(store.canOpen(s, ids.last), isTrue);
    });

    test('시뮬레이션룸: 중등 하늘별 80, 첫 레벨·1화 무료', () {
      final sail = LearningPassCatalog.byId(sailSimPassId)!;
      expect(sail.unitPrice, 80);
      expect(sail.starKind, StarKind.blue);
      expect(sail.isFreeUnit(sailSimLevelUnit(1)), isTrue);
      expect(sail.isFreeUnit(sailSimLevelUnit(2)), isFalse);
      expect(sail.fullPassListPrice, 3 * 80);

      final castaway = LearningPassCatalog.byId(castawaySimPassId)!;
      expect(castaway.isFreeUnit('castaway_ep1'), isTrue);
      expect(castaway.isFreeUnit('castaway_ep2'), isFalse);
    });

    test('일본어·한자: 중등 하늘별 80, 입문 앞 2단원 · 나머지 앞 1단원 맛보기', () {
      final passes = japanesePasses(
        intro: const {'hira_a': 'あ행', 'hira_ka': 'か행', 'hira_sa': 'さ행'},
        school: const {'school_ja_01': '1과', 'school_ja_02': '2과'},
        kanji: const {'kanji_01': '한자 1', 'kanji_02': '한자 2'},
        jlpt: const {'jlpt_n5_vocab': 'N5 어휘', 'jlpt_n5_grammar': 'N5 문법'},
      );
      LearningPassCatalog.registerAll(passes);
      final intro = LearningPassCatalog.byId(japaneseIntroPassId)!;
      expect(intro.unitPrice, 80);
      expect(intro.starKind, StarKind.blue);
      expect(intro.isFreeUnit('hira_a'), isTrue);
      expect(intro.isFreeUnit('hira_ka'), isTrue);
      expect(intro.isFreeUnit('hira_sa'), isFalse);
      for (final id in [japaneseSchoolPassId, japaneseKanjiPassId, japaneseJlptPassId]) {
        final s = LearningPassCatalog.byId(id)!;
        expect(s.freeUnitCount, 1, reason: id);
        expect(s.isFreeUnit(s.unitIds.first), isTrue, reason: id);
        expect(s.isFreeUnit(s.unitIds[1]), isFalse, reason: id);
      }
    });

    test('역학과 에너지 이용권은 대단원 3개, Ⅰ 맛보기', () {
      expect(eyLearningPassSubject.unitIds.length, 3);
      expect(eyLearningPassSubject.isFreeUnit(eyLearningPassSubject.unitIds.first), isTrue);
      expect(eyLearningPassSubject.unitPrice, 100);
    });
  });

  group('통합사회1·2 이중 차감 방지', () {
    Future<int> conceptCost(SharedPreferences prefs, LessonTrack track, String id) async {
      return lessonEntryPlan(
        store: LessonMasteryStore(prefs),
        track: track,
        levelId: id,
        stage: LessonStage.concept,
      ).cost;
    }

    test('이용권이 없으면 3단원 개념은 하늘별 9', () async {
      final prefs = await _prefs();
      expect(
        await conceptCost(prefs, LessonTrack.socialInt1, 'INT1-03'),
        StarEconomy.blueConceptEntryCost,
      );
    });

    test('새 전단원 이용권을 사면 3단원 이후 개념 입장료가 0', () async {
      final prefs = await _prefs();
      await ContentProgression.addDirectUnlock(
        prefs,
        LearningPassIds.full('social_integrated_reviewed_1'),
      );
      expect(await conceptCost(prefs, LessonTrack.socialInt1, 'INT1-03'), 0);
      expect(await conceptCost(prefs, LessonTrack.socialInt1, 'INT1-05'), 0);
      // 다른 책은 열리지 않는다.
      expect(
        await conceptCost(prefs, LessonTrack.socialInt2, 'INT2-03'),
        StarEconomy.blueConceptEntryCost,
      );
    });

    test('새 단원별 구매는 그 단원만 면제', () async {
      final prefs = await _prefs();
      await ContentProgression.addDirectUnlock(
        prefs,
        LearningPassIds.unit('social_integrated_reviewed_2', 'INT2-04'),
      );
      expect(await conceptCost(prefs, LessonTrack.socialInt2, 'INT2-04'), 0);
      expect(
        await conceptCost(prefs, LessonTrack.socialInt2, 'INT2-03'),
        StarEconomy.blueConceptEntryCost,
      );
    });

    test('예전 bool 트리 이용권도 그대로 면제', () async {
      final prefs = await _prefs({StorageKeys.socialInt2TreeOwned: true});
      expect(await conceptCost(prefs, LessonTrack.socialInt2, 'INT2-03'), 0);
    });

    test('연습 입장료도 새 이용권이면 0', () async {
      final prefs = await _prefs();
      await ContentProgression.addDirectUnlock(
        prefs,
        LearningPassIds.full('social_integrated_reviewed_1'),
      );
      final plan = lessonEntryPlan(
        store: LessonMasteryStore(prefs),
        track: LessonTrack.socialInt1,
        levelId: 'INT1-04',
        stage: LessonStage.practice,
      );
      expect(plan.cost, 0);
    });
  });
}
