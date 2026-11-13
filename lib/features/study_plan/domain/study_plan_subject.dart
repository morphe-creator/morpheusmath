import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// 과목별 단원 카탈로그. 1단계는 수학만 구현하고, 다른 과목은 이 인터페이스를 붙인다.
abstract class StudyPlanSubjectAdapter {
  String get subjectId;
  String get titleKo;

  List<StudyPlanCatalogUnit> catalog({
    required GradeBand gradeBand,
    required Set<String> clearedUnitIds,
    bool unlockAll = false,
  });
}