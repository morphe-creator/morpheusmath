import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const field = 'philosophy';

  group('StagedReadingAdaptive constants', () {
    test('기준값이 시안과 같다', () {
      expect(StagedReadingAdaptive.highAccuracy, 0.80);
      expect(StagedReadingAdaptive.midAccuracy, 0.60);
      expect(StagedReadingAdaptive.foundationAccuracy, 0.40);
      expect(StagedReadingAdaptive.denseFrontUnitCount, 4);
      expect(StagedReadingAdaptive.reviewAfterConsecutiveLowStars, 2);
      expect(StagedReadingAdaptive.recoverStarThreshold, 2);
      expect(StagedReadingAdaptive.curiosityStages, {1, 2, 3});
    });

    test('정답률 계산', () {
      expect(
        StagedReadingAdaptive.accuracy(correct: 8, total: 10),
        0.8,
      );
      expect(
        StagedReadingAdaptive.accuracy(correct: 0, total: 0),
        0,
      );
    });
  });

  group('placementFromDiagnostic', () {
    StagedReadingPlacement? place({
      required LearnerGradeChoice grade,
      required int correct,
      required int total,
    }) {
      return StagedReadingAdaptivePlanner.placementFromDiagnostic(
        grade: grade,
        nonfictionCorrect: correct,
        nonfictionTotal: total,
        field: field,
      );
    }

    void expectPlace({
      required LearnerGradeChoice grade,
      required int correct,
      required int total,
      required int startStage,
      required StagedReadingPace pace,
    }) {
      final got = place(grade: grade, correct: correct, total: total);
      expect(got, isNotNull, reason: '$grade $correct/$total');
      expect(got!.startStage, startStage, reason: '$grade $correct/$total');
      expect(got.pace, pace, reason: '$grade $correct/$total');
      expect(got.startUnitNumber, 1);
      expect(got.field, field);
    }

    test('초1·2는 항상 1단계에서 시작하고 속도만 달라진다', () {
      expectPlace(
        grade: LearnerGradeChoice.e1,
        correct: 8,
        total: 10,
        startStage: 1,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.e2,
        correct: 6,
        total: 10,
        startStage: 1,
        pace: StagedReadingPace.denseFront,
      );
      expectPlace(
        grade: LearnerGradeChoice.e1,
        correct: 5,
        total: 10,
        startStage: 1,
        pace: StagedReadingPace.recoverLower,
      );
    });

    test('초3·4는 높은 단계·낮은 단계·한 단계 아래로 나뉜다', () {
      expectPlace(
        grade: LearnerGradeChoice.e3,
        correct: 8,
        total: 10,
        startStage: 3,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.e4,
        correct: 7,
        total: 10,
        startStage: 2,
        pace: StagedReadingPace.denseFront,
      );
      expectPlace(
        grade: LearnerGradeChoice.e4,
        correct: 5,
        total: 10,
        startStage: 1,
        pace: StagedReadingPace.recoverLower,
      );
    });

    test('초5·6도 같은 규칙이다', () {
      expectPlace(
        grade: LearnerGradeChoice.e5,
        correct: 4,
        total: 5,
        startStage: 5,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.e6,
        correct: 3,
        total: 5,
        startStage: 4,
        pace: StagedReadingPace.denseFront,
      );
      expectPlace(
        grade: LearnerGradeChoice.e6,
        correct: 2,
        total: 5,
        startStage: 3,
        pace: StagedReadingPace.recoverLower,
      );
    });

    test('중1·중2·3도 같은 규칙이다', () {
      expectPlace(
        grade: LearnerGradeChoice.m1,
        correct: 5,
        total: 6,
        startStage: 6,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.m1,
        correct: 4,
        total: 6,
        startStage: 6,
        pace: StagedReadingPace.denseFront,
      );
      expectPlace(
        grade: LearnerGradeChoice.m1,
        correct: 3,
        total: 6,
        startStage: 5,
        pace: StagedReadingPace.recoverLower,
      );
      expectPlace(
        grade: LearnerGradeChoice.m2,
        correct: 8,
        total: 10,
        startStage: 7,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.m3,
        correct: 6,
        total: 10,
        startStage: 7,
        pace: StagedReadingPace.denseFront,
      );
      expectPlace(
        grade: LearnerGradeChoice.m3,
        correct: 5,
        total: 10,
        startStage: 6,
        pace: StagedReadingPace.recoverLower,
      );
    });

    test('경계값 80%와 60%를 지킨다', () {
      expectPlace(
        grade: LearnerGradeChoice.e4,
        correct: 8,
        total: 10,
        startStage: 3,
        pace: StagedReadingPace.steady,
      );
      expectPlace(
        grade: LearnerGradeChoice.e4,
        correct: 6,
        total: 10,
        startStage: 2,
        pace: StagedReadingPace.denseFront,
      );
    });

    test('고등과 학년 없음은 출발점을 정하지 않는다', () {
      expect(
        place(grade: LearnerGradeChoice.h1, correct: 8, total: 10),
        isNull,
      );
      expect(
        place(grade: LearnerGradeChoice.none, correct: 8, total: 10),
        isNull,
      );
    });

    test('JSON으로 저장했다가 그대로 돌아온다', () {
      final original = place(
        grade: LearnerGradeChoice.e4,
        correct: 7,
        total: 10,
      )!;
      final restored = StagedReadingPlacement.fromJson(original.toJson());
      expect(restored, isNotNull);
      expect(restored!.field, original.field);
      expect(restored.startStage, original.startStage);
      expect(restored.startUnitNumber, original.startUnitNumber);
      expect(restored.pace, original.pace);
    });

    test('학생에게 보이는 안내에는 내부 코드가 없다', () {
      final placement = place(
        grade: LearnerGradeChoice.e3,
        correct: 8,
        total: 10,
      )!;
      expect(placement.studentStartLabel, contains('3단계'));
      expect(placement.studentStartLabel, isNot(contains('SR-')));
      expect(placement.studentPaceHint, isNot(contains('philosophy')));
      expect(placement.studentPaceHint, isNot(contains('recoverLower')));
    });
  });

  group('sequential and cue', () {
    late List<StagedReadingUnit> stage1;
    late List<StagedReadingUnit> stage2;
    late List<StagedReadingUnit> exams1;

    setUpAll(() {
      stage1 = StagedReadingCatalog.regularUnits(field, 1);
      stage2 = StagedReadingCatalog.regularUnits(field, 2);
      exams1 = StagedReadingCatalog.exams(field, 1);
    });

    test('카탈로그에 1·2단계 단원과 평가가 있다', () {
      expect(stage1, isNotEmpty);
      expect(stage2, isNotEmpty);
      expect(exams1, isNotEmpty);
    });

    test('같은 단계 단원을 순서대로 이은 뒤 평가, 다음 단계로 간다', () {
      if (stage1.length < 2) return;
      final mid = StagedReadingAdaptivePlanner.sequentialNext(stage1.first);
      expect(mid?.id, stage1[1].id);
      final afterLast =
          StagedReadingAdaptivePlanner.sequentialNext(stage1.last);
      expect(afterLast?.id, exams1.first.id);
      final afterExam = StagedReadingAdaptivePlanner.sequentialNext(
        exams1.last,
      );
      expect(afterExam?.id, stage2.first.id);
    });

    test('별 2개 이상이면 다음 단원으로 간다', () {
      if (stage1.length < 2) return;
      final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
        current: stage1.first,
        stars: 3,
        recentStarsIncludingCurrent: const [3],
      );
      expect(cue.kind, StagedReadingCueKind.next);
      expect(cue.unit.id, stage1[1].id);
      expect(cue.studentMessage, isNot(contains('SR-')));
    });

    test('별 1개 한 번은 같은 단원을 다시 본다', () {
      final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
        current: stage1.first,
        stars: 1,
        recentStarsIncludingCurrent: const [1],
      );
      expect(cue.kind, StagedReadingCueKind.reviewSame);
      expect(cue.unit.id, stage1.first.id);
    });

    test('별 1개가 두 번 연속이면 바로 앞 단원을 끼워 넣는다', () {
      if (stage1.length < 2) return;
      final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
        current: stage1[1],
        stars: 1,
        recentStarsIncludingCurrent: const [3, 1, 1],
      );
      expect(cue.kind, StagedReadingCueKind.insertPrevious);
      expect(cue.unit.id, stage1.first.id);
    });

    test('별 0개면 한 단계 아래 가까운 단원을 끼워 넣는다', () {
      if (stage2.isEmpty || stage1.isEmpty) return;
      final current = stage2.first;
      final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
        current: current,
        stars: 0,
        recentStarsIncludingCurrent: const [0],
      );
      expect(cue.kind, StagedReadingCueKind.insertLower);
      expect(cue.unit.stage, lessThan(current.stage));
      expect(cue.unit.field, field);
    });

    test('마지막 단계의 마지막 평가를 마치면 단계를 건너뛰지 않는다', () {
      final exams7 = StagedReadingCatalog.exams(field, 7);
      expect(exams7, isNotEmpty);
      expect(StagedReadingAdaptivePlanner.sequentialNext(exams7.last), isNull);
      final cue = StagedReadingAdaptivePlanner.cueAfterQuiz(
        current: exams7.last,
        stars: 3,
        recentStarsIncludingCurrent: const [3],
      );
      expect(cue.kind, StagedReadingCueKind.reviewSame);
      expect(cue.unit.id, exams7.last.id);
    });

    test('다음 이야기 예고는 1~3단계에서 제목을 가릴 수 있다', () {
      if (stage1.length < 2) return;
      final hidden = StagedReadingAdaptivePlanner.nextStoryTeaser(
        stage1[1],
        hideTitle: true,
      );
      final shown = StagedReadingAdaptivePlanner.nextStoryTeaser(
        stage1[1],
        hideTitle: false,
      );
      expect(hidden, contains('궁금한 질문'));
      expect(hidden, isNot(contains(stage1[1].displayTitle)));
      expect(shown, contains(stage1[1].displayTitle));
      expect(hidden, isNot(contains('SR-')));
    });
  });

  group('StagedReadingPlacementStore', () {
    test('출발점과 열어 본 단원, 최근 별을 저장한다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final placement = StagedReadingAdaptivePlanner.placementFromDiagnostic(
        grade: LearnerGradeChoice.e4,
        nonfictionCorrect: 7,
        nonfictionTotal: 10,
        field: field,
      )!;
      await StagedReadingPlacementStore.savePlacement(prefs, placement);
      final loaded = StagedReadingPlacementStore.loadPlacement(
        prefs,
        field: field,
      );
      expect(loaded, isNotNull);
      expect(loaded!.startStage, 2);
      expect(loaded.pace, StagedReadingPace.denseFront);

      await StagedReadingPlacementStore.markRevealed(prefs, 'unit-a');
      expect(StagedReadingPlacementStore.isRevealed(prefs, 'unit-a'), isTrue);
      expect(StagedReadingPlacementStore.isRevealed(prefs, 'unit-b'), isFalse);

      await StagedReadingPlacementStore.recordStars(
        prefs,
        field: field,
        unitId: 'unit-a',
        stars: 3,
      );
      await StagedReadingPlacementStore.recordStars(
        prefs,
        field: field,
        unitId: 'unit-b',
        stars: 1,
      );
      expect(
        StagedReadingPlacementStore.recentStars(prefs, field: field),
        [3, 1],
      );

      await StagedReadingPlacementStore.savePendingCue(prefs, 'unit-b');
      expect(StagedReadingPlacementStore.pendingCueUnitId(prefs), 'unit-b');
      await StagedReadingPlacementStore.savePendingCue(prefs, null);
      expect(StagedReadingPlacementStore.pendingCueUnitId(prefs), isNull);
    });
  });
}
