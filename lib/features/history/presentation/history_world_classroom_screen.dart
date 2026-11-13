import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/history/data/history_world_classroom.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_constellation.dart';

/// 역사학습소에서 들어가는 세계사 교실.
/// 과정 카드는 [historyWorldClassroomCourses]를 그대로 그린다.
class HistoryWorldClassroomScreen extends StatelessWidget {
  const HistoryWorldClassroomScreen({super.key});

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.historyTraining);
    }
  }

  void _openCourse(BuildContext context, HistoryWorldClassroomCourse course) {
    final route = course.route;
    if (!course.isAvailable || route == null) return;
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A140C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF1A140C)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xDD120C08),
                    Color(0xA6120C08),
                    Color(0xE6120C08),
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScienceMapHeader(
                  title: historyWorldClassroomTitleKo,
                  subtitle: historyWorldClassroomSubtitleKo,
                  totalStars: 0,
                  testerActive: false,
                  onTesterTap: () {},
                  onBack: () => _leave(context),
                ),
                Expanded(
                  child: ListView.separated(
                    key: const ValueKey('history-world-classroom-list'),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    itemCount: historyWorldClassroomCourses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final course = historyWorldClassroomCourses[index];
                      return _WorldClassroomCourseCard(
                        course: course,
                        onTap: course.isAvailable
                            ? () => _openCourse(context, course)
                            : null,
                      );
                    },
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

class _WorldClassroomCourseCard extends StatelessWidget {
  const _WorldClassroomCourseCard({required this.course, this.onTap});

  final HistoryWorldClassroomCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final available = course.isAvailable;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('history-world-classroom-course-${course.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: available
                ? const Color(0xCC2A2118)
                : const Color(0x99211812),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: LabChrome.cream.withValues(
                alpha: available ? 0.38 : 0.16,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
          child: Row(
            children: [
              Icon(
                available
                    ? Icons.public_outlined
                    : Icons.hourglass_empty_outlined,
                color: LabChrome.cream.withValues(
                  alpha: available ? 0.92 : 0.42,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.titleKo,
                      style: TextStyle(
                        color: LabChrome.cream.withValues(
                          alpha: available ? 1 : 0.55,
                        ),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course.subtitleKo,
                      style: TextStyle(
                        color: LabChrome.cream.withValues(
                          alpha: available ? 0.7 : 0.38,
                        ),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (!available)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    course.comingSoonLabel,
                    style: const TextStyle(
                      color: Color(0xFFFBBF24),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: LabChrome.cream.withValues(alpha: 0.7),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
