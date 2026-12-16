import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

EntranceSubjectResult _result(int score, {int? semester}) => EntranceSubjectResult(
      score: score,
      verdict: EntranceVerdict.onLevel,
      areas: const [
        EntranceAreaResult(
          area: EntranceArea.mathCore,
          correct: 12,
          total: 15,
          verdict: EntranceVerdict.onLevel,
        ),
      ],
      startStep: EntranceStartStep(grade: LearnerGradeChoice.m2, semester: semester),
      completedAt: DateTime(2026, 11, 17, 16),
    );

void main() {
  group('학년 선택 확장(e1~e6)', () {
    test('기존 저장값 m1..h3, none은 그대로 읽힌다', () async {
      for (final id in ['m1', 'm2', 'm3', 'h1', 'h2', 'h3', 'none']) {
        SharedPreferences.setMockInitialValues({StorageKeys.learnerSchoolGrade: id});
        final prefs = await SharedPreferences.getInstance();
        expect(LearnerGradeRepository(prefs).load()?.id, id);
      }
    });

    test('초등 저장·로드와 알 수 없는 값', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = LearnerGradeRepository(prefs);
      await repo.save(LearnerGradeChoice.e4);
      expect(prefs.getString(StorageKeys.learnerSchoolGrade), 'e4');
      expect(repo.load(), LearnerGradeChoice.e4);
      await prefs.setString(StorageKeys.learnerSchoolGrade, 'x9');
      expect(repo.load(), isNull);
    });

    test('초등은 수학 진단 대상 없음, 학교급은 초등', () {
      for (final g in [
        LearnerGradeChoice.e1,
        LearnerGradeChoice.e2,
        LearnerGradeChoice.e3,
        LearnerGradeChoice.e4,
        LearnerGradeChoice.e5,
        LearnerGradeChoice.e6,
      ]) {
        expect(g.diagnosticTarget, isNull);
        expect(g.supportsMathDiagnostic, isFalse);
        expect(g.isElementary, isTrue);
        expect(g.skipsDiagnostic, isFalse);
        expect(g.gradeBand, GradeBand.elementary);
      }
      expect(LearnerGradeChoice.m2.diagnosticTarget, MathDiagnosticTarget.m2);
      expect(LearnerGradeChoice.h3.gradeBand, GradeBand.high);
      expect(LearnerGradeChoice.e1.labelKo, '초1');
    });

    test('학년 이동', () {
      expect(LearnerGradeChoice.e6.nextGrade, LearnerGradeChoice.m1);
      expect(LearnerGradeChoice.m3.nextGrade, LearnerGradeChoice.h1);
      expect(LearnerGradeChoice.h3.nextGrade, isNull);
      expect(LearnerGradeChoice.m1.previousGrade, LearnerGradeChoice.e6);
      expect(LearnerGradeChoice.e1.previousGrade, isNull);
      expect(LearnerGradeChoice.none.nextGrade, isNull);
    });
  });

  group('과목 구성', () {
    test('구간 판정', () {
      expect(entranceBandFor(null), isNull);
      expect(entranceBandFor(LearnerGradeChoice.none), isNull);
      expect(entranceBandFor(LearnerGradeChoice.e2), EntranceBand.earlyElementary);
      expect(entranceBandFor(LearnerGradeChoice.e3), EntranceBand.upperElementary);
      expect(entranceBandFor(LearnerGradeChoice.m3), EntranceBand.middle);
      expect(entranceBandFor(LearnerGradeChoice.h1), EntranceBand.high);
    });

    test('역사는 초등에서 숨김, 사회는 초3부터, 과학은 초1부터', () {
      expect(EntranceSubject.history.isVisibleFor(EntranceBand.upperElementary), isFalse);
      expect(EntranceSubject.history.isAvailableFor(EntranceBand.middle), isTrue);
      expect(entranceSpecFor(EntranceSubject.history, EntranceBand.earlyElementary), isNull);
      for (final band in EntranceBand.values) {
        // 초3 이상은 개정 교과의 검증된 사회 범위를 연다.
        expect(
          entranceSpecFor(EntranceSubject.social, band) != null,
          band != EntranceBand.earlyElementary,
        );
        expect(EntranceSubject.social.isAvailableFor(band), band != EntranceBand.earlyElementary);
        // 초1–2 기초 생활과학과 초3 이상 교과 과학.
        expect(
          entranceSpecFor(EntranceSubject.science, band) != null,
          isTrue,
        );
        expect(EntranceSubject.science.isVisibleFor(band), isTrue);
      }
    });

    test('문항 수는 10~20, 영역 합 = 총문항, 독해 슬롯 미배정', () {
      for (final band in EntranceBand.values) {
        for (final s in EntranceSubject.values) {
          final spec = entranceSpecFor(s, band);
          if (spec == null) continue;
          expect(spec.questionCount, inInclusiveRange(10, 20));
          expect(spec.areaCounts.values.fold<int>(0, (a, b) => a + b), spec.questionCount);
          expect(spec.areaCounts.containsKey(EntranceArea.englishReading), isFalse);
        }
      }
      expect(entranceSpecFor(EntranceSubject.math, EntranceBand.middle)!.questionCount, 15);
      expect(
        entranceSpecFor(EntranceSubject.english, EntranceBand.earlyElementary)!
            .areaCounts
            .containsKey(EntranceArea.englishGrammar),
        isFalse,
      );
    });
  });

  group('판정·점수·적응', () {
    test('판정표', () {
      expect(judgeEntranceVerdict(onLevelCorrect: 12, onLevelTotal: 15), EntranceVerdict.ahead);
      expect(
        judgeEntranceVerdict(onLevelCorrect: 12, onLevelTotal: 15, probeCorrect: 1, probeTotal: 2),
        EntranceVerdict.onLevel,
      );
      expect(judgeEntranceVerdict(onLevelCorrect: 9, onLevelTotal: 15), EntranceVerdict.onLevel);
      expect(judgeEntranceVerdict(onLevelCorrect: 8, onLevelTotal: 15), EntranceVerdict.below);
    });

    test('100점 환산과 탐침 가산', () {
      expect(entranceScore100(onLevelCorrect: 12, onLevelTotal: 15), 80);
      expect(entranceScore100(onLevelCorrect: 13, onLevelTotal: 13, probeCorrect: 2), 100);
      expect(entranceScore100(onLevelCorrect: 11, onLevelTotal: 12, probeCorrect: 1), 94);
    });

    test('앞 문항 적응 규칙', () {
      expect(entranceAdaptAfterOpening([true, false, false, true, false]), EntranceAdaptAction.stepDown);
      expect(entranceAdaptAfterOpening([true, true, false, true, false]), EntranceAdaptAction.stay);
      expect(entranceAdaptAfterOpening(List.filled(5, true)), EntranceAdaptAction.addProbe);
      expect(entranceAdaptAfterOpening([false, true, false], shortArea: true), EntranceAdaptAction.stepDown);
      expect(entranceAdaptAfterOpening([true, true]), EntranceAdaptAction.stay);
    });
  });

  group('승급 테스트', () {
    test('90점 이상만 제안, 20문항', () {
      expect(EntrancePromotion.questionCount, 20);
      expect(shouldOfferEntrancePromotion(89), isFalse);
      expect(shouldOfferEntrancePromotion(90), isTrue);
      expect(_result(92).offersPromotion, isTrue);
    });

    test('다음 학기 → 다음 학년 → 응용', () {
      const s1 = EntranceStartStep(grade: LearnerGradeChoice.m2, semester: 1);
      expect(s1.nextForPromotion(), const EntranceStartStep(grade: LearnerGradeChoice.m2, semester: 2));
      const s2 = EntranceStartStep(grade: LearnerGradeChoice.m3, semester: 2);
      expect(s2.nextForPromotion(), const EntranceStartStep(grade: LearnerGradeChoice.h1, semester: 1));
      const h3 = EntranceStartStep(grade: LearnerGradeChoice.h3, semester: 2);
      expect(h3.nextForPromotion()!.applied, isTrue);
      const kor = EntranceStartStep(grade: LearnerGradeChoice.m2);
      expect(kor.nextForPromotion(), const EntranceStartStep(grade: LearnerGradeChoice.m2, applied: true));
      expect(kor.nextForPromotion()!.nextForPromotion(), isNull);
      expect(s1.labelKo, '중2 1학기');
    });

    test('승급 통과 시 시작 단계 상승, 미통과면 유지', () {
      final st = const EntranceExamState().withCompleted(EntranceSubject.math, _result(92, semester: 1));
      final fail = st.withPromotionResult(EntranceSubject.math, 85);
      expect(fail.statusOf(EntranceSubject.math).result!.startStep.semester, 1);
      final pass = st.withPromotionResult(EntranceSubject.math, 95);
      final r = pass.statusOf(EntranceSubject.math).result!;
      expect(r.startStep.semester, 2);
      expect(r.promotionsPassed, 1);
      expect(st.withPromotionResult(EntranceSubject.korean, 100), same(st));
    });
  });

  group('과목 상태·해금·이어 풀기', () {
    test('진단 전 과목은 매일 학습에서 빠진다', () {
      var st = const EntranceExamState();
      expect(st.unlockedDailySubjects, isEmpty);
      expect(st.storyEpisode1Unlocked, isFalse);
      st = st.withProgress(EntranceSubject.english, nextIndex: 3);
      expect(st.unlockedDailySubjects, isEmpty);
      st = st.withCompleted(EntranceSubject.math, _result(70));
      expect(st.unlockedDailySubjects, [EntranceSubject.math]);
      expect(st.isDailyUnlocked(EntranceSubject.english), isFalse);
      expect(st.storyEpisode1Unlocked, isTrue);
      expect(st.unreadLetters, {EntranceSubject.math});
      expect(st.withLetterRead(EntranceSubject.math).unreadLetters, isEmpty);
      expect(
        st.pendingDiagnosisSubjects(EntranceBand.middle),
        [
          EntranceSubject.korean,
          EntranceSubject.english,
          EntranceSubject.social,
          EntranceSubject.science,
        ],
      );
    });

    test('이어 풀기 위치', () {
      var st = const EntranceExamState();
      expect(st.resumeIndexOf(EntranceSubject.korean), 0);
      st = st.withProgress(EntranceSubject.korean, nextIndex: 4, answers: ['a', null, 'c', 'd']);
      expect(st.resumeIndexOf(EntranceSubject.korean), 4);
      st = st.withCompleted(EntranceSubject.korean, _result(80));
      expect(st.resumeIndexOf(EntranceSubject.korean), isNull);
      // 완료 뒤 진행 저장은 무시
      expect(st.withProgress(EntranceSubject.korean, nextIndex: 1), same(st));
    });

    test('JSON 왕복과 깨진 값', () {
      final st = const EntranceExamState()
          .withProgress(EntranceSubject.english, nextIndex: 5, answers: ['x', null])
          .withCompleted(EntranceSubject.math, _result(92, semester: 2));
      final back = EntranceExamState.fromJson(jsonDecode(jsonEncode(st.toJson())));
      expect(back.resumeIndexOf(EntranceSubject.english), 5);
      expect(back.statusOf(EntranceSubject.english).progress!.answers, ['x', null]);
      final r = back.statusOf(EntranceSubject.math).result!;
      expect(r.score, 92);
      expect(r.startStep.semester, 2);
      expect(r.areas.single.area, EntranceArea.mathCore);
      expect(back.storyEpisode1Unlocked, isTrue);
      expect(back.unreadLetters, {EntranceSubject.math});
      final broken = EntranceExamState.fromJson({
        'subjects': {'math': {'kind': 'completed', 'result': {'score': 'x'}}, 'zzz': {}},
        'unreadLetters': [1, 'korean'],
      });
      expect(broken.statusOf(EntranceSubject.math).kind, EntranceStatusKind.notStarted);
      expect(broken.unreadLetters, {EntranceSubject.korean});
    });

    test('저장소·컨트롤러 영속', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final ctrl = container.read(entranceExamControllerProvider.notifier);
      await ctrl.saveProgress(EntranceSubject.math, nextIndex: 2);
      await ctrl.complete(EntranceSubject.korean, _result(91));
      expect(container.read(entranceUnlockedSubjectsProvider), [EntranceSubject.korean]);
      final reloaded = EntranceExamRepository(prefs).load();
      expect(reloaded.resumeIndexOf(EntranceSubject.math), 2);
      expect(reloaded.isDailyUnlocked(EntranceSubject.korean), isTrue);
      await prefs.setString(StorageKeys.entranceExam, '{broken');
      expect(EntranceExamRepository(prefs).load().subjects, isEmpty);
    });
  });
}
