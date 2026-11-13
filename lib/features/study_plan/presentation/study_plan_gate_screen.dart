import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/presentation/steady_plan_setup_screen.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_home_screen.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_wizard_screen.dart';

/// 계획이 없으면 설정 마법사, 있으면 오늘 할 일 화면.
/// 역사·사회는 수학 마법사 대신 일정 진도 설정 화면을 연다.
class StudyPlanGateScreen extends ConsumerWidget {
  const StudyPlanGateScreen({
    super.key,
    this.forceWizard = false,
    this.subjectId,
    this.classroom,
  });

  final bool forceWizard;
  final String? subjectId;
  final SteadyPlanClassroom? classroom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(studyPlanRefreshProvider);
    final repo = ref.watch(studyPlanRepositoryProvider);
    final requested = subjectId;
    StudyPlanDocument? plan;
    if (requested != null && requested.isNotEmpty) {
      plan = repo.loadFor(requested);
    } else if (classroom != null) {
      for (final item in repo.loadAll()) {
        final course = steadyPlanCourseById(item.subjectId);
        if (course?.classroom == classroom) {
          plan = item;
          break;
        }
      }
    } else {
      plan = repo.load();
    }
    if (!forceWizard && plan != null) {
      return StudyPlanHomeScreen(plan: plan);
    }
    final course = requested == null ? null : steadyPlanCourseById(requested);
    if (course != null) {
      return SteadyPlanSetupScreen(
        classroom: course.classroom,
        initialSubjectId: course.subjectId,
      );
    }
    if (classroom != null) {
      return SteadyPlanSetupScreen(classroom: classroom);
    }
    if (requested != null &&
        requested.isNotEmpty &&
        requested != MathStudyPlanAdapter.subject) {
      return SteadyPlanSetupScreen(initialSubjectId: requested);
    }
    return const StudyPlanWizardScreen();
  }
}
