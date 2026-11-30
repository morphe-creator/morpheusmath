import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/widgets/classroom_recommendation_card.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';

/// 국어교실 팻말 아래에 놓이는 자동학습추천 카드.
/// 학년·출발 등급이 중등이면 중등독해 훈련소로 연결한다.
class StagedReadingLobbyCard extends ConsumerWidget {
  const StagedReadingLobbyCard({
    super.key,
    required this.width,
    this.fieldId = 'philosophy',
  });

  final double width;
  final String fieldId;

  StagedReadingTrack _trackFor(WidgetRef ref) {
    final prefs = ref.watch(sharedPreferencesProvider);
    final grade = ref.watch(learnerGradeRepositoryProvider).load();
    final placement = StagedReadingPlacementStore.loadPlacement(
      prefs,
      field: fieldId,
    );
    return StagedReadingTrack.resolve(placement: placement, grade: grade);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = _trackFor(ref);
    return ClassroomRecommendationCard(
      subject: ClassroomSubject.korean,
      width: width,
      onRecommendationTap: () =>
          context.push(StagedReadingRoutes.todayOf(fieldId, track: track)),
      onPlanTap: () => context.push(
        StagedReadingRoutes.trainingOf(field: fieldId, track: track),
      ),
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
