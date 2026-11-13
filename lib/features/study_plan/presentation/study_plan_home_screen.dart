import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/domain/steady_progression_plan.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_today.dart';
import 'package:morpheusmath/features/study_plan/presentation/steady_plan_task_launcher.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_theme.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_wizard_screen.dart';

class StudyPlanHomeScreen extends ConsumerWidget {
  const StudyPlanHomeScreen({super.key, required this.plan});

  final StudyPlanDocument plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(studyPlanRefreshProvider);
    final latest = ref.watch(studyPlanRepositoryProvider).load() ?? plan;
    final wrongIds = ref
        .watch(mathWrongRepositoryProvider)
        .loadAll()
        .map((r) => r.levelId)
        .toSet();
    final today = selectTodayPlan(
      TodayPlanQuery(
        plan: latest,
        today: DateTime.now(),
        unitIdsWithWrongNotes: wrongIds,
      ),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: StudyPlanTheme.background,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: StudyPlanTheme.text,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        '학습 계획',
                        style: TextStyle(
                          color: StudyPlanTheme.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const StudyPlanWizardScreen(
                              editing: true,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        '다시 설정',
                        style: TextStyle(color: StudyPlanTheme.accent),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: _StatusBanner(view: today),
              ),
              Expanded(
                child: today.isRestDay
                    ? const Center(
                        child: Text(
                          '오늘은 쉬는 날이에요.\n다음 학습일에 다시 만나요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: StudyPlanTheme.muted,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        children: [
                          for (final card in today.cards)
                            _TodayTaskCard(
                              task: card,
                              title: _taskTitle(card),
                              onStart: card.available
                                  ? () => _openTask(context, card)
                                  : null,
                              onComplete: () => _markComplete(
                                ref,
                                latest,
                                today.date,
                                card,
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _taskTitle(StudyPlanTask task) {
    if (task.subjectId != 'math') {
      if (isSteadyReviewUnitId(task.unitId)) {
        final course = steadyPlanCourseById(task.subjectId);
        return '${course?.titleKo ?? task.subjectId} 누적 복습';
      }
      return steadyPlanUnitTitle(task.subjectId, task.unitId);
    }
    return findSkillLevel(task.unitId)?.titleKo ?? task.unitId;
  }

  void _openTask(BuildContext context, StudyPlanTask task) {
    if (task.subjectId != 'math') {
      openSteadyPlanTask(context, task);
      return;
    }
    if (task.kind == StudyTaskKind.wrongNote) {
      context.push(
        '${AppRoutes.mathQuiz}?mode=wrong&count=${task.problemCount}',
      );
      return;
    }
    context.push(
      '${AppRoutes.mathQuiz}?levelId=${Uri.encodeQueryComponent(task.unitId)}&count=${task.problemCount}',
    );
  }

  Future<void> _markComplete(
    WidgetRef ref,
    StudyPlanDocument plan,
    DateTime date,
    StudyPlanTask task,
  ) async {
    final key = studyDateKey(date);
    final days = plan.days.map((day) {
      if (day.dateKey != key) return day;
      return day.copyWith(
        tasks: day.tasks
            .map(
              (t) => t.kind == task.kind && t.unitId == task.unitId
                  ? t.copyWith(completed: true)
                  : t,
            )
            .toList(),
      );
    }).toList();
    await ref.read(studyPlanRepositoryProvider).save(
      plan.copyWith(days: days, updatedAt: DateTime.now()),
    );
    ref.read(studyPlanRefreshProvider.notifier).refresh();
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.view});

  final TodayPlanView view;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (view.state) {
      StudyPlanEntryState.noPlan => ('아직 학습 계획이 없어요.', StudyPlanTheme.muted),
      StudyPlanEntryState.activeToday => (
        '오늘 할 일 세 가지를 순서대로 해 보세요.',
        StudyPlanTheme.accent,
      ),
      StudyPlanEntryState.completedToday => (
        '오늘 계획을 마쳤어요. 잘했어요.',
        StudyPlanTheme.gold,
      ),
      StudyPlanEntryState.behind => (
        '밀린 학습이 ${view.overdueDays}일 있어요. 오늘은 약한 단원을 조금 더 연습해요.',
        StudyPlanTheme.danger,
      ),
      StudyPlanEntryState.restDay => ('오늘은 쉬는 날이에요.', StudyPlanTheme.muted),
    };
    return DecoratedBox(
      decoration: StudyPlanTheme.cardBox(border: color),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TodayTaskCard extends StatelessWidget {
  const _TodayTaskCard({
    required this.task,
    required this.title,
    required this.onStart,
    required this.onComplete,
  });

  final StudyPlanTask task;
  final String title;
  final VoidCallback? onStart;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final kindLabel = switch (task.kind) {
      StudyTaskKind.newUnit => '새 단원',
      StudyTaskKind.review => '복습',
      StudyTaskKind.wrongNote => '오답',
    };
    final subtitle = !task.available
        ? '쌓인 오답이 없어요'
        : '$title · ${task.problemCount}문항';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: StudyPlanTheme.cardBox(
          border: task.completed
              ? StudyPlanTheme.gold
              : StudyPlanTheme.accent.withValues(alpha: 0.8),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kindLabel,
                style: const TextStyle(
                  color: StudyPlanTheme.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: StudyPlanTheme.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onStart != null)
                    FilledButton(
                      onPressed: onStart,
                      style: FilledButton.styleFrom(
                        backgroundColor: StudyPlanTheme.accent,
                        foregroundColor: StudyPlanTheme.bgTop,
                      ),
                      child: const Text('시작'),
                    )
                  else
                    const Text(
                      '지금은 건너뛰어도 좋아요',
                      style: TextStyle(color: StudyPlanTheme.muted),
                    ),
                  const Spacer(),
                  if (!task.completed)
                    TextButton(
                      onPressed: onComplete,
                      child: const Text(
                        '완료',
                        style: TextStyle(color: StudyPlanTheme.gold),
                      ),
                    )
                  else
                    const Text(
                      '완료함',
                      style: TextStyle(color: StudyPlanTheme.gold),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
