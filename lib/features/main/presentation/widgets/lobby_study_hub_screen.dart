import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_application_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/steady_progression_plan.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_today.dart';
import 'package:morpheusmath/features/study_plan/presentation/steady_plan_task_launcher.dart';

/// 1층 성적표 게시판. 입학 진단평가·과목 진단·자동추천/학습계획·오늘 할 일.
/// 매일 미션은 호롱 미션함에서 연다.
class LobbyStudyHubScreen extends ConsumerWidget {
  const LobbyStudyHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(studyPlanRefreshProvider);
    final plans = ref.watch(studyPlanRepositoryProvider).loadAll();
    final today = DateTime.now();
    final todayCards = <(StudyPlanDocument, StudyPlanTask)>[];
    for (final plan in plans) {
      final view = selectTodayPlan(
        TodayPlanQuery(plan: plan, today: today),
      );
      for (final task in view.cards) {
        if (!task.completed) todayCards.add((plan, task));
      }
    }

    return MathDiagnosticPaperScaffold(
      title: '성적표',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _sectionTitle('진단평가'),
          const SizedBox(height: 8),
          MathDiagnosticPaperCard(
            key: const ValueKey('lobby-study-hub-entrance-exam'),
            onTap: () {
              final grade = ref.read(learnerGradeRepositoryProvider).load();
              openEntranceExamEntry(context, grade: grade);
            },
            child: const _HubRow(
              icon: Icons.school_outlined,
              title: '입학 진단평가',
              subtitle: '학년을 확인하고 과목 진단을 시작해요',
            ),
          ),
          const SizedBox(height: 8),
          MathDiagnosticPaperCard(
            onTap: () => context.push(AppRoutes.mathDiagnostic),
            child: const _HubRow(
              icon: Icons.radar,
              title: '수학',
              subtitle: '전체 진단 또는 이번 시험 대비 진단',
            ),
          ),
          const SizedBox(height: 8),
          const MathDiagnosticPaperCard(
            child: _HubRow(
              icon: Icons.menu_book_outlined,
              title: '국어',
              subtitle: '준비 중',
              enabled: false,
            ),
          ),
          const SizedBox(height: 8),
          const MathDiagnosticPaperCard(
            child: _HubRow(
              icon: Icons.language,
              title: '영어',
              subtitle: '준비 중',
              enabled: false,
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('자동학습추천 / 학습계획'),
          const SizedBox(height: 8),
          _planSubjectCard(
            context,
            title: '수학',
            recommend: () => context.push(AppRoutes.mathDiagnostic),
            plan: () => context.push(AppRoutes.studyPlan),
          ),
          const SizedBox(height: 8),
          _planSubjectCard(
            context,
            title: '역사',
            recommend: () => context.push(
              '${AppRoutes.steadyPlanSetup}?classroom=history',
            ),
            plan: () => context.push(
              '${AppRoutes.studyPlan}?classroom=history',
            ),
          ),
          const SizedBox(height: 8),
          _planSubjectCard(
            context,
            title: '통합사회',
            recommend: () => context.push(
              '${AppRoutes.steadyPlanSetup}?classroom=social',
            ),
            plan: () => context.push(
              '${AppRoutes.studyPlan}?classroom=social',
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('오늘 할 일'),
          const SizedBox(height: 8),
          if (todayCards.isEmpty)
            const MathDiagnosticPaperCard(
              child: Text(
                '오늘 예정된 학습이 없어요. 위에서 학습 계획을 만들어 보세요.',
                style: TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  height: 1.45,
                ),
              ),
            )
          else
            for (final entry in todayCards) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: MathDiagnosticPaperCard(
                  onTap: entry.$2.available
                      ? () => _open(context, entry.$2)
                      : null,
                  child: _HubRow(
                    icon: _iconOf(entry.$2.kind),
                    title: _titleOf(entry.$2),
                    subtitle: _subjectLabel(entry.$1.subjectId),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }

  static Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: SocialStudyChrome.ink,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    );
  }

  static Widget _planSubjectCard(
    BuildContext context, {
    required String title,
    required VoidCallback recommend,
    required VoidCallback plan,
  }) {
    return MathDiagnosticPaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: recommend,
                style: TextButton.styleFrom(
                  foregroundColor: SocialStudyChrome.seal,
                ),
                child: const Text('자동학습추천'),
              ),
              TextButton(
                onPressed: plan,
                style: TextButton.styleFrom(
                  foregroundColor: SocialStudyChrome.seal,
                ),
                child: const Text('학습 계획'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static IconData _iconOf(StudyTaskKind kind) {
    return switch (kind) {
      StudyTaskKind.newUnit => Icons.auto_stories_outlined,
      StudyTaskKind.review => Icons.replay,
      StudyTaskKind.wrongNote => Icons.edit_note,
    };
  }

  static String _subjectLabel(String subjectId) {
    if (subjectId == MathStudyPlanAdapter.subject) return '수학';
    return steadyPlanCourseById(subjectId)?.titleKo ?? subjectId;
  }

  static String _titleOf(StudyPlanTask task) {
    if (task.subjectId != MathStudyPlanAdapter.subject) {
      if (isSteadyReviewUnitId(task.unitId)) {
        final course = steadyPlanCourseById(task.subjectId);
        return '${course?.titleKo ?? task.subjectId} 누적 복습';
      }
      return steadyPlanUnitTitle(task.subjectId, task.unitId);
    }
    return findSkillLevel(task.unitId)?.titleKo ?? task.unitId;
  }

  static void _open(BuildContext context, StudyPlanTask task) {
    if (task.subjectId != MathStudyPlanAdapter.subject) {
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
}

class _HubRow extends StatelessWidget {
  const _HubRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? SocialStudyChrome.ink : SocialStudyChrome.inkSoft;
    return Opacity(
      opacity: enabled ? 1 : 0.72,
      child: Row(
        children: [
          Icon(icon, color: SocialStudyChrome.seal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.35,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
