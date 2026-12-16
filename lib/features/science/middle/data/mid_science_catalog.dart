/// 중등 과학 학습소 목록 조회.
library;

import 'package:morpheusmath/features/science/middle/data/mid_science_grades.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';

abstract final class MidSciCatalog {
  static List<MidSciGrade> get grades => kMidSciGrades;

  static List<MidSciUnit> get allUnits => [for (final g in kMidSciGrades) ...g.units];

  static MidSciGrade grade(int g) => kMidSciGrades.firstWhere((e) => e.grade == g);

  static MidSciUnit? unitById(String id) {
    for (final u in allUnits) {
      if (u.id == id) return u;
    }
    return null;
  }
}
