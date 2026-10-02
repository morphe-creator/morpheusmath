import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 2022 중1 본줄. 맵에서 커트라인의 왼쪽.
class ScienceMiddle1 {
  ScienceMiddle1._();

  static const topicIds = {
    'P-TH-01',
    'P-TH-02',
    'P-TH-03',
    'P-FL-02',
    'P-FL-03',
    'P-FL-04',
    'P-FL-05',
    'C-MOT-01',
    'C-ST-01',
    'C-ST-02',
    'B-CELL-01',
    'B-DIV-01',
    'B-CONS-01',
    'E-SUN-01',
    'E-SUN-02',
    'E-SUN-03',
    'S-INQ-01',
    'S-LIFE-01',
  };

  static bool ofLevel(ScienceLevel level) => ofId(level.id);

  static bool ofId(String levelId) {
    final topic = PhysicsForest.topicIdOf(levelId);
    if (topic.startsWith('P-ME-C1-')) return true;
    return topicIds.contains(topic);
  }
}
