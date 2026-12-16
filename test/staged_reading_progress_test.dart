import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_diagnostic_history.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LessonMasteryStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LessonMasteryStore(await SharedPreferences.getInstance());
  });

  StagedReadingUnit unit(String id) => StagedReadingCatalog.byId(id)!;

  group('LessonTrack.stagedReading', () {
    test('새 트랙은 맨 끝에 있고 진도 키에 분야가 들어간다', () {
      expect(LessonTrack.values.last, LessonTrack.stagedReading);
      const id = 'SR-philosophy-S1-03';
      expect(lessonChapterKey(LessonTrack.stagedReading, id), 'philosophy|$id');
      expect(lessonChapterNumber(LessonTrack.stagedReading, id), 3);
      expect(
        lessonChapterNumber(LessonTrack.stagedReading, 'SR-philosophy-S1-EA'),
        13,
      );
      expect(
        lessonChapterNumber(LessonTrack.stagedReading, 'SR-philosophy-S1-EB'),
        14,
      );
    });

    test('다음 단원은 이전 별과 무관하게 열려 있다', () async {
      final first = unit('SR-philosophy-S1-01');
      final second = unit('SR-philosophy-S1-02');
      expect(StagedReadingProgress.quizOpen(store, second), isTrue);
      expect(
        StagedReadingProgress.quizOpen(store, unit('SR-philosophy-S1-EA')),
        isTrue,
      );
      expect(StagedReadingProgress.unitUnlocked(store, first), isTrue);
      expect(StagedReadingProgress.unitUnlocked(store, second), isTrue);

      await store.recordBest(
        track: StagedReadingProgress.track,
        chapterKey: StagedReadingProgress.chapterKeyFor(first),
        stage: LessonStage.practice,
        stars: 1,
      );
      expect(StagedReadingProgress.unitUnlocked(store, second), isTrue);

      await store.recordBest(
        track: StagedReadingProgress.track,
        chapterKey: StagedReadingProgress.chapterKeyFor(first),
        stage: LessonStage.practice,
        stars: 2,
      );
      expect(StagedReadingProgress.unitUnlocked(store, second), isTrue);
    });

    test('초등·중등 모든 단계의 첫 지문과 후속 지문이 열린다', () {
      for (final stage in [1, 2, 3, 4, 5, 6, 7]) {
        final units = StagedReadingCatalog.regularUnits('philosophy', stage);
        expect(units, isNotEmpty, reason: '$stage단계');
        expect(
          StagedReadingProgress.unitUnlocked(store, units.first),
          isTrue,
          reason: '$stage단계 첫 지문',
        );
        if (units.length > 1) {
          expect(
            StagedReadingProgress.unitUnlocked(store, units[1]),
            isTrue,
            reason: '$stage단계 두 번째 지문',
          );
        }
      }
    });

    test('학습 자유이용권은 비문학 훈련소와 공유하여 입장 요금을 면제한다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.nonfictionTreeOwned: true,
      });
      store = LessonMasteryStore(await SharedPreferences.getInstance());
      expect(store.nonfictionOwned, isTrue);
      expect(store.ownsSocialTree(LessonTrack.stagedReading), isTrue);
      expect(
        StagedReadingProgress.unitUnlocked(store, unit('SR-philosophy-S7-EB')),
        isTrue,
      );
      final plan = StagedReadingProgress.entryPlan(
        store,
        unit('SR-philosophy-S5-08'),
        LessonStage.concept,
      );
      expect(plan.cost, 0);
    });

    test('초등 1~3단계는 5개, 중등은 7개, 초등 4~5단계는 기존 비용이다', () {
      final stage1First = StagedReadingProgress.entryPlan(
        store,
        unit('SR-philosophy-S1-01'),
        LessonStage.concept,
      );
      final stage3 = StagedReadingProgress.entryPlan(
        store,
        unit('SR-philosophy-S3-01'),
        LessonStage.concept,
      );
      final stage4 = StagedReadingProgress.entryPlan(
        store,
        unit('SR-philosophy-S4-01'),
        LessonStage.concept,
      );
      final middle = StagedReadingProgress.entryPlan(
        store,
        unit('SR-philosophy-S6-01'),
        LessonStage.concept,
      );
      expect(stage1First.cost, 5);
      expect(stage3.cost, 5);
      expect(stage4.cost, 0);
      expect(middle.cost, 7);
    });
  });

  group('입학시험 초등·중등 비문학과 이력', () {
    test('초등·중등은 권장 단계 통합평가 문항을 쓰고 고등은 계보를 유지한다', () async {
      final early = await selectEntranceKoreanItems(
        grade: LearnerGradeChoice.e1,
        questionCount: 10,
        areaCounts: const {
          EntranceArea.koreanVocab: 6,
          EntranceArea.koreanNonfiction: 4,
        },
        random: Random(11),
      );
      final nonfic = early
          .where((item) => item.area == EntranceArea.koreanNonfiction)
          .toList();
      expect(nonfic, isNotEmpty);
      expect(
        nonfic.every((item) => item.levelId.startsWith('SR-philosophy-S1-E')),
        isTrue,
      );

      final mid = await selectEntranceKoreanItems(
        grade: LearnerGradeChoice.e4,
        questionCount: 12,
        areaCounts: const {
          EntranceArea.koreanVocab: 6,
          EntranceArea.koreanNonfiction: 6,
        },
        random: Random(4),
      );
      final midNonfic = mid.where(
        (item) => item.area == EntranceArea.koreanNonfiction,
      );
      expect(
        midNonfic.every(
          (item) =>
              item.levelId.contains('-S2-E') || item.levelId.contains('-S3-E'),
        ),
        isTrue,
      );

      final high = await selectEntranceKoreanItems(
        grade: LearnerGradeChoice.h1,
        questionCount: 12,
        areaCounts: const {
          EntranceArea.koreanVocab: 6,
          EntranceArea.koreanNonfiction: 6,
        },
        random: Random(21),
      );
      final highNonfic = high.where(
        (item) => item.area == EntranceArea.koreanNonfiction,
      );
      expect(highNonfic, isNotEmpty);
      expect(
        highNonfic.every((item) => item.levelId.startsWith('PH-')),
        isTrue,
      );
    });

    test('진단에 쓴 문항은 이력에 남고 본 학습 후보에서 빠진다', () async {
      final prefs = await SharedPreferences.getInstance();
      const usedId = 'SR-philosophy-S1-EA-Q1';
      await StagedReadingDiagnosticHistory.record(prefs, [usedId]);
      expect(StagedReadingDiagnosticHistory.isUsed(prefs, usedId), isTrue);

      final items = await selectEntranceKoreanItems(
        grade: LearnerGradeChoice.e1,
        questionCount: 10,
        areaCounts: const {
          EntranceArea.koreanVocab: 0,
          EntranceArea.koreanNonfiction: 10,
        },
        random: Random(7),
        excludeStagedQuestionIds: {usedId},
      );
      expect(items.any((item) => item.levelId == usedId), isFalse);

      final exam = StagedReadingCatalog.byId('SR-philosophy-S1-EA')!;
      final remaining = [
        for (final question in exam.questions)
          if (!StagedReadingDiagnosticHistory.isUsed(prefs, question.id))
            question.id,
      ];
      expect(remaining, isNot(contains(usedId)));
      expect(remaining.length, exam.questions.length - 1);
    });
  });
}
