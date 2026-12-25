/// 학년과 단계별 훈련 단계의 권장 대응.
library;

import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

abstract final class StagedReadingGrade {
  /// 해당 학년에게 권하는 단계. 고등·학년 없음은 비어 있다.
  static Set<int> recommendedStages(LearnerGradeChoice? grade) {
    return switch (grade) {
      LearnerGradeChoice.e1 || LearnerGradeChoice.e2 => const {1},
      LearnerGradeChoice.e3 || LearnerGradeChoice.e4 => const {2, 3},
      LearnerGradeChoice.e5 || LearnerGradeChoice.e6 => const {4, 5},
      LearnerGradeChoice.m1 => const {6},
      LearnerGradeChoice.m2 || LearnerGradeChoice.m3 => const {7},
      _ => const {},
    };
  }

  static String audienceLabel(int stage) => switch (stage) {
        1 => '초1·초2',
        2 || 3 => '초3·초4',
        4 || 5 => '초5·초6',
        6 => '중1',
        7 => '중2·중3',
        8 => '고1',
        9 => '고2',
        10 => '고3·수능',
        _ => '',
      };
}
