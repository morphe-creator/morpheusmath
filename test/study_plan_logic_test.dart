import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_builder.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_diagnostic.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_recommender.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_scheduler.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_today.dart';

StudyPlanCatalogUnit _unit({
  required String id,
  required String group,
  bool implemented = true,
  bool unlocked = true,
  bool cleared = false,
  bool isAdvanced = false,
}) {
  return StudyPlanCatalogUnit(
    subjectId: 'math',
    unitId: id,
    title: id,
    groupId: group,
    groupTitle: group,
    implemented: implemented,
    unlocked: unlocked,
    cleared: cleared,
    isAdvanced: isAdvanced,
  );
}

void main() {
  group('recommendStudyPlanUnits', () {
    test('진도가 없으면 해금된 구현 단원만 그룹 앞에서 고른다', () {
      final catalog = [
        _unit(id: 'a1', group: 'g1'),
        _unit(id: 'a2', group: 'g1'),
        _unit(id: 'a3', group: 'g1'),
        _unit(id: 'b1', group: 'g2', unlocked: false),
        _unit(id: 'b2', group: 'g2', implemented: false, unlocked: true),
        _unit(id: 'c1', group: 'g3'),
        _unit(id: 'c2', group: 'g3'),
        _unit(id: 'adv', group: 'g1', isAdvanced: true),
      ];
      expect(
        recommendStudyPlanUnits(catalog: catalog, maxCount: 12),
        ['a1', 'a2', 'c1', 'c2'],
      );
    });

    test('진행 중인 그룹은 최근 완료와 다음 미완료만 넣고 잠긴 단원은 빼다', () {
      final catalog = [
        _unit(id: 'a1', group: 'g1', cleared: true),
        _unit(id: 'a2', group: 'g1', cleared: true),
        _unit(id: 'a3', group: 'g1', cleared: true),
        _unit(id: 'a4', group: 'g1'),
        _unit(id: 'a5', group: 'g1'),
        _unit(id: 'a6', group: 'g1', unlocked: false),
        _unit(id: 'b1', group: 'g2'),
      ];
      expect(
        recommendStudyPlanUnits(catalog: catalog, maxCount: 12),
        ['a2', 'a3', 'a4', 'a5', 'b1'],
      );
    });

    test('상한을 넘기면 진도 있는 그룹을 먼저 담는다', () {
      final catalog = [
        _unit(id: 'n1', group: 'new'),
        _unit(id: 'n2', group: 'new'),
        _unit(id: 'p1', group: 'prog', cleared: true),
        _unit(id: 'p2', group: 'prog'),
      ];
      expect(
        recommendStudyPlanUnits(catalog: catalog, maxCount: 2),
        ['p1', 'p2'],
      );
    });

    test('직접 추가 후보는 구현·해금만, 이미 고른 것은 제외', () {
      final catalog = [
        _unit(id: 'a1', group: 'g1'),
        _unit(id: 'a2', group: 'g1', unlocked: false),
        _unit(id: 'a3', group: 'g1'),
      ];
      final extra = selectableStudyPlanUnits(
        catalog: catalog,
        alreadySelected: {'a1'},
      );
      expect(extra.map((u) => u.unitId), ['a3']);
    });
  });

  group('diagnostic statuses', () {
    test('정답률로 강함·보통·약함을 나누고 건너뛰면 보통', () {
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 3, total: 3),
        UnitStrength.strong,
      );
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 2, total: 2),
        UnitStrength.strong,
      );
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 2, total: 3),
        UnitStrength.normal,
      );
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 1, total: 2),
        UnitStrength.normal,
      );
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 1, total: 3),
        UnitStrength.weak,
      );
      expect(
        StudyUnitStatus.strengthFromAccuracy(correct: 0, total: 0),
        UnitStrength.normal,
      );
    });

    test('결과 없는 단원과 전체 건너뛰기는 보통으로 채운다', () {
      final now = DateTime(2026, 11, 12, 20);
      final filled = statusesFromDiagnostic(
        subjectId: 'math',
        unitIds: ['u1', 'u2', 'u3'],
        scores: {
          'u1': const UnitDiagnosticScore(correct: 3, total: 3),
          'u3': const UnitDiagnosticScore(correct: 0, total: 3),
        },
        now: now,
      );
      expect(filled['math|u1']!.strength, UnitStrength.strong);
      expect(filled['math|u2']!.strength, UnitStrength.normal);
      expect(filled['math|u2']!.source, 'skip');
      expect(filled['math|u3']!.strength, UnitStrength.weak);

      final skipped = statusesFromDiagnostic(
        subjectId: 'math',
        unitIds: ['u1', 'u2'],
        scores: {
          'u1': const UnitDiagnosticScore(correct: 0, total: 3),
        },
        now: now,
        skipped: true,
      );
      expect(skipped['math|u1']!.strength, UnitStrength.normal);
      expect(skipped['math|u2']!.strength, UnitStrength.normal);
      expect(skipped.values.every((s) => s.source == 'skip'), isTrue);
    });

    test('단원이 많으면 진단은 2문항, 적으면 3문항', () {
      expect(diagnosticQuestionCount(unitCount: 8), 2);
      expect(diagnosticQuestionCount(unitCount: 7), 3);
    });

    test('이후 단계용 상태 갱신이 공유 모델을 고친다', () {
      expect(
        StudyUnitStatus.afterDailyResult(
          current: UnitStrength.weak,
          correct: 5,
          total: 5,
        ),
        UnitStrength.normal,
      );
      expect(
        StudyUnitStatus.afterExamScore(
          current: UnitStrength.normal,
          score: 90,
        ),
        UnitStrength.strong,
      );
      expect(
        StudyUnitStatus.afterWrongNoteCount(
          current: UnitStrength.strong,
          wrongCount: 3,
        ),
        UnitStrength.weak,
      );
    });
  });

  group('schedule and today cards', () {
    final start = DateTime(2026, 11, 9); // Monday
    final end = DateTime(2026, 11, 22); // Sunday, 2 weeks
    const rest = {DateTime.saturday, DateTime.sunday};

    List<ScheduledStudyUnit> units() => const [
      ScheduledStudyUnit(
        subjectId: 'math',
        unitId: 'weak-new',
        strength: UnitStrength.weak,
        isNew: true,
      ),
      ScheduledStudyUnit(
        subjectId: 'math',
        unitId: 'normal-old',
        strength: UnitStrength.normal,
        isNew: false,
      ),
      ScheduledStudyUnit(
        subjectId: 'math',
        unitId: 'strong-old',
        strength: UnitStrength.strong,
        isNew: false,
      ),
    ];

    test('쉬는 요일은 빈 날이고, 학습일에는 새 단원·복습·오답 카드가 생긴다', () {
      final days = buildStudyPlanSchedule(
        StudyPlanScheduleRequest(
          startDate: start,
          endDate: end,
          restWeekdays: rest,
          dailyMinutes: 20,
          units: units(),
          unitIdsWithWrongNotes: {'normal-old'},
        ),
      );
      expect(days.length, 14);
      final mondays = days.where((d) => d.date.weekday == DateTime.monday);
      final saturdays = days.where((d) => d.date.weekday == DateTime.saturday);
      expect(saturdays.every((d) => d.isRestDay && d.tasks.isEmpty), isTrue);
      expect(mondays.every((d) => !d.isRestDay && d.tasks.length == 3), isTrue);
      expect(
        mondays.first.tasks.map((t) => t.kind),
        [
          StudyTaskKind.newUnit,
          StudyTaskKind.review,
          StudyTaskKind.wrongNote,
        ],
      );
      expect(
        mondays.first.tasks[2].available,
        isTrue,
        reason: '오답이 있는 단원은 오답 카드가 활성화된다',
      );
    });

    test('약한 단원은 강한 단원보다 문항이 많다', () {
      expect(
        studyPlanProblemCount(
          strength: UnitStrength.weak,
          kind: StudyTaskKind.newUnit,
          dailyMinutes: 20,
        ),
        greaterThan(
          studyPlanProblemCount(
            strength: UnitStrength.strong,
            kind: StudyTaskKind.newUnit,
            dailyMinutes: 20,
          ),
        ),
      );
      expect(
        studyPlanProblemCount(
          strength: UnitStrength.weak,
          kind: StudyTaskKind.review,
          dailyMinutes: 20,
        ),
        greaterThan(
          studyPlanProblemCount(
            strength: UnitStrength.strong,
            kind: StudyTaskKind.review,
            dailyMinutes: 20,
          ),
        ),
      );
    });

    test('오답이 없으면 오답 카드는 비활성으로 남겨 세 자리를 유지한다', () {
      final days = buildStudyPlanSchedule(
        StudyPlanScheduleRequest(
          startDate: start,
          endDate: DateTime(2026, 11, 9),
          restWeekdays: rest,
          dailyMinutes: 20,
          units: units(),
        ),
      );
      expect(days.single.tasks.length, 3);
      expect(days.single.tasks.last.kind, StudyTaskKind.wrongNote);
      expect(days.single.tasks.last.available, isFalse);
    });

    StudyPlanDocument planOf(List<StudyPlanDaySnapshot> days) {
      return StudyPlanDocument(
        id: 'p1',
        subjectId: 'math',
        gradeBand: GradeBand.middle,
        dailyMinutes: 20,
        restWeekdays: rest,
        startDate: start,
        endDate: end,
        selectedUnitIds: ['weak-new', 'normal-old', 'strong-old'],
        statuses: {
          'math|weak-new': StudyUnitStatus(
            subjectId: 'math',
            unitId: 'weak-new',
            strength: UnitStrength.weak,
            updatedAt: start,
          ),
          'math|strong-old': StudyUnitStatus(
            subjectId: 'math',
            unitId: 'strong-old',
            strength: UnitStrength.strong,
            updatedAt: start,
          ),
        },
        days: days,
        createdAt: start,
        updatedAt: start,
      );
    }

    test('오늘 학습일·완료·쉬는 날·밀림 상태를 구분한다', () {
      final days = buildStudyPlanSchedule(
        StudyPlanScheduleRequest(
          startDate: start,
          endDate: end,
          restWeekdays: rest,
          dailyMinutes: 20,
          units: units(),
          unitIdsWithWrongNotes: {'normal-old'},
        ),
      );
      final plan = planOf(days);

      final monday = selectTodayPlan(
        TodayPlanQuery(
          plan: plan,
          today: DateTime(2026, 11, 9, 8),
          unitIdsWithWrongNotes: {'normal-old'},
        ),
      );
      expect(monday.state, StudyPlanEntryState.activeToday);
      expect(monday.cards.length, 3);
      expect(monday.overdueDays, 0);

      final sunday = selectTodayPlan(
        TodayPlanQuery(plan: plan, today: DateTime(2026, 11, 15)),
      );
      expect(sunday.state, StudyPlanEntryState.restDay);

      final done = selectTodayPlan(
        TodayPlanQuery(
          plan: plan,
          today: DateTime(2026, 11, 9),
          completedDateKeys: {'2026-11-09'},
        ),
      );
      expect(done.state, StudyPlanEntryState.completedToday);

      // 11-13(금)에 보면 월~목이 밀림 (화수목 + 월) = 4평일? 11/9월 10화 11수 12목, 13금
      final behind = selectTodayPlan(
        TodayPlanQuery(plan: plan, today: DateTime(2026, 11, 13)),
      );
      expect(behind.state, StudyPlanEntryState.behind);
      expect(behind.overdueDays, 4);
      expect(behind.cards.length, 3);
    });

    test('composeStudyPlan이 선택 단원과 상태를 일정에 반영한다', () {
      final now = DateTime(2026, 11, 12, 21);
      final statuses = statusesFromDiagnostic(
        subjectId: 'math',
        unitIds: ['weak-new', 'strong-old'],
        scores: {
          'weak-new': const UnitDiagnosticScore(correct: 0, total: 2),
          'strong-old': const UnitDiagnosticScore(correct: 2, total: 2),
        },
        now: now,
      );
      final plan = composeStudyPlan(
        id: 'p1',
        subjectId: 'math',
        gradeBand: GradeBand.middle,
        dailyMinutes: 20,
        restWeekdays: rest,
        startDate: start,
        endDate: DateTime(2026, 11, 10),
        selectedUnitIds: ['weak-new', 'strong-old'],
        statuses: statuses,
        clearedUnitIds: {'strong-old'},
        now: now,
      );
      expect(plan.days.length, 2); // Mon-Tue
      expect(plan.days.every((d) => !d.isRestDay), isTrue);
      final newTask = plan.days.first.tasks.firstWhere(
        (t) => t.kind == StudyTaskKind.newUnit,
      );
      expect(newTask.unitId, 'weak-new');
      expect(
        newTask.problemCount,
        studyPlanProblemCount(
          strength: UnitStrength.weak,
          kind: StudyTaskKind.newUnit,
          dailyMinutes: 20,
        ),
      );
      expect(plan.toJson(), isA<Map<String, dynamic>>());
      final restored = StudyPlanDocument.fromJson(plan.toJson());
      expect(restored.selectedUnitIds, plan.selectedUnitIds);
      expect(restored.days.length, plan.days.length);
      expect(restored.strengthOf('weak-new'), UnitStrength.weak);
    });
  });
}