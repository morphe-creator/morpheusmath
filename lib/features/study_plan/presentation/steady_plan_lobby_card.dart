import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/widgets/classroom_recommendation_card.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';

/// 역사·사회 교실 팻말 아래에 놓이는 자동학습추천 카드.
class SteadyPlanLobbyCard extends StatelessWidget {
  const SteadyPlanLobbyCard({
    super.key,
    required this.classroom,
    required this.width,
  });

  final SteadyPlanClassroom classroom;
  final double width;

  @override
  Widget build(BuildContext context) {
    final classroomId = classroom.name;
    final subject = classroom == SteadyPlanClassroom.history
        ? ClassroomSubject.history
        : ClassroomSubject.social;
    return ClassroomRecommendationCard(
      subject: subject,
      width: width,
      onRecommendationTap: () => context.push(
        '${AppRoutes.steadyPlanSetup}?classroom=$classroomId',
      ),
      onPlanTap: () => context.push(
        '${AppRoutes.studyPlan}?classroom=$classroomId',
      ),
    );
  }
}
