import 'package:morpheusmath/features/science/data/cart_concept_pages.dart';
import 'package:morpheusmath/features/science/data/physics_advanced_pages.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/physics_topic_pages.dart';
import 'package:morpheusmath/features/science/data/science_subject_pages.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고급 주제를 먼저 열고, 나머지는 기존 기본서에 맡긴다.
class PhysicsCurriculumPages {
  PhysicsCurriculumPages._();

  static List<ScienceDualPage> forLevelId(String levelId) {
    return forTopic(PhysicsForest.topicIdOf(levelId));
  }

  static List<ScienceDualPage> forTopic(String id) {
    final middle1 = ScienceMiddle1Json.pagesForTopic(id);
    if (middle1.isNotEmpty) return middle1;
    final high1 = ScienceHigh1Json.pagesForTopic(id);
    if (high1.isNotEmpty) return high1;
    if (id == 'P-ME-C2-03') {
      return CartConceptPages.pages(
        forceN: 6,
        massKg: 2,
        frictionN: 0,
        acceleration: 3,
        initialVelocity: 2,
      );
    }
    final adv = PhysicsAdvancedPages.forTopic(id);
    if (adv.isNotEmpty) return adv;
    final subject = ScienceSubjectPages.forTopic(id);
    if (subject.isNotEmpty) return subject;
    return PhysicsTopicPages.forTopic(id);
  }
}
