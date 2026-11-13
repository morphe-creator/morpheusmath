import 'package:morpheusmath/features/science/data/cart_practice_items.dart';
import 'package:morpheusmath/features/science/data/physics_advanced_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/physics_mechanics_advanced.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/data/physics_topic_practice.dart';
import 'package:morpheusmath/features/science/data/science_subject_practice.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 연습 1은 기존 은행, 심화 1(-A)은 힘역학 심화 은행.
class PhysicsCurriculumPractice {
  PhysicsCurriculumPractice._();

  /// [seed]를 주면 풀·매개변수형 문항을 그 시드로 구체화한다(재현). 주지 않으면
  /// 호출마다 새로 뽑는다. 등록이 없는 단원은 이전과 같은 목록을 돌려준다.
  static List<SciencePredictItem> forLevelId(String levelId, {int? seed}) {
    if (ScienceMiddle1Json.isMiddle1Level(levelId)) {
      final loaded = ScienceMiddle1Json.itemsForLevel(levelId);
      if (loaded.isNotEmpty || levelId.endsWith('-X')) {
        return loaded;
      }
      final topic = PhysicsForest.topicIdOf(levelId);
      if (levelId.endsWith('-A')) {
        // JSON에 심화가 없거나 아직 비동기 로드 전이면 기존 심화 은행을
        // 유지한다. 새 JSON 심화가 있으면 위에서 그 문항을 우선한다.
        return ScienceItemRegistry.instance.apply(
          PhysicsMechanicsAdvanced.forTopic(topic),
          seed: seed,
        );
      }
      // JSON 비동기 로드 전에는 기존 중1 연습 은행을 유지한다.
      return forTopic(topic, seed: seed);
    }
    if (ScienceHigh1Json.isHigh1Level(levelId)) {
      return ScienceHigh1Json.itemsForLevel(levelId);
    }
    final topic = PhysicsForest.topicIdOf(levelId);
    if (levelId.endsWith('-A')) {
      return ScienceItemRegistry.instance.apply(
        PhysicsMechanicsAdvanced.forTopic(topic),
        seed: seed,
      );
    }
    return forTopic(topic, seed: seed);
  }

  static List<SciencePredictItem> forTopic(String id, {int? seed}) =>
      ScienceItemRegistry.instance.apply(_rawForTopic(id), seed: seed);

  static List<SciencePredictItem> _rawForTopic(String id) {
    if (id == 'P-ME-C2-03') return CartPracticeItems.all;
    final adv = PhysicsAdvancedPractice.forTopic(id);
    if (adv.isNotEmpty) return adv;
    final subject = ScienceSubjectPractice.forTopic(id);
    if (subject.isNotEmpty) return subject;
    return PhysicsTopicPractice.forTopic(id);
  }
}
