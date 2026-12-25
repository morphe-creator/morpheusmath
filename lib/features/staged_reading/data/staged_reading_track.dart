import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';

/// 초등·중등 독해 훈련소 입구. 진도 키는 분야·단원 id를 그대로 쓴다.
enum StagedReadingTrack {
  elementary,
  middle,
  high;

  String get id => name;

  /// 학생에게 보이는 훈련소 이름.
  String get labelKo => switch (this) {
        StagedReadingTrack.elementary => '초등독해 훈련소',
        StagedReadingTrack.middle => '중등독해 훈련소',
        StagedReadingTrack.high => '고등 비문학 훈련소',
      };

  Set<int> get stages => switch (this) {
        StagedReadingTrack.elementary => const {1, 2, 3, 4, 5},
        StagedReadingTrack.middle => const {6, 7},
        StagedReadingTrack.high => const {8, 9, 10},
      };

  bool containsStage(int stage) => stages.contains(stage);

  String get fieldSubtitle => switch (this) {
        StagedReadingTrack.elementary => '1단계부터 5단계까지 계단을 따라 읽어요.',
        StagedReadingTrack.middle => '6단계와 7단계 계단을 따라 읽어요.',
        StagedReadingTrack.high => '8단계부터 10단계까지 실전 장문을 읽어요.',
      };

  static StagedReadingTrack? tryParse(String? raw) {
    final id = raw?.trim();
    if (id == null || id.isEmpty) return null;
    for (final track in StagedReadingTrack.values) {
      if (track.id == id) return track;
    }
    return null;
  }

  static StagedReadingTrack ofStage(int stage) {
    if (stage >= 8) return StagedReadingTrack.high;
    if (stage >= 6) return StagedReadingTrack.middle;
    return StagedReadingTrack.elementary;
  }

  /// 학년에 맞춘 입구. 중1~중3은 중등, 그 밖은 초등.
  static StagedReadingTrack ofGrade(LearnerGradeChoice? grade) {
    final recommended = StagedReadingGrade.recommendedStages(grade);
    if (recommended.any((stage) => stage >= 6)) {
      return StagedReadingTrack.middle;
    }
    return StagedReadingTrack.elementary;
  }

  static StagedReadingTrack resolve({
    StagedReadingPlacement? placement,
    LearnerGradeChoice? grade,
  }) {
    if (placement != null) return ofStage(placement.startStage);
    return ofGrade(grade);
  }
}
