import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/widgets/classroom_recommendation_card.dart';

/// 수학교실 팻말 아래에 놓이는 자동학습추천 카드.
class MathAutoRecommendLobbyCard extends StatelessWidget {
  const MathAutoRecommendLobbyCard({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ClassroomRecommendationCard(
      subject: ClassroomSubject.math,
      width: width,
      onRecommendationTap: () => context.push(AppRoutes.mathDiagnostic),
      onPlanTap: () => context.push(AppRoutes.studyPlan),
      onSettingsTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const LearnerGradeSettingsScreen(),
          ),
        );
      },
    );
  }
}
