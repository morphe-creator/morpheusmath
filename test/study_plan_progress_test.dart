import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_progress.dart';

StudyPlanTask _task({
  String unitId = 'u1',
  StudyTaskKind kind = StudyTaskKind.newUnit,
  bool completed = false,
  bool needsRetry = false,
  int problemCount = 5,
}) {
  return StudyPlanTask(
    kind: kind,
    subjectId: 'math',
    unitId: unitId,
    problemCount: problemCount,
    completed: completed,
    needsRetry: needsRetry,
  );
}

StudyPlanDocument _planWith(List<StudyPlanTask> tasks, {DateTime? date}) {
  final day = date ?? DateTime(2026, 11, 13);
  return StudyPlanDocument(
    id: 'math-1',
    subjectId: 'math',
    gradeBand: GradeBand.middle,
    dailyMinutes: 20,
    restWeekdays: const {DateTime.saturday, DateTime.sunday},
    startDate: day,
    endDate: day,
    selectedUnitIds: const ['u1'],
    statuses: const {},
    days: [StudyPlanDaySnapshot(date: day, isRestDay: false, tasks: tasks)],
    createdAt: day,
    updatedAt: day,
  );
}

void main() {
  final today = DateTime(2026, 11, 13, 21, 0);

  test('상태 문구는 미해결·다시 도전·완료함·미제출로 나뉜다', () {
    expect(
      studyPlanTaskStatusLabel(completed: false, needsRetry: false),
      '미해결',
    );
    expect(
      studyPlanTaskStatusLabel(completed: false, needsRetry: true),
      '다시 도전',
    );
    expect(studyPlanTaskStatusLabel(completed: true, needsRetry: true), '완료함');
    expect(
      studyPlanTaskStatusLabel(
        completed: false,
        needsRetry: false,
        isPastDay: true,
      ),
      '미제출',
    );
    expect(
      studyPlanTaskStatusLabel(
        completed: false,
        needsRetry: true,
        isPastDay: true,
      ),
      '미제출',
    );
  });

  test('실패한 시도는 같은 날 같은 단원 카드를 추가로 쌓지 않는다', () {
    final plan = _planWith([_task()]);
    final first = applyQuizSessionToStudyPlan(
      plan: plan,
      now: today,
      levelId: 'u1',
      passed: false,
    );
    expect(first.changed, isTrue);
    expect(first.plan.days.single.tasks, hasLength(1));
    expect(first.plan.days.single.tasks.single.completed, isFalse);
    expect(first.plan.days.single.tasks.single.needsRetry, isTrue);

    final second = applyQuizSessionToStudyPlan(
      plan: first.plan,
      now: today,
      levelId: 'u1',
      passed: false,
    );
    expect(second.plan.days.single.tasks, hasLength(1));
    expect(second.plan.days.single.tasks.single.needsRetry, isTrue);
    expect(second.plan.days.single.tasks.single.completed, isFalse);
  });

  test('실패 후 재시도에서 통과하면 한 장만 남고 완료함이 된다', () {
    final stacked = _planWith([_task(), _task(needsRetry: true), _task()]);
    final afterFail = applyQuizSessionToStudyPlan(
      plan: stacked,
      now: today,
      levelId: 'u1',
      passed: false,
    );
    expect(afterFail.plan.days.single.tasks, hasLength(1));
    expect(afterFail.plan.days.single.tasks.single.needsRetry, isTrue);
    expect(afterFail.plan.days.single.tasks.single.completed, isFalse);

    final afterPass = applyQuizSessionToStudyPlan(
      plan: afterFail.plan,
      now: today,
      levelId: 'u1',
      passed: true,
    );
    expect(afterPass.plan.days.single.tasks, hasLength(1));
    expect(afterPass.plan.days.single.tasks.single.completed, isTrue);
    expect(afterPass.plan.days.single.tasks.single.needsRetry, isFalse);
    expect(
      studyPlanTaskStatusLabel(
        completed: afterPass.plan.days.single.tasks.single.completed,
        needsRetry: afterPass.plan.days.single.tasks.single.needsRetry,
      ),
      '완료함',
    );
  });

  test('이미 쌓여 있던 같은 카드는 불러올 때 하나로 합치고 완료가 우선한다', () {
    final sanitized = sanitizeStudyPlan(
      _planWith([
        _task(),
        _task(completed: true, problemCount: 8),
        _task(needsRetry: true),
      ]),
    );
    final tasks = sanitized.days.single.tasks;
    expect(tasks, hasLength(1));
    expect(tasks.single.completed, isTrue);
    expect(tasks.single.needsRetry, isFalse);
    expect(tasks.single.problemCount, 8);
  });

  test('A·S만 통과로 본다', () {
    expect(studyPlanQuizSessionPassed(MathGrade.s), isTrue);
    expect(studyPlanQuizSessionPassed(MathGrade.a), isTrue);
    expect(studyPlanQuizSessionPassed(MathGrade.b), isFalse);
    expect(studyPlanQuizSessionPassed(MathGrade.c), isFalse);
  });
}
