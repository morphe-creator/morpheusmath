import 'package:morpheusmath/features/science/data/science_middle1_curriculum.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 2022 중1 본줄. 맵에서 커트라인의 왼쪽.
class ScienceMiddle1 {
  ScienceMiddle1._();

  static const topicIds = {
    ...ScienceMiddle1Curriculum.topicIds,
    // 기존 중1 밀도 입구는 JSON U01~U07 범위 밖이므로 기존 화면을 유지한다.
    'P-FL-01',
  };

  static bool ofLevel(ScienceLevel level) => ofId(level.id);

  static bool ofId(String levelId) {
    final topic = RegExp(r'-(?:T|P|X|L|A)$').hasMatch(levelId)
        ? levelId.substring(0, levelId.length - 2)
        : levelId;
    return topicIds.contains(topic);
  }
}
