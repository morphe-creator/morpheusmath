import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/steady_progression_plan.dart';

/// 역사·통합사회 일정 진도 계획. 학습지 톤. 우주 테마를 쓰지 않는다.
class SteadyPlanSetupScreen extends ConsumerStatefulWidget {
  const SteadyPlanSetupScreen({
    super.key,
    this.classroom,
    this.initialSubjectId,
  });

  final SteadyPlanClassroom? classroom;
  final String? initialSubjectId;

  @override
  ConsumerState<SteadyPlanSetupScreen> createState() =>
      _SteadyPlanSetupScreenState();
}

class _SteadyPlanSetupScreenState extends ConsumerState<SteadyPlanSetupScreen> {
  late String? _subjectId = widget.initialSubjectId;
  int _unitsPerDay = kSteadyDefaultUnitsPerDay;
  bool _saving = false;

  List<SteadyPlanCourse> get _courses {
    final classroom = widget.classroom;
    if (classroom == null) return kSteadyPlanCourses;
    return steadyPlanCoursesFor(classroom);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.classroom == SteadyPlanClassroom.social
        ? '통합사회 학습 계획'
        : widget.classroom == SteadyPlanClassroom.history
            ? '역사 학습 계획'
            : '일정 학습 계획';
    return MathDiagnosticPaperScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            '맵에 나온 순서대로 하루 2~3단원을 나가고, 다섯 단원마다 모의시험으로 복습합니다.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '과정',
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final course in _courses)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MathDiagnosticPaperCard(
                onTap: () => setState(() => _subjectId = course.subjectId),
                child: Row(
                  children: [
                    Icon(
                      _subjectId == course.subjectId
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: _subjectId == course.subjectId
                          ? SocialStudyChrome.seal
                          : SocialStudyChrome.inkSoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.titleKo,
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            course.subtitleKo,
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
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            '하루 단원 수',
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final n in const [2, 3])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$n단원'),
                    selected: _unitsPerDay == n,
                    onSelected: (_) => setState(() => _unitsPerDay = n),
                    selectedColor: SocialStudyChrome.paperCard,
                    labelStyle: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w700,
                    ),
                    side: const BorderSide(color: SocialStudyChrome.line),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _start,
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(_saving ? '만드는 중…' : '이 계획으로 시작'),
          ),
        ],
      ),
    );
  }

  Future<void> _start() async {
    final subjectId = _subjectId;
    final course = subjectId == null ? null : steadyPlanCourseById(subjectId);
    if (course == null) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final units = [
      for (final unit in course.unitsInMapOrder) unit.unitId,
    ];
    final plan = composeSteadyProgressionPlan(
      id: 'steady-$subjectId-${now.millisecondsSinceEpoch}',
      subjectId: course.subjectId,
      gradeBand: course.gradeBand,
      startDate: now,
      unitIdsInMapOrder: units,
      now: now,
      unitsPerDay: _unitsPerDay,
    );
    await ref.read(studyPlanRepositoryProvider).save(plan);
    ref.read(studyPlanRefreshProvider.notifier).refresh();
    if (!mounted) return;
    context.go('${AppRoutes.studyPlan}?subject=${course.subjectId}');
  }
}
