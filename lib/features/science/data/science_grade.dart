import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_middle1.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 과학학습소 학년별 보기 필터.
///
/// 「역학과 에너지」는 2022 개정 고등학교 진로 선택 과목이라
/// [high2High3Elective](고2·3 선택)에 둔다. 레벨 ID는 바꾸지 않으므로
/// 개념별 보기와 진도·별을 공유한다.
enum ScienceGradeFilter {
  all,
  middle1,
  middle2,
  high1IntegratedScience2,
  high2High3Elective,
}

class ScienceGradeView {
  ScienceGradeView._();

  static const middle2TopicIds = {
    'C-PROP-01',
    'C-ATOM-01',
    'C-RXN-01',
    'B-PLANT-01',
    'B-ANIMAL-01',
    'B-NERVE-01',
    'B-GENE-01',
    'E-GEO-01',
    'E-STAR-01',
    'E-WEATHER-01',
    'E-OCEAN-01',
  };

  static String labelKo(ScienceGradeFilter grade) => switch (grade) {
    ScienceGradeFilter.all => '전체 학년',
    ScienceGradeFilter.middle1 => '중1',
    ScienceGradeFilter.middle2 => '중2',
    ScienceGradeFilter.high1IntegratedScience2 => '고1 통합과학',
    ScienceGradeFilter.high2High3Elective => '고2·3 선택',
  };

  static bool matches(ScienceLevel level, ScienceGradeFilter grade) {
    if (grade == ScienceGradeFilter.all) return true;
    if (grade == ScienceGradeFilter.high1IntegratedScience2) {
      return level.isIntegratedScience2;
    }
    if (grade == ScienceGradeFilter.high2High3Elective) {
      return MechEnergyCatalog.isEyLevel(level.id);
    }
    final middle1 = ScienceMiddle1.ofLevel(level);
    if (grade == ScienceGradeFilter.middle1) return middle1;
    final topic = PhysicsForest.topicIdOf(level.id);
    return !middle1 &&
        (middle2TopicIds.contains(topic) ||
            topic.startsWith('P-EM-') ||
            topic.startsWith('P-WV-'));
  }

  /// 학년 필터에 맞는 학습소 존. 기존 [PhysicsForest.learningZones]를
  /// 걸러 쓸 뿐, 레벨을 복제하거나 ID를 바꾸지 않는다.
  static List<ScienceMapZone> zonesFor(ScienceGradeFilter grade) {
    return [
      for (final zone in PhysicsForest.learningZones)
        if (zone.levels.any((level) => matches(level, grade)))
          ScienceMapZone(
            id: zone.id,
            titleKo: zone.titleKo,
            subtitleKo: zone.subtitleKo,
            accentValue: zone.accentValue,
            levels: [
              for (final level in zone.levels)
                if (matches(level, grade)) level,
            ],
          ),
    ];
  }
}
