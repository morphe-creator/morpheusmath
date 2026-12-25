import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_retake_store.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';

EntranceSubjectResult _result(int score, {int? semester}) =>
    EntranceSubjectResult(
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
      startStep: EntranceStartStep(
        grade: LearnerGradeChoice.m2,
        semester: semester,
      ),
      completedAt: DateTime(2026, 11, 24, 22),
    );

EntranceSubjectResult _koreanResult(
  int score, {
  required LearnerGradeChoice grade,
}) {
  final verdict = score >= 80
      ? EntranceVerdict.ahead
      : score >= 60
      ? EntranceVerdict.onLevel
      : EntranceVerdict.below;
  return EntranceSubjectResult(
    score: score,
    verdict: verdict,
    areas: [
      EntranceAreaResult(
        area: EntranceArea.koreanNonfiction,
        correct: score,
        total: 100,
        verdict: verdict,
      ),
    ],
    startStep: EntranceStartStep(grade: grade),
    completedAt: DateTime(2026, 11, 24, 22),
  );
}

class _FailingEntranceExamRepository extends EntranceExamRepository {
  _FailingEntranceExamRepository(super.prefs);

  @override
  Future<void> save(EntranceExamState state) async {
    throw StateError('injected storage failure');
  }
}

void main() {
  test('유료 시험지 저장 실패 시 별을 환급하고 진행 상태를 만들지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        entranceExamRepositoryProvider.overrideWithValue(
          _FailingEntranceExamRepository(prefs),
        ),
      ],
    );
    addTearDown(container.dispose);
    var balance = 5;
    var refunds = 0;
    final result = await container
        .read(entranceExamControllerProvider.notifier)
        .beginPaidDiagnostic(
          EntranceSubject.math,
          seed: 413,
          sessionItems: const [
            {'levelId': 'elab:12:h3-prob'},
          ],
          spend: () async {
            balance -= 5;
            return true;
          },
          refund: () async {
            refunds++;
            balance += 5;
          },
        );
    expect(result, EntranceRestartResult.failed);
    expect(balance, 5);
    expect(refunds, 1);
    expect(
      container
          .read(entranceExamControllerProvider)
          .statusOf(EntranceSubject.math)
          .kind,
      EntranceStatusKind.notStarted,
    );
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  group('진단평가 다시 보기', () {
    test('완료한 과목만 초기화하고 이야기 해금과 다른 과목은 유지한다', () {
      var st = const EntranceExamState()
          .withCompleted(EntranceSubject.math, _result(70))
          .withCompleted(EntranceSubject.korean, _result(85));
      st = st.withLetterRead(EntranceSubject.math);
      expect(st.storyEpisode1Unlocked, isTrue);
      expect(st.unreadLetters, {EntranceSubject.korean});

      final reset = st.resetSubjectForRetake(EntranceSubject.math);
      expect(
        reset.statusOf(EntranceSubject.math).kind,
        EntranceStatusKind.notStarted,
      );
      expect(reset.statusOf(EntranceSubject.korean).isCompleted, isTrue);
      expect(reset.statusOf(EntranceSubject.korean).result!.score, 85);
      expect(reset.storyEpisode1Unlocked, isTrue);
      expect(reset.resumeIndexOf(EntranceSubject.math), 0);
      expect(
        reset
            .withProgress(EntranceSubject.math, nextIndex: 2)
            .resumeIndexOf(EntranceSubject.math),
        2,
      );
      expect(st.resetSubjectForRetake(EntranceSubject.english), same(st));
    });

    test('다시 보기 완료는 호롱 편지를 다시 주지 않는다', () {
      final first = const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(70),
      );
      expect(first.unreadLetters, {EntranceSubject.math});
      expect(first.storyEpisode1Unlocked, isTrue);

      final afterRead = first.withLetterRead(EntranceSubject.math);
      final retakeComplete = afterRead
          .resetSubjectForRetake(EntranceSubject.math)
          .withCompleted(
            EntranceSubject.math,
            _result(90),
            grantFirstRewards: false,
          );
      expect(retakeComplete.statusOf(EntranceSubject.math).result!.score, 90);
      expect(retakeComplete.unreadLetters, isEmpty);
      expect(retakeComplete.storyEpisode1Unlocked, isTrue);
    });

    test('과목마다 한 번만 다시 보기를 쓸 수 있다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final exam = container.read(entranceExamControllerProvider.notifier);
      await exam.complete(EntranceSubject.math, _result(72));
      await exam.complete(EntranceSubject.korean, _result(80));

      expect(await exam.beginRetake(EntranceSubject.english), isFalse);
      expect(await exam.beginRetake(EntranceSubject.math), isTrue);
      expect(await exam.beginRetake(EntranceSubject.math), isFalse);

      final state = container.read(entranceExamControllerProvider);
      expect(
        state.statusOf(EntranceSubject.math).kind,
        EntranceStatusKind.notStarted,
      );
      expect(state.statusOf(EntranceSubject.korean).isCompleted, isTrue);
      expect(state.storyEpisode1Unlocked, isTrue);
      expect(container.read(entranceExamRetakeControllerProvider), {
        EntranceSubject.math,
      });

      await exam.complete(EntranceSubject.math, _result(95));
      final after = container.read(entranceExamControllerProvider);
      expect(after.statusOf(EntranceSubject.math).result!.score, 95);
      expect(after.unreadLetters, {EntranceSubject.korean});
      expect(after.unreadLetters.contains(EntranceSubject.math), isFalse);

      final reloaded = EntranceExamRetakeStore(prefs).load();
      expect(reloaded, {EntranceSubject.math});
      expect(prefs.getString(StorageKeys.entranceExamRetakeUsedV1), isNotNull);
    });

    test('승급 결과 반영은 다시 보기와 별개로 그대로 동작한다', () {
      final st = const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _result(92, semester: 1),
      );
      final fail = st.withPromotionResult(EntranceSubject.math, 85);
      expect(fail.statusOf(EntranceSubject.math).result!.startStep.semester, 1);
      final pass = st.withPromotionResult(EntranceSubject.math, 95);
      expect(pass.statusOf(EntranceSubject.math).result!.startStep.semester, 2);
      expect(pass.statusOf(EntranceSubject.math).result!.promotionsPassed, 1);
    });

    test('국어 다시 보기 결과는 단계별 훈련 출발점을 새 점수로 다시 정한다', () {
      final grade = LearnerGradeChoice.e4;
      final first = StagedReadingAdaptivePlanner.placementFromKoreanResult(
        grade: grade,
        result: _koreanResult(90, grade: grade),
      );
      final second = StagedReadingAdaptivePlanner.placementFromKoreanResult(
        grade: grade,
        result: _koreanResult(50, grade: grade),
      );
      expect(first, isNotNull);
      expect(second, isNotNull);
      expect(first!.pace, isNot(second!.pace));
    });
  });

  test(
    'paid restart refuses a second debit and preserves first-completion rewards',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final controller = container.read(
        entranceExamControllerProvider.notifier,
      );
      await controller.saveProgress(EntranceSubject.math, nextIndex: 5);
      final debit = Completer<bool>();
      var debits = 0;
      var refunds = 0;
      Future<bool> spend() {
        debits++;
        return debit.future;
      }

      Future<void> refund() async {
        refunds++;
      }

      final pending = controller.restartDiagnostic(
        EntranceSubject.math,
        spend: spend,
        refund: refund,
      );
      expect(
        await controller.restartDiagnostic(
          EntranceSubject.math,
          spend: spend,
          refund: refund,
        ),
        EntranceRestartResult.unavailable,
      );
      debit.complete(true);
      expect(await pending, EntranceRestartResult.started);
      expect(debits, 1);
      expect(refunds, 0);
      expect(
        container
            .read(entranceExamControllerProvider)
            .resumeIndexOf(EntranceSubject.math),
        0,
      );
      expect(container.read(entranceExamRetakeControllerProvider), isEmpty);
      await controller.complete(EntranceSubject.math, _result(72));
      expect(
        container.read(entranceExamControllerProvider).unreadLetters,
        contains(EntranceSubject.math),
      );
    },
  );

  test(
    'insufficient payment keeps the assessment and retake credit intact',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final controller = container.read(
        entranceExamControllerProvider.notifier,
      );
      await controller.complete(EntranceSubject.math, _result(72));
      var refunds = 0;
      expect(
        await controller.restartDiagnostic(
          EntranceSubject.math,
          spend: () async => false,
          refund: () async {
            refunds++;
          },
        ),
        EntranceRestartResult.insufficientStars,
      );
      expect(
        container
            .read(entranceExamControllerProvider)
            .statusOf(EntranceSubject.math)
            .result
            ?.score,
        72,
      );
      expect(container.read(entranceExamRetakeControllerProvider), isEmpty);
      expect(refunds, 0);
    },
  );

  test('paid start reserves exactly one resumable attempt', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final box = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(box.dispose);
    final controller = box.read(entranceExamControllerProvider.notifier);
    final debit = Completer<bool>();
    var balance = 5;
    Future<bool> spend() async {
      if (!await debit.future || balance < 5) return false;
      balance -= 5;
      return true;
    }

    Future<void> refund() async {
      balance += 5;
    }

    Future<EntranceRestartResult> start() => controller.beginPaidDiagnostic(
      EntranceSubject.math,
      spend: spend,
      refund: refund,
    );
    final pending = start();
    expect(await start(), EntranceRestartResult.unavailable);
    debit.complete(true);
    expect(await pending, EntranceRestartResult.started);
    expect(await start(), EntranceRestartResult.unavailable);
    expect(balance, 0);
    expect(
      box
          .read(entranceExamRepositoryProvider)
          .load()
          .statusOf(EntranceSubject.math)
          .isInProgress,
      isTrue,
    );
    expect(
      await controller.resetDiagnostic(EntranceSubject.math),
      EntranceRestartResult.started,
    );
    expect(balance, 0);
    expect(await start(), EntranceRestartResult.insufficientStars);
    expect(
      box
          .read(entranceExamControllerProvider)
          .statusOf(EntranceSubject.math)
          .kind,
      EntranceStatusKind.notStarted,
    );
  });
  group('다시 보기 문항 제외', () {
    test('이미 쓴 문항을 빼고, 모자라면 그 문항으로 채운다', () {
      const grade = LearnerGradeChoice.e4;
      final allIds = _diagnosticIdsFor(grade);
      expect(allIds, isNotEmpty);

      final unused = pickStagedNonfictionForEntrance(
        grade: grade,
        count: 6,
        random: Random(1),
        excludeIds: const {},
      );
      expect(unused.items.length, 6);
      expect(unused.reusedCount, 0);
      expect(unused.availableUnusedCount, allIds.length);

      final pickedIds = {for (final item in unused.items) item.levelId};
      final leftover = pickStagedNonfictionForEntrance(
        grade: grade,
        count: 6,
        random: Random(2),
        excludeIds: pickedIds,
      );
      expect(leftover.items, isNotEmpty);
      if (leftover.availableUnusedCount >= 6) {
        expect(leftover.reusedCount, 0);
        for (final item in leftover.items) {
          expect(pickedIds.contains(item.levelId), isFalse);
        }
      }

      final shortage = pickStagedNonfictionForEntrance(
        grade: grade,
        count: 6,
        random: Random(3),
        excludeIds: allIds,
      );
      expect(shortage.availableUnusedCount, 0);
      expect(shortage.items, isNotEmpty);
      expect(shortage.reusedCount, shortage.items.length);
      for (final item in shortage.items) {
        expect(allIds.contains(item.levelId), isTrue);
      }
    });

    test('학년별 사용 가능 문항 수를 기록한다', () {
      final rows = <String, int>{};
      for (final grade in [
        LearnerGradeChoice.e2,
        LearnerGradeChoice.e4,
        LearnerGradeChoice.e6,
        LearnerGradeChoice.m1,
        LearnerGradeChoice.m3,
      ]) {
        rows[grade.id] = _diagnosticIdsFor(grade).length;
      }
      expect(rows.values.every((n) => n > 0), isTrue, reason: rows.toString());
      // 테스트 출력은 로그에서 본다.
      // ignore: avoid_print
      print('staged diagnostic pool sizes: $rows');
    });
  });
}

Set<String> _diagnosticIdsFor(LearnerGradeChoice grade) {
  final stages = StagedReadingGrade.recommendedStages(grade);
  return {
    for (final stage in stages)
      for (final unit in StagedReadingCatalog.exams('philosophy', stage))
        for (final question in unit.questions)
          if (question.diagnosticEligible &&
              question.answerIndex >= 0 &&
              question.choices.length >= 2)
            question.id,
  };
}
