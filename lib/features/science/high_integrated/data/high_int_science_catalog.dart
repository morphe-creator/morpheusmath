/// 고등 통합과학 학습소 목록 조회.
library;

import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_grades.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';

abstract final class HighIntSciCatalog {
  static List<HighIntSciGrade> get grades => kHighIntSciGrades;

  static List<HighIntSciUnit> get allUnits => [for (final g in kHighIntSciGrades) ...g.units];

  static HighIntSciGrade grade(int g) => kHighIntSciGrades.firstWhere((e) => e.grade == g);

  static HighIntSciUnit? unitById(String id) {
    for (final u in allUnits) {
      if (u.id == id) return u;
    }
    return null;
  }
}
